#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <sstream>
#include <iomanip>
#include <mutex>
#include <chrono>
#include <openssl/sha.h>
#include <pqxx/pqxx>
#include "db_connector.cpp"

namespace zve::database {

class AuditLog {
private:
    std::string calculateSHA256(const std::string& str) {
        unsigned char hash[SHA256_DIGEST_LENGTH];
        SHA256_CTX sha256;
        SHA256_Init(&sha256);
        SHA256_Update(&sha256, str.c_str(), str.size());
        SHA256_Final(hash, &sha256);
        
        std::stringstream ss;
        for (int i = 0; i < SHA256_DIGEST_LENGTH; i++) {
            ss << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(hash[i]);
        }
        return ss.str();
    }

    std::string getTimestamp() {
        auto now = std::chrono::system_clock::now();
        auto in_time_t = std::chrono::system_clock::to_time_t(now);
        std::stringstream ss;
        ss << std::put_time(std::localtime(&in_time_t), "%Y-%m-%d %H:%M:%S");
        return ss.str();
    }

public:
    // Write a log record with cryptographic chaining
    bool logEvent(const std::string& event_type, const std::string& actor, const std::string& details) {
        auto& connector = getDBConnector();
        std::string timestamp = getTimestamp();
        
        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            auto& mock_logs = connector.getMockDB().audit_logs;
            
            std::string prev_hash = "0000000000000000000000000000000000000000000000000000000000000000";
            if (!mock_logs.empty()) {
                prev_hash = mock_logs.back()["record_hash"];
            }

            // Calculate current record hash
            std::string data_to_hash = timestamp + "|" + event_type + "|" + actor + "|" + details + "|" + prev_hash;
            std::string record_hash = calculateSHA256(data_to_hash);

            std::map<std::string, std::string> log_entry;
            log_entry["id"] = std::to_string(mock_logs.size() + 1);
            log_entry["timestamp"] = timestamp;
            log_entry["event_type"] = event_type;
            log_entry["actor"] = actor;
            log_entry["details"] = details;
            log_entry["prev_hash"] = prev_hash;
            log_entry["record_hash"] = record_hash;

            mock_logs.push_back(log_entry);
            std::cout << "[WORM AuditLog] Event logged: " << event_type 
                      << " by " << actor << " (Hash: " << record_hash.substr(0, 8) << "...)" << std::endl;
            return true;
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::work w(*c);

                // Fetch previous record's hash
                std::string prev_hash = "0000000000000000000000000000000000000000000000000000000000000000";
                pqxx::result r = w.exec("SELECT record_hash FROM audit_logs ORDER BY id DESC LIMIT 1");
                if (!r.empty()) {
                    prev_hash = r[0][0].as<std::string>();
                }

                // Hash generation
                std::string data_to_hash = timestamp + "|" + event_type + "|" + actor + "|" + details + "|" + prev_hash;
                std::string record_hash = calculateSHA256(data_to_hash);

                // Insert WORM record
                w.exec_params(
                    "INSERT INTO audit_logs (timestamp, event_type, actor, details, prev_hash, record_hash) "
                    "VALUES ($1, $2, $3, $4, $5, $6)",
                    timestamp, event_type, actor, details, prev_hash, record_hash
                );
                w.commit();
                return true;
            } catch (const std::exception& e) {
                std::cerr << "[AuditLog] PostgreSQL Logging Error: " << e.what() << std::endl;
                return false;
            }
        }
    }

    // Retrieve all logs (WORM Forensic Verification check)
    std::vector<std::map<std::string, std::string>> getLogs(bool verify_chain = false) {
        auto& connector = getDBConnector();
        std::vector<std::map<std::string, std::string>> results;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            results = connector.getMockDB().audit_logs;
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec("SELECT id, timestamp, event_type, actor, details, prev_hash, record_hash FROM audit_logs ORDER BY id ASC");
                
                for (auto row : r) {
                    std::map<std::string, std::string> entry;
                    entry["id"] = row[0].as<std::string>();
                    entry["timestamp"] = row[1].as<std::string>();
                    entry["event_type"] = row[2].as<std::string>();
                    entry["actor"] = row[3].as<std::string>();
                    entry["details"] = row[4].as<std::string>();
                    entry["prev_hash"] = row[5].as<std::string>();
                    entry["record_hash"] = row[6].as<std::string>();
                    results.push_back(entry);
                }
            } catch (const std::exception& e) {
                std::cerr << "[AuditLog] PostgreSQL Get Logs Error: " << e.what() << std::endl;
            }
        }

        if (verify_chain && !results.empty()) {
            std::string expected_prev = "0000000000000000000000000000000000000000000000000000000000000000";
            for (size_t i = 0; i < results.size(); ++i) {
                auto& log = results[i];
                if (log["prev_hash"] != expected_prev) {
                    std::cerr << "[Forensic Warning] Cryptographic chain broken at record " << log["id"] << std::endl;
                    log["verification"] = "FAILED";
                } else {
                    std::string data_to_hash = log["timestamp"] + "|" + log["event_type"] + "|" + log["actor"] + "|" + log["details"] + "|" + expected_prev;
                    std::string computed_hash = calculateSHA256(data_to_hash);
                    if (computed_hash != log["record_hash"]) {
                        std::cerr << "[Forensic Warning] Record " << log["id"] << " has been tampered with!" << std::endl;
                        log["verification"] = "TAMPERED";
                    } else {
                        log["verification"] = "VERIFIED";
                    }
                }
                expected_prev = log["record_hash"];
            }
        }
        return results;
    }
};

inline AuditLog& getAuditLog() {
    static AuditLog logger;
    return logger;
}

} // namespace zve::database
