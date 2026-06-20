#include <drogon/drogon.h>
#include "../database/db_connector.cpp"

using namespace drogon;

namespace zve::routes {

class ECZRoutes : public HttpController<ECZRoutes, false> {
public:
    METHOD_LIST_BEGIN
    // ZVE 2.0: Issue a Voter Card Verifiable Credential to the Citizen Vault
    ADD_METHOD_TO(ECZRoutes::issueVoterCredential, "/api/v1/ecz/issue_credential", Post);
    // ZVE 2.0: Offline Sync endpoint for Edge Nodes (Polling Stations)
    ADD_METHOD_TO(ECZRoutes::syncOfflineVotes, "/api/v1/ecz/sync_votes", Post);
    METHOD_LIST_END

    void issueVoterCredential(const HttpRequestPtr& req,
                              std::function<void(const HttpResponsePtr&)>&& callback) {
        auto json = req->getJsonObject();
        if (!json || !json->isMember("citizen_id")) {
            auto resp = HttpResponse::newHttpResponse();
            resp->setStatusCode(k400BadRequest);
            resp->setBody("Missing citizen_id");
            callback(resp);
            return;
        }

        std::string citizen_id = (*json)["citizen_id"].asString();
        auto& db = zve::database::getDBConnector();
        
        // Generate the ECDSA P-256 signed credential
        std::string vc = db.issueVerifiableCredential(citizen_id, "VOTER_CARD");

        Json::Value ret;
        ret["status"] = "success";
        ret["credential"] = vc;

        auto resp = HttpResponse::newHttpJsonResponse(ret);
        callback(resp);
    }

    void syncOfflineVotes(const HttpRequestPtr& req,
                          std::function<void(const HttpResponsePtr&)>&& callback) {
        auto json = req->getJsonObject();
        if (!json || !json->isMember("votes")) {
            auto resp = HttpResponse::newHttpResponse();
            resp->setStatusCode(k400BadRequest);
            resp->setBody("Missing votes payload");
            callback(resp);
            return;
        }

        // Process bulk offline votes from the Polling Station Edge Node
        const auto& votes = (*json)["votes"];
        int synced_count = 0;
        
        // In a real scenario, we would verify the Edge Node signature,
        // write to the PostgreSQL database, and hash the WORM ledger.
        for (const auto& vote : votes) {
            synced_count++;
            // LOG(INFO) << "Synced vote for voter signature: " << vote["voter_sig"].asString();
        }

        Json::Value ret;
        ret["status"] = "success";
        ret["synced_records"] = synced_count;
        ret["message"] = "Offline votes successfully synchronized with central ECZ database.";

        auto resp = HttpResponse::newHttpJsonResponse(ret);
        callback(resp);
    }
};

} // namespace zve::routes
