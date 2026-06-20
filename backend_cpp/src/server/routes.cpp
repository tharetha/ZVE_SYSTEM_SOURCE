#include <iostream>
#include <drogon/drogon.h>
#include <json/json.h>
#include "config.h"
#include "../security/auth_middleware.cpp"
#include "../database/db_connector.cpp"
#include "../database/audit_log.cpp"
#include "../database/fine_manager.cpp"
#include "../grpc/ai_client.cpp"

namespace zve::server {

void registerPublicRoutes() {
    
    // 1. Officer Login Endpoint: /api/v1/auth/officer
    drogon::app().registerHandler("/api/v1/auth/officer", [](const drogon::HttpRequestPtr& req,
                                                           std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");
        
        auto json_body = req->getJsonObject();
        if (!json_body || !(*json_body).isMember("man_number") || !(*json_body).isMember("password")) {
            resp->setStatusCode(drogon::k400BadRequest);
            Json::Value ret;
            ret["error"] = "Invalid request format. Provide man_number and password.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        std::string man_number = (*json_body)["man_number"].asString();
        std::string password = (*json_body)["password"].asString();
        std::string device_uuid = (*json_body).isMember("device_uuid") ? (*json_body)["device_uuid"].asString() : "MOCK_DEVICE_UUID";

        // Query officer credentials
        auto& connector = database::getDBConnector();
        bool valid = false;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            auto& officers = connector.getMockDB().officers;
            if (officers.find(man_number) != officers.end() && officers[man_number] == password) {
                valid = true;
            }
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec_params("SELECT password_hash FROM officers WHERE man_number = $1 AND active = true", man_number);
                if (!r.empty() && r[0][0].as<std::string>() == password) {
                    valid = true;
                }
            } catch (...) {
                valid = false;
            }
        }

        if (valid) {
            // Generate JWT Token
            std::string token = security::AuthMiddleware::generateToken(man_number, "officer");
            database::getAuditLog().logEvent("OFFICER_LOGIN", man_number, "Successfully logged in from device " + device_uuid);

            Json::Value ret;
            ret["status"] = "success";
            ret["token"] = token;
            ret["officer"] = man_number;
            *resp->getJsonObject() = ret;
        } else {
            database::getAuditLog().logEvent("FAILED_LOGIN_ATTEMPT", man_number, "Unauthorized login attempt from device " + device_uuid);
            resp->setStatusCode(drogon::k401Unauthorized);
            Json::Value ret;
            ret["error"] = "Authentication failed. Invalid MAN number or credentials.";
            *resp->getJsonObject() = ret;
        }
        callback(resp);
    }, {drogon::Post});

