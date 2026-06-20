#include <iostream>
#include <drogon/drogon.h>
#include "server/http_server.cpp"
#include "database/db_connector.cpp"
#include "database/audit_log.cpp"

int main() {
    std::cout << "==================================================" << std::endl;
    std::cout << "     ZAMBIA VERIFY & ENFORCE (ZVE) SYSTEM        " << std::endl;
    std::cout << "     High-Performance Government Identity Core   " << std::endl;
    std::cout << "==================================================" << std::endl;

    try {
        // Step 1: Bootstrap the database pool
        // This will connect to PostgreSQL or fall back to mock WORM-DB
        zve::database::getDBConnector();

        // Step 2: Write bootstrapping event to WORM audit logs
        zve::database::getAuditLog().logEvent("SYSTEM_BOOTSTRAP", "SYSTEM", 
            "ZVE C++ Backend Core started. Multi-threaded listeners primed.");

        // Step 3: Initialize and start the Drogon server
        zve::server::HTTPServer::initAndStart();

        // Run the Drogon application loop
        drogon::app().run();

    } catch (const std::exception& e) {
        std::cerr << "[CRITICAL ERROR] ZVE Backend boot failure: " << e.what() << std::endl;
        return 1;
    }

    return 0;
}
