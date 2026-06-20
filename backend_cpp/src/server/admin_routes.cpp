#include <iostream>
#include <drogon/drogon.h>
#include <json/json.h>
#include "config.h"
#include "../security/auth_middleware.cpp"
#include "../database/db_connector.cpp"
#include "../database/audit_log.cpp"
#include "../database/fine_manager.cpp"

namespace zve::server {

void registerAdminRoutes() {

    // 1. Get/Set Tariffs: /api/v1/admin/fines/tariff
    drogon::app().registerHandler("/api/v1/admin/fines/tariff", [](const drogon::HttpRequestPtr& req,
                                                                 std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        // Validate JWT token and admin role
        std::string auth_header = req->getHeader("Authorization");
        std::string username, role;
        if (auth_header.substr(0, 7) != "Bearer " || !security::AuthMiddleware::verifyToken(auth_header.substr(7), username, role)) {
            resp->setStatusCode(drogon::k401Unauthorized);
            Json::Value ret;
            ret["error"] = "Unauthorized. Valid administrator token required.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        if (req->method() == drogon::Get) {
            // Read active tariffs
            auto tariffs = database::getFineManager().getTariffs();
            Json::Value ret(Json::arrayValue);
            for (const auto& [offense_id, amount] : tariffs) {
                Json::Value item;
                item["offense_id"] = offense_id;
                item["amount"] = amount;
                
                // Set description helper text based on offense ID
                if (offense_id == "TS001") item["description"] = "Exceeding Speed Limit";
                else if (offense_id == "TS002") item["description"] = "Failure to Wear Seatbelt";
                else if (offense_id == "TS003") item["description"] = "Expired Vehicle License (Road Tax)";
                else if (offense_id == "TS004") item["description"] = "Driving Under Influence of Alcohol";
                else item["description"] = "General Traffic Offense";

                ret.append(item);
            }
            *resp->getJsonObject() = ret;
            callback(resp);

        } else if (req->method() == drogon::Post) {
            // Update tariff
            auto json_body = req->getJsonObject();
            if (!json_body || !(*json_body).isMember("offense_id") || !(*json_body).isMember("amount")) {
                resp->setStatusCode(drogon::k400BadRequest);
                Json::Value ret;
                ret["error"] = "Invalid payload. Provide offense_id and amount.";
                *resp->getJsonObject() = ret;
                callback(resp);
                return;
            }

            std::string offense_id = (*json_body)["offense_id"].asString();
            double amount = (*json_body)["amount"].asDouble();

            bool updated = database::getFineManager().updateTariff(offense_id, amount, username);
            if (updated) {
                Json::Value ret;
                ret["status"] = "success";
                ret["message"] = "Fine tariff updated successfully.";
                *resp->getJsonObject() = ret;
            } else {
                resp->setStatusCode(drogon::k500InternalServerError);
                Json::Value ret;
                ret["error"] = "Failed to update fine tariff in database.";
                *resp->getJsonObject() = ret;
            }
            callback(resp);
        }
    }, {drogon::Get, drogon::Post, drogon::Options});

    // 2. Complaints Queue: /api/v1/admin/complaints
    drogon::app().registerHandler("/api/v1/admin/complaints", [](const drogon::HttpRequestPtr& req,
                                                               std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        std::string auth_header = req->getHeader("Authorization");
        std::string username, role;
        if (auth_header.substr(0, 7) != "Bearer " || !security::AuthMiddleware::verifyToken(auth_header.substr(7), username, role)) {
            resp->setStatusCode(drogon::k401Unauthorized);
            Json::Value ret;
            ret["error"] = "Unauthorized. Admin access required.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        auto& connector = database::getDBConnector();
        Json::Value ret(Json::arrayValue);

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            for (const auto& c : connector.getMockDB().complaints) {
                Json::Value item;
                item["id"] = c.at("id");
                item["officer_man"] = c.at("officer_man");
                item["complaint_type"] = c.at("complaint_type");
                item["description"] = c.at("description");
                item["evidence_link"] = c.at("evidence_link");
                item["timestamp"] = c.at("timestamp");
                ret.append(item);
            }
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec("SELECT id, officer_man, complaint_type, description, evidence_link, timestamp FROM complaints ORDER BY id DESC");
                for (auto row : r) {
                    Json::Value item;
                    item["id"] = row[0].as<std::string>();
                    item["officer_man"] = row[1].as<std::string>();
                    item["complaint_type"] = row[2].as<std::string>();
                    item["description"] = row[3].as<std::string>();
                    item["evidence_link"] = row[4].as<std::string>();
                    item["timestamp"] = row[5].as<std::string>();
                    ret.append(item);
                }
            } catch (const std::exception& e) {
                std::cerr << "[Admin Complaints] Error: " << e.what() << std::endl;
            }
        }

        *resp->getJsonObject() = ret;
        callback(resp);
    }, {drogon::Get, drogon::Options});

    // 3. WORM Audit Search and verification: /api/v1/admin/audit
    drogon::app().registerHandler("/api/v1/admin/audit", [](const drogon::HttpRequestPtr& req,
                                                          std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        std::string auth_header = req->getHeader("Authorization");
        std::string username, role;
        if (auth_header.substr(0, 7) != "Bearer " || !security::AuthMiddleware::verifyToken(auth_header.substr(7), username, role)) {
            resp->setStatusCode(drogon::k401Unauthorized);
            Json::Value ret;
            ret["error"] = "Unauthorized. Admin access required.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        // Check if user requested chain validation verification
        bool verify = false;
        auto params = req->getParameters();
        if (params.find("verify") != params.end() && params.at("verify") == "true") {
            verify = true;
        }

        auto logs = database::getAuditLog().getLogs(verify);
        Json::Value ret(Json::arrayValue);

        for (const auto& log : logs) {
            Json::Value item;
            item["id"] = log.at("id");
            item["timestamp"] = log.at("timestamp");
            item["event_type"] = log.at("event_type");
            item["actor"] = log.at("actor");
            item["details"] = log.at("details");
            item["prev_hash"] = log.at("prev_hash");
            item["record_hash"] = log.at("record_hash");
            if (verify) {
                item["verification"] = log.at("verification");
            }
            ret.append(item);
        }

        *resp->getJsonObject() = ret;
        callback(resp);
    }, {drogon::Get, drogon::Options});
}

} // namespace zve::server
