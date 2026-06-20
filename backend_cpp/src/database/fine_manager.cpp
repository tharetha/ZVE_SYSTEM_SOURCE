#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <mutex>
#include <chrono>
#include <pqxx/pqxx>
#include "db_connector.cpp"
#include "audit_log.cpp"

namespace zve::database {

class FineManager {
private:
    std::string getTimestamp() {
        auto now = std::chrono::system_clock::now();
        auto in_time_t = std::chrono::system_clock::to_time_t(now);
        std::stringstream ss;
        ss << std::put_time(std::localtime(&in_time_t), "%Y-%m-%d %H:%M:%S");
        return ss.str();
    }

public:
    // Get all active tariffs
    std::map<std::string, double> getTariffs() {
        auto& connector = getDBConnector();
        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            return connector.getMockDB().tariffs;
        } else {
            std::map<std::string, double> tariffs;
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec("SELECT offense_id, amount FROM fine_tariffs WHERE active = true");
                for (auto row : r) {
                    tariffs[row[0].as<std::string>()] = row[1].as<double>();
                }
            } catch (const std::exception& e) {
                std::cerr << "[FineManager] PostgreSQL Tariff Fetch Error: " << e.what() << std::endl;
            }
            return tariffs;
        }
    }

    // Update dynamic tariff amount
    bool updateTariff(const std::string& offense_id, double amount, const std::string& admin_user) {
        auto& connector = getDBConnector();
        bool success = false;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            connector.getMockDB().tariffs[offense_id] = amount;
            success = true;
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::work w(*c);
                w.exec_params(
                    "INSERT INTO fine_tariffs (offense_id, amount, last_updated_by) "
                    "VALUES ($1, $2, $3) ON CONFLICT (offense_id) DO UPDATE "
                    "SET amount = EXCLUDED.amount, last_updated_by = EXCLUDED.last_updated_by",
                    offense_id, amount, admin_user
                );
                w.commit();
                success = true;
            } catch (const std::exception& e) {
                std::cerr << "[FineManager] PostgreSQL Tariff Update Error: " << e.what() << std::endl;
            }
        }

        if (success) {
            getAuditLog().logEvent("TARIFF_UPDATE", admin_user, 
                "Updated tariff for " + offense_id + " to ZMW " + std::to_string(amount));
        }
        return success;
    }

    // Issue a fine, ensuring officer validates amount against tariff table
    bool issueFine(const std::string& officer_man, const std::string& citizen_nrc, 
                   const std::string& offense_id, const std::string& vehicle_plate, 
                   const std::string& gps_location, double reported_amount, const std::string& signature) {
        auto tariffs = getTariffs();
        if (tariffs.find(offense_id) == tariffs.end()) {
            std::cerr << "[FineManager] Violation code invalid: " << offense_id << std::endl;
            return false;
        }

        double fixed_tariff = tariffs[offense_id];
        // Critical validation: officer cannot arbitrarily override fine value
        if (reported_amount != fixed_tariff) {
            std::cerr << "[FineManager] Alert: Officer reported amount " << reported_amount 
                      << " does not match official tariff " << fixed_tariff << ". Enforcement Rejected." << std::endl;
            getAuditLog().logEvent("FINE_VALIDATION_FAILURE", officer_man, 
                "Attempted override on " + offense_id + ". Reported: " + std::to_string(reported_amount) + ", Official: " + std::to_string(fixed_tariff));
            return false;
        }

        auto& connector = getDBConnector();
        bool success = false;
        std::string timestamp = getTimestamp();

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            std::map<std::string, std::string> fine;
            fine["id"] = std::to_string(connector.getMockDB().fines.size() + 1);
            fine["officer_man"] = officer_man;
            fine["citizen_nrc"] = citizen_nrc;
            fine["offense_id"] = offense_id;
            fine["vehicle_plate"] = vehicle_plate;
            fine["gps_location"] = gps_location;
            fine["amount"] = std::to_string(fixed_tariff);
            fine["timestamp"] = timestamp;
            fine["signature"] = signature;
            fine["status"] = "UNPAID";
            connector.getMockDB().fines.push_back(fine);
            success = true;
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::work w(*c);
                w.exec_params(
                    "INSERT INTO fines (officer_man, citizen_nrc, offense_id, vehicle_plate, gps_location, amount, timestamp, signature, status) "
                    "VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)",
                    officer_man, citizen_nrc, offense_id, vehicle_plate, gps_location, fixed_tariff, timestamp, signature, "UNPAID"
                );
                w.commit();
                success = true;
            } catch (const std::exception& e) {
                std::cerr << "[FineManager] PostgreSQL Fine Issuance Error: " << e.what() << std::endl;
            }
        }

        if (success) {
            getAuditLog().logEvent("FINE_ISSUANCE", officer_man, 
                "Issued fine of ZMW " + std::to_string(fixed_tariff) + " to NRC " + citizen_nrc + " for " + offense_id + " (Plate: " + vehicle_plate + ")");
        }
        return success;
    }

    // Get fines for a specific citizen
    std::vector<std::map<std::string, std::string>> getCitizenFines(const std::string& nrc) {
        auto& connector = getDBConnector();
        std::vector<std::map<std::string, std::string>> results;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            for (const auto& fine : connector.getMockDB().fines) {
                if (fine.at("citizen_nrc") == nrc) {
                    results.push_back(fine);
                }
            }
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec_params(
                    "SELECT id, officer_man, offense_id, vehicle_plate, gps_location, amount, timestamp, status FROM fines WHERE citizen_nrc = $1",
                    nrc
                );
                for (auto row : r) {
                    std::map<std::string, std::string> entry;
                    entry["id"] = row[0].as<std::string>();
                    entry["officer_man"] = row[1].as<std::string>();
                    entry["offense_id"] = row[2].as<std::string>();
                    entry["vehicle_plate"] = row[3].as<std::string>();
                    entry["gps_location"] = row[4].as<std::string>();
                    entry["amount"] = row[5].as<std::string>();
                    entry["timestamp"] = row[6].as<std::string>();
                    entry["status"] = row[7].as<std::string>();
                    results.push_back(entry);
                }
            } catch (const std::exception& e) {
                std::cerr << "[FineManager] PostgreSQL Citizen Fine Query Error: " << e.what() << std::endl;
            }
        }
        return results;
    }

    // Pay fine (Mock Mobile Money workflow)
    bool payFine(int fine_id, const std::string& payment_method, const std::string& txn_ref) {
        auto& connector = getDBConnector();
        bool success = false;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            auto& mock_fines = connector.getMockDB().fines;
            size_t idx = fine_id - 1;
            if (idx < mock_fines.size()) {
                mock_fines[idx]["status"] = "PAID";
                mock_fines[idx]["payment_method"] = payment_method;
                mock_fines[idx]["txn_ref"] = txn_ref;
                success = true;
            }
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::work w(*c);
                w.exec_params(
                    "UPDATE fines SET status = 'PAID', payment_method = $1, txn_ref = $2 WHERE id = $3",
                    payment_method, txn_ref, fine_id
                );
                w.commit();
                success = true;
            } catch (const std::exception& e) {
                std::cerr << "[FineManager] PostgreSQL Fine Payment Error: " << e.what() << std::endl;
            }
        }

        if (success) {
            getAuditLog().logEvent("FINE_PAYMENT", "CITIZEN", 
                "Paid Fine ID " + std::to_string(fine_id) + " via " + payment_method + " (Ref: " + txn_ref + ")");
        }
        return success;
    }
};

inline FineManager& getFineManager() {
    static FineManager manager;
    return manager;
}

} // namespace zve::database
