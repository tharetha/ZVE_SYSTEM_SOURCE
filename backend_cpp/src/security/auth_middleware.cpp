#include <iostream>
#include <string>
#include <sstream>
#include <vector>
#include <openssl/hmac.h>
#include <openssl/evp.h>
#include "config.h"

namespace zve::security {

class AuthMiddleware {
private:
    static std::string base64UrlEncode(const std::string& input) {
        static const char* lookup = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
        std::string out;
        int val = 0, valb = -6;
        for (unsigned char c : input) {
            val = (val << 8) + c;
            valb += 8;
            while (valb >= 0) {
                out.push_back(lookup[(val >> valb) & 0x3F]);
                valb -= 6;
            }
        }
        if (valb > -6) out.push_back(lookup[((val << 8) >> (valb + 8)) & 0x3F]);
        return out;
    }

    static std::string base64UrlDecode(const std::string& input) {
        static const int lookup[] = {
            -1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,
            -1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,62,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,
            -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,-1,-1,-1,-1,63,
            -1,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,-1,-1,-1,-1,-1
        };
        std::string out;
        int val = 0, valb = -8;
        for (char c : input) {
            if (c == '=') break;
            int idx = static_cast<int>(c);
            if (idx >= 128 || lookup[idx] == -1) return "";
            val = (val << 6) + lookup[idx];
            valb += 6;
            if (valb >= 0) {
                out.push_back(char((val >> valb) & 0xFF));
                valb -= 8;
            }
        }
        return out;
    }

    static std::string calculateHMACSHA256(const std::string& data, const std::string& key) {
        unsigned char hash[32];
        unsigned int len = 32;
        HMAC(EVP_sha256(), key.c_str(), key.length(), 
             reinterpret_cast<const unsigned char*>(data.c_str()), data.length(), 
             hash, &len);
        
        return std::string(reinterpret_cast<char*>(hash), len);
    }

public:
    // Generate simple JWT (Header.Payload.Signature) for testing
    static std::string generateToken(const std::string& username, const std::string& role) {
        std::string header = R"({"alg":"HS256","typ":"JWT"})";
        std::string payload = R"({"sub":")" + username + R"(","role":")" + role + R"(","exp":32503680000})"; // Far future expiry

        std::string encoded_header = base64UrlEncode(header);
        std::string encoded_payload = base64UrlEncode(payload);
        
        std::string signing_input = encoded_header + "." + encoded_payload;
        std::string signature = calculateHMACSHA256(signing_input, zve::config::JWT_SECRET);
        std::string encoded_signature = base64UrlEncode(signature);

        return signing_input + "." + encoded_signature;
    }

    // Verify JWT and return identity & role
    static bool verifyToken(const std::string& token, std::string& out_username, std::string& out_role) {
        std::vector<std::string> parts;
        std::stringstream ss(token);
        std::string item;
        while (std::getline(ss, item, '.')) {
            parts.push_back(item);
        }

        if (parts.size() != 3) {
            return false;
        }

        std::string signing_input = parts[0] + "." + parts[1];
        std::string computed_sig = calculateHMACSHA256(signing_input, zve::config::JWT_SECRET);
        std::string expected_encoded_sig = base64UrlEncode(computed_sig);

        if (parts[2] != expected_encoded_sig) {
            return false;
        }

        // Decode payload
        std::string payload = base64UrlDecode(parts[1]);
        if (payload.empty()) return false;

        // Simple JSON extractor for sub and role
        size_t sub_pos = payload.find("\"sub\":\"");
        if (sub_pos != std::string::npos) {
            size_t sub_end = payload.find("\"", sub_pos + 7);
            out_username = payload.substr(sub_pos + 7, sub_end - (sub_pos + 7));
        }

        size_t role_pos = payload.find("\"role\":\"");
        if (role_pos != std::string::npos) {
            size_t role_end = payload.find("\"", role_pos + 8);
            out_role = payload.substr(role_pos + 8, role_end - (role_pos + 8));
        }

        return !out_username.empty();
    }
};

} // namespace zve::security
