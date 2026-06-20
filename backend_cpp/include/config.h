#pragma once
#include <string>

namespace zve::config {
    // Server Configuration
    inline const std::string SERVER_HOST = "0.0.0.0";
    inline const uint16_t SERVER_PORT = 8080;
    inline const std::string JWT_SECRET = "SmartZambiaInstituteRootSecKey2026";
    
    // Database Configuration
    inline const std::string DB_CONN_STR = "host=localhost port=5432 dbname=zve_db user=zve_user password=zve_password sslmode=disable";
    inline const std::string REDIS_HOST = "127.0.0.1";
    inline const uint16_t REDIS_PORT = 6379;

    // AI gRPC Microservice Endpoint
    inline const std::string AI_SERVICE_ENDPOINT = "localhost:50051";

    // Decryption / Encryption Key for Biometrics (AES-256-GCM)
    // 32-byte key for AES-256
    inline const std::string BIOMETRIC_AES_KEY = "ZambiaDataProtectionActComplianceK"; // 32 chars + null
    inline const std::string AES_IV = "RTSAZambia2026"; // 12-byte IV + null

    // Government Authority Credentials (for Handover / Signing)
    inline const std::string GOVT_ISSUER_NAME = "Smart Zambia Institute & RTSA";
}
