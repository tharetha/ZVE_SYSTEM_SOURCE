#include <iostream>
#include <memory>
#include <string>
#include <chrono>
#include <grpcpp/grpcpp.h>
#include "ai_service.grpc.pb.h"
#include "config.h"

namespace zve::grpc {

class AIClient {
private:
    std::unique_ptr<zve::AIService::Stub> stub_;

public:
    AIClient() {
        std::shared_ptr<::grpc::Channel> channel = ::grpc::CreateChannel(
            zve::config::AI_SERVICE_ENDPOINT, 
            ::grpc::InsecureChannelCredentials()
        );
        stub_ = zve::AIService::NewStub(channel);
    }

    struct FaceVerificationResult {
        std::string status; // APPROVED, MANUAL_REVIEW, REJECTED
        float confidence = 0.0f;
        float liveness_score = 0.0f;
        bool liveness_passed = false;
        std::string message;
        bool fallback_active = false;
    };

    FaceVerificationResult verifyFace(const std::string& selfie_bytes, const std::string& nrc_bytes, const std::string& citizen_id) {
        FaceVerificationResult result;
        
        // Prepare Request
        zve::VerifyFaceRequest request;
        request.set_selfie_image(selfie_bytes);
        request.set_nrc_photo(nrc_bytes);
        request.set_citizen_id(citizen_id);

        zve::VerifyFaceResponse response;
        ::grpc::ClientContext context;

        // Implement gRPC Deadline (Timeout) of 5 seconds
        auto deadline = std::chrono::system_clock::now() + std::chrono::seconds(5);
        context.set_deadline(deadline);

        // Make Remote Procedure Call
        ::grpc::Status status = stub_->VerifyFace(&context, request, &response);

        if (status.ok()) {
            result.confidence = response.confidence();
            result.liveness_score = response.liveness_score();
            result.liveness_passed = response.liveness_passed();
            result.message = response.message();
            
            if (response.status() == zve::VerifyFaceResponse::APPROVED) {
                result.status = "APPROVED";
            } else if (response.status() == zve::VerifyFaceResponse::MANUAL_REVIEW) {
                result.status = "MANUAL_REVIEW";
            } else {
                result.status = "REJECTED";
            }
            result.fallback_active = false;
        } else {
            // Fallback Mock Logic in case Python AI service is down/compiling
            std::cerr << "[AIClient Warning] gRPC call failed: " << status.error_message() 
                      << " (Code: " << status.error_code() << "). Invoking local AI fallback..." << std::endl;
            
            result.fallback_active = true;
            // Generate a deterministic confidence score based on the citizen_id length
            // to make the MVP demo predictable and interactive
            float simulated_confidence = 0.96f; // Default Approved
            if (citizen_id.find("MANUAL") != std::string::npos || citizen_id.length() % 3 == 1) {
                simulated_confidence = 0.78f; // Tier 2 Manual Review
            } else if (citizen_id.find("REJECT") != std::string::npos || citizen_id.length() % 3 == 2) {
                simulated_confidence = 0.45f; // Tier 3 Rejected
            }

            result.confidence = simulated_confidence;
            result.liveness_score = 0.92f;
            result.liveness_passed = true;

            if (simulated_confidence >= 0.95f) {
                result.status = "APPROVED";
                result.message = "Auto-approved: High confidence match (local mock).";
            } else if (simulated_confidence >= 0.60f) {
                result.status = "MANUAL_REVIEW";
                result.message = "Flagged for Manual Review: Medium confidence match (local mock).";
            } else {
                result.status = "REJECTED";
                result.message = "Rejected: Low confidence match. Secondary authentication required (local mock).";
            }
        }

        return result;
    }
};

inline AIClient& getAIClient() {
    static AIClient client;
    return client;
}

} // namespace zve::grpc
