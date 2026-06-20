#include <iostream>
#include <pqxx/pqxx>
#include "../backend_cpp/include/config.h"

int main() {
    std::cout << "[Seed Data] Connecting to PostgreSQL to initialize ZVE schema..." << std::endl;
    
    try {
        pqxx::connection c(zve::config::DB_CONN_STR);
        if (!c.is_open()) {
            std::cerr << "[Seed Data] Failed to open database connection." << std::endl;
            return 1;
        }

        pqxx::work w(c);

        // 1. Create Tables
        std::cout << "[Seed Data] Creating tables..." << std::endl;

        // Officers table
        w.exec(
            "CREATE TABLE IF NOT EXISTS officers ("
            "  man_number VARCHAR(50) PRIMARY KEY,"
            "  name VARCHAR(100) NOT NULL,"
            "  password_hash VARCHAR(255) NOT NULL,"
            "  active BOOLEAN DEFAULT true"
            ")"
        );

        // Citizens table
        w.exec(
            "CREATE TABLE IF NOT EXISTS citizens ("
            "  citizen_id VARCHAR(50) PRIMARY KEY,"
            "  nrc VARCHAR(50) UNIQUE NOT NULL,"
            "  name VARCHAR(100) NOT NULL,"
            "  dob VARCHAR(50) NOT NULL,"
            "  gender VARCHAR(10) NOT NULL,"
            "  status VARCHAR(20) DEFAULT 'Active'"
            ")"
        );

        // Fine Tariffs (Managed dynamically from dashboard)
        w.exec(
            "CREATE TABLE IF NOT EXISTS fine_tariffs ("
            "  offense_id VARCHAR(50) PRIMARY KEY,"
            "  amount NUMERIC(10, 2) NOT NULL,"
            "  last_updated_by VARCHAR(50) DEFAULT 'SYSTEM',"
            "  active BOOLEAN DEFAULT true"
            ")"
        );

        // Issued Fines table
        w.exec(
            "CREATE TABLE IF NOT EXISTS fines ("
            "  id SERIAL PRIMARY KEY,"
            "  officer_man VARCHAR(50) REFERENCES officers(man_number),"
            "  citizen_nrc VARCHAR(50) REFERENCES citizens(nrc),"
            "  offense_id VARCHAR(50) REFERENCES fine_tariffs(offense_id),"
            "  vehicle_plate VARCHAR(50) NOT NULL,"
            "  gps_location VARCHAR(100) NOT NULL,"
            "  amount NUMERIC(10, 2) NOT NULL,"
            "  timestamp VARCHAR(50) NOT NULL,"
            "  signature TEXT NOT NULL,"
            "  status VARCHAR(20) DEFAULT 'UNPAID',"
            "  payment_method VARCHAR(50),"
            "  txn_ref VARCHAR(100)"
            ")"
        );

        // Complaints table
        w.exec(
            "CREATE TABLE IF NOT EXISTS complaints ("
            "  id SERIAL PRIMARY KEY,"
            "  officer_man VARCHAR(50) REFERENCES officers(man_number),"
            "  complaint_type VARCHAR(100) NOT NULL,"
            "  description TEXT NOT NULL,"
            "  evidence_link VARCHAR(255),"
            "  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
            ")"
        );

        // Tamper-Evident WORM Audit Log table
        w.exec(
            "CREATE TABLE IF NOT EXISTS audit_logs ("
            "  id SERIAL PRIMARY KEY,"
            "  timestamp VARCHAR(50) NOT NULL,"
            "  event_type VARCHAR(50) NOT NULL,"
            "  actor VARCHAR(50) NOT NULL,"
            "  details TEXT NOT NULL,"
            "  prev_hash VARCHAR(64) NOT NULL,"
            "  record_hash VARCHAR(64) NOT NULL"
            ")"
        );

        w.commit();
        std::cout << "[Seed Data] Schema generated successfully." << std::endl;

        // 2. Insert Seed Data
        pqxx::work w2(c);
        std::cout << "[Seed Data] Inserting default seed entries..." << std::endl;

        // Reset existing tables to avoid duplicate key errors on repeated runs
        w2.exec("TRUNCATE TABLE audit_logs, complaints, fines, fine_tariffs, citizens, officers CASCADE");

        // Insert Officers
        w2.exec("INSERT INTO officers (man_number, name, password_hash) VALUES ('MAN1001', 'Inspector Mwansa', 'pass123')");
        w2.exec("INSERT INTO officers (man_number, name, password_hash) VALUES ('MAN1002', 'Officer Banda', 'sec456')");
        w2.exec("INSERT INTO officers (man_number, name, password_hash) VALUES ('MAN1003', 'Officer Lungu', 'pass789')");

        // Insert Citizens
        w2.exec("INSERT INTO citizens (citizen_id, nrc, name, dob, gender) VALUES ('NRC112233', '112233/11/1', 'Mwansa Chansa', '1990-05-15', 'M')");
        w2.exec("INSERT INTO citizens (citizen_id, nrc, name, dob, gender) VALUES ('NRC445566', '445566/10/1', 'Kondwelani Banda', '1988-11-22', 'F')");

        // Insert Fine Tariffs
        w2.exec("INSERT INTO fine_tariffs (offense_id, amount, last_updated_by) VALUES ('TS001', 300.00, 'SYSTEM')");
        w2.exec("INSERT INTO fine_tariffs (offense_id, amount, last_updated_by) VALUES ('TS002', 150.00, 'SYSTEM')");
        w2.exec("INSERT INTO fine_tariffs (offense_id, amount, last_updated_by) VALUES ('TS003', 500.00, 'SYSTEM')");
        w2.exec("INSERT INTO fine_tariffs (offense_id, amount, last_updated_by) VALUES ('TS004', 1000.00, 'SYSTEM')");

        // Insert Genesis Audit Log block
        w2.exec(
            "INSERT INTO audit_logs (timestamp, event_type, actor, details, prev_hash, record_hash) "
            "VALUES ('2026-06-04 10:00:00', 'GENESIS', 'SYSTEM', 'WORM Audit chain initialized.', "
            "'0000000000000000000000000000000000000000000000000000000000000000', "
            "'3a55e1b21b92a40e1f6e0b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b')"
        );

        w2.commit();
        std::cout << "[Seed Data] Database populated successfully! Ready for ZVE verification." << std::endl;

    } catch (const std::exception& e) {
        std::cerr << "[Seed Data] PostgreSQL Connection Error during seeding: " << e.what() << std::endl;
        std::cerr << "[Seed Data] Seeding bypassed. Local C++ core fallback will automatically pre-populate memory logs." << std::endl;
        return 1;
    }

    return 0;
}
