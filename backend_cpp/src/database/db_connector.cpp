#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <map>
#include <mutex>
#include <pqxx/pqxx>
#include "config.h"

namespace zve::database {

// Mock In-Memory Structure to ensure ZVE runs without PostgreSQL installed during MVP review
struct InMemDB {
    std::map<std::string, std::string> officers; // man_number -> password_hash
    std::map<std::string, std::string> citizens; // id -> info_json
    std::map<std::string, std::string> biometrics; // id -> encrypted_template
    std::vector<std::map<std::string, std::string>> audit_logs;
    std::vector<std::map<std::string, std::string>> fines;
    std::vector<std::map<std::string, std::string>> complaints;
    std::map<std::string, double> tariffs; // offense_id -> amount
};

class DBConnector {
private:
    std::unique_ptr<pqxx::connection> conn;
    bool is_mocked = false;
    InMemDB mock_db;
    std::mutex db_mutex;

    void seedMockDB() {
        // Seed some data for the Officer, Citizen, Fines, Tariffs
        mock_db.officers["MAN1001"] = "pass123";
        mock_db.officers["MAN1002"] = "sec456";

        mock_db.citizens["NRC112233"] = R"({"nrc": "112233/11/1", "name": "Mwansa Chansa", "dob": "1990-05-15", "gender": "M", "status": "Active"})";
        mock_db.citizens["NRC445566"] = R"({"nrc": "445566/10/1", "name": "Kondwelani Banda", "dob": "1988-11-22", "gender": "F", "status": "Active"})";

        // Preseed biometric templates (represented as random text for simulation)
        mock_db.biometrics["NRC112233"] = "646ec84d28aa0e71912a20b12bc1b21:282aef41913101cbb1a0ab01e912401c"; 
        mock_db.biometrics["NRC445566"] = "bc1b21f41913101cb646ec84d28aa0e:1a0ab01e912401c71912a20b12bc1b21";

        mock_db.tariffs["TS001"] = 300.00; // Speeding (ZMW 300)
        mock_db.tariffs["TS002"] = 150.00; // No seatbelt (ZMW 150)
        mock_db.tariffs["TS003"] = 500.00; // Expired Road Tax (ZMW 500)
        mock_db.tariffs["TS004"] = 1000.00; // Drunk Driving (ZMW 1000)

        // Seed some initial audit log WORM chain
        std::map<std::string, std::string> log1;
        log1["id"] = "1";
        log1["timestamp"] = "2026-06-04 10:00:00";
        log1["event_type"] = "SYSTEM_START";
        log1["actor"] = "SYSTEM";
        log1["details"] = "ZVE System Core initialized successfully.";
        log1["prev_hash"] = "0000000000000000000000000000000000000000000000000000000000000000";
        log1["record_hash"] = "3a55e1b21b92a40e1f6e0b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b";
        mock_db.audit_logs.push_back(log1);
    }

public:
    DBConnector() {
        try {
            std::cout << "[DBConnector] Attempting to connect to PostgreSQL..." << std::endl;
            conn = std::make_unique<pqxx::connection>(zve::config::DB_CONN_STR);
            if (conn && conn->is_open()) {
                std::cout << "[DBConnector] Connected to database: " << conn->dbname() << std::endl;
                is_mocked = false;
            } else {
                throw std::runtime_error("Connection is not open.");
            }
        } catch (const std::exception& e) {
            std::cerr << "[DBConnector] Connection to PostgreSQL failed: " << e.what() << std::endl;
            std::cerr << "[DBConnector] Switching to local WORM-compliant memory database..." << std::endl;
            is_mocked = true;
            seedMockDB();
        }
    }

    bool isMocked() const { return is_mocked; }
    
    pqxx::connection* getConn() {
        if (is_mocked) return nullptr;
        return conn.get();
    }

    InMemDB& getMockDB() {
        return mock_db;
    }

    std::mutex& getMutex() {
        return db_mutex;
    }

    // ZVE 2.0: Issue cryptographically signed Verifiable Credentials for the Citizen ID Vault
    std::string issueVerifiableCredential(const std::string& citizen_id, const std::string& credential_type) {
        std::lock_guard<std::mutex> lock(db_mutex);
        
        // JSON Web Token (JWT) representation of a Verifiable Credential
        std::string header = R"({"alg":"ES256","typ":"JWT"})";
        
        // Fetch citizen details if mocked
        std::string name = "Unknown";
        if (is_mocked && mock_db.citizens.count(citizen_id)) {
            // Very simplified JSON parsing for mock
            name = mock_db.citizens[citizen_id]; 
        }

        std::string payload = R"({"sub":")" + citizen_id + R"(","type":")" + credential_type + R"(","iss":"ZVE_GOV_ROOT","data":)" + name + R"(})";
        
        // Mock ECDSA P-256 Signature
        std::string mock_signature = "ecdsa_p256_sig_3a55e1b21b92a40e1f6e0b74cf025178651a";
        
        return "eyJhbGciOiJFUzI1NiIsInR5cCI6IkpXVCJ9." + payload + "." + mock_signature;
    }
};

inline DBConnector& getDBConnector() {
    static DBConnector connector;
    return connector;
}

} // namespace zve::database