    // 2. Identity Verification: /api/v1/verify/identity
    drogon::app().registerHandler("/api/v1/verify/identity", [](const drogon::HttpRequestPtr& req,
                                                           std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        // Standard auth header check
        std::string auth_header = req->getHeader("Authorization");
        std::string officer_man = "ANONYMOUS";
        std::string role = "";
        
        if (auth_header.substr(0, 7) == "Bearer ") {
            std::string token = auth_header.substr(7);
            security::AuthMiddleware::verifyToken(token, officer_man, role);
        }

        auto json_body = req->getJsonObject();
        if (!json_body || !(*json_body).isMember("citizen_id") || !(*json_body).isMember("selfie_image") || !(*json_body).isMember("nrc_photo")) {
            resp->setStatusCode(drogon::k400BadRequest);
            Json::Value ret;
            ret["error"] = "Missing citizen_id, selfie_image, or nrc_photo in request.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        std::string citizen_id = (*json_body)["citizen_id"].asString();
        std::string selfie_base64 = (*json_body)["selfie_image"].asString();
        std::string nrc_photo_base64 = (*json_body)["nrc_photo"].asString();

        // Call the gRPC service with liveness and similarity calculation
        auto grpc_result = grpc::getAIClient().verifyFace(selfie_base64, nrc_photo_base64, citizen_id);

        Json::Value ret;
        ret["status"] = grpc_result.status;
        ret["confidence"] = grpc_result.confidence;
        ret["liveness_passed"] = grpc_result.liveness_passed;
        ret["liveness_score"] = grpc_result.liveness_score;
        ret["message"] = grpc_result.message;

        // Perform audit log mapping
        database::getAuditLog().logEvent("IDENTITY_VERIFICATION", officer_man, 
            "Identity verification for NRC: " + citizen_id + ". Result: " + grpc_result.status + " (Confidence: " + std::to_string(grpc_result.confidence) + ")");

        // Return appropriate HTTP status mapping based on decision tier
        if (grpc_result.status == "APPROVED") {
            resp->setStatusCode(drogon::k200Ok);
        } else if (grpc_result.status == "MANUAL_REVIEW") {
            resp->setStatusCode(drogon::k200Ok); // Return 200 with review flag
        } else {
            resp->setStatusCode(drogon::k403Forbidden);
        }

        *resp->getJsonObject() = ret;
        callback(resp);
    }, {drogon::Post});

    // 3. Issue Traffic Fine: /api/v1/fine/issue
    drogon::app().registerHandler("/api/v1/fine/issue", [](const drogon::HttpRequestPtr& req,
                                                           std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        std::string auth_header = req->getHeader("Authorization");
        std::string officer_man, role;
        if (auth_header.substr(0, 7) != "Bearer " || !security::AuthMiddleware::verifyToken(auth_header.substr(7), officer_man, role)) {
            resp->setStatusCode(drogon::k401Unauthorized);
            Json::Value ret;
            ret["error"] = "Unauthorized. Invalid JWT Token.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        auto json_body = req->getJsonObject();
        if (!json_body || !(*json_body).isMember("citizen_nrc") || !(*json_body).isMember("offense_id") || 
            !(*json_body).isMember("vehicle_plate") || !(*json_body).isMember("gps_location") || 
            !(*json_body).isMember("amount") || !(*json_body).isMember("signature")) {
            resp->setStatusCode(drogon::k400BadRequest);
            Json::Value ret;
            ret["error"] = "Missing fine parameter(s). Required: citizen_nrc, offense_id, vehicle_plate, gps_location, amount, signature.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        std::string citizen_nrc = (*json_body)["citizen_nrc"].asString();
        std::string offense_id = (*json_body)["offense_id"].asString();
        std::string vehicle_plate = (*json_body)["vehicle_plate"].asString();
        std::string gps_location = (*json_body)["gps_location"].asString();
        double amount = (*json_body)["amount"].asDouble();
        std::string signature = (*json_body)["signature"].asString();

        // Let FineManager validate against active tariffs and store the record
        bool status = database::getFineManager().issueFine(
            officer_man, citizen_nrc, offense_id, vehicle_plate, gps_location, amount, signature
        );

        if (status) {
            Json::Value ret;
            ret["status"] = "success";
            ret["message"] = "Fine issued and synchronized.";
            *resp->getJsonObject() = ret;
        } else {
            resp->setStatusCode(drogon::k400BadRequest);
            Json::Value ret;
            ret["status"] = "failed";
            ret["error"] = "Fine tariff check failed or invalid violation code. Tamper alert logged.";
            *resp->getJsonObject() = ret;
        }

        callback(resp);
    }, {drogon::Post});

    // 4. Submit Citizen Complaint: /api/v1/complaint/submit
    drogon::app().registerHandler("/api/v1/complaint/submit", [](const drogon::HttpRequestPtr& req,
                                                           std::function<void(const drogon::HttpResponsePtr&)>&& callback) {
        auto resp = drogon::HttpResponse::newHttpJsonResponse();
        resp->addHeader("Access-Control-Allow-Origin", "*");

        auto json_body = req->getJsonObject();
        if (!json_body || !(*json_body).isMember("officer_man") || !(*json_body).isMember("complaint_type") || !(*json_body).isMember("description")) {
            resp->setStatusCode(drogon::k400BadRequest);
            Json::Value ret;
            ret["error"] = "Missing complaint details. Required: officer_man, complaint_type, description.";
            *resp->getJsonObject() = ret;
            callback(resp);
            return;
        }

        std::string officer_man = (*json_body)["officer_man"].asString();
        std::string complaint_type = (*json_body)["complaint_type"].asString();
        std::string description = (*json_body)["description"].asString();
        std::string evidence_link = (*json_body).isMember("evidence_link") ? (*json_body)["evidence_link"].asString() : "";

        auto& connector = database::getDBConnector();
        bool success = false;
        int complaint_count = 0;

        if (connector.isMocked()) {
            std::lock_guard<std::mutex> lock(connector.getMutex());
            std::map<std::string, std::string> comp;
            comp["id"] = std::to_string(connector.getMockDB().complaints.size() + 1);
            comp["officer_man"] = officer_man;
            comp["complaint_type"] = complaint_type;
            comp["description"] = description;
            comp["evidence_link"] = evidence_link;
            comp["timestamp"] = "2026-06-04 12:00:00";
            connector.getMockDB().complaints.push_back(comp);
            success = true;

            // Count complaints in the mock database
            for (const auto& c : connector.getMockDB().complaints) {
                if (c.at("officer_man") == officer_man) {
                    complaint_count++;
                }
            }
        } else {
            try {
                pqxx::connection* c = connector.getConn();
                pqxx::work w(*c);
                w.exec_params(
                    "INSERT INTO complaints (officer_man, complaint_type, description, evidence_link, timestamp) "
                    "VALUES ($1, $2, $3, $4, NOW())",
                    officer_man, complaint_type, description, evidence_link
                );
                w.commit();
                success = true;

                // Query database for complaints count on this officer in past 7 days
                pqxx::nontransaction nt(*c);
                pqxx::result r = nt.exec_params(
                    "SELECT COUNT(*) FROM complaints WHERE officer_man = $1 AND timestamp >= NOW() - INTERVAL '7 days'",
                    officer_man
                );
                complaint_count = r[0][0].as<int>();
            } catch (const std::exception& e) {
                std::cerr << "[Complaint] Error: " << e.what() << std::endl;
            }
        }

        if (success) {
            database::getAuditLog().logEvent("COMPLAINT_SUBMITTED", "CITIZEN", 
                "Registered complaint type: " + complaint_type + " against officer MAN: " + officer_man);

            // Auto-Flag Logic: If an officer receives >3 complaints in 7 days, automatically suspend API access & flag
            if (complaint_count >= 3) {
                database::getAuditLog().logEvent("OFFICER_SUSPENDED_AUTO", "SYSTEM", 
                    "Officer MAN: " + officer_man + " automatically suspended. Received " + std::to_string(complaint_count) + " complaints in past 7 days.");
                
                // Suspend access in database
                if (connector.isMocked()) {
                    // Simulated suspension - log warning or change state if wanted
                } else {
                    try {
                        pqxx::connection* c = connector.getConn();
                        pqxx::work w(*c);
                        w.exec_params("UPDATE officers SET active = false WHERE man_number = $1", officer_man);
                        w.commit();
                    } catch (...) {}
                }
            }

            Json::Value ret;
            ret["status"] = "success";
            ret["message"] = "Complaint filed successfully and flagged for review.";
            ret["officer_suspended"] = (complaint_count >= 3);
            *resp->getJsonObject() = ret;
        } else {
            resp->setStatusCode(drogon::k500InternalServerError);
            Json::Value ret;
            ret["error"] = "Database error processing complaint.";
            *resp->getJsonObject() = ret;
        }

        callback(resp);
    }, {drogon::Post});
}

} // namespace zve::server
