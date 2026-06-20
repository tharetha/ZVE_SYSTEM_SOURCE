#include <iostream>
#include <drogon/drogon.h>
#include "config.h"

// Forward declarations of routes registration
namespace zve::server {
    void registerPublicRoutes();
    void registerAdminRoutes();
}

namespace zve::server {

class HTTPServer {
public:
    static void initAndStart() {
        std::cout << "[HTTPServer] Initializing Drogon HTTP server on " 
                  << zve::config::SERVER_HOST << ":" << zve::config::SERVER_PORT << "..." << std::endl;
        
        // Register API routes
        registerPublicRoutes();
        registerAdminRoutes();

        // Enable CORS (Cross-Origin Resource Sharing) filter to support the React Dashboard
        drogon::app().registerFilterAdvice([](const drogon::HttpRequestPtr &req,
                                              drogon::FilterAdviceCallback &&cb,
                                              const drogon::HttpResponsePtr &resp) {
            resp->addHeader("Access-Control-Allow-Origin", "*");
            resp->addHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
            resp->addHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
            cb(resp);
        });

        // Add OPTIONS endpoint globally for preflight requests
        drogon::app().registerHandler("/api/v1/{path}", [](const drogon::HttpRequestPtr& req,
                                                           std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
            auto resp = drogon::HttpResponse::newHttpResponse();
            resp->addHeader("Access-Control-Allow-Origin", "*");
            resp->addHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
            resp->addHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
            resp->setStatusCode(drogon::k204NoContent);
            callback(resp);
        }, {drogon::Options});

        // Start listening
        drogon::app().addListener(zve::config::SERVER_HOST, zve::config::SERVER_PORT);
        
        // Run in multi-threaded mode (concurrency control)
        drogon::app().setThreadNum(16);
    }
};

} // namespace zve::server
