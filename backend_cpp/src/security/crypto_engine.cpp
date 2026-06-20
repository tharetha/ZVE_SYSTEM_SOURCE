#include <iostream>
#include <string>
#include <vector>
#include <iomanip>
#include <sstream>
#include <openssl/evp.h>
#include <openssl/pem.h>
#include <openssl/err.h>
#include <openssl/rand.h>
#include "config.h"

namespace zve::security {

class CryptoEngine {
private:
    EVP_PKEY* ecdsa_keypair = nullptr;

    // Helper to log OpenSSL errors
    void logSSLErrors() {
        unsigned long errCode;
        while ((errCode = ERR_get_error()) != 0) {
            char* errBuf = ERR_error_string(errCode, nullptr);
            std::cerr << "[CryptoEngine Error] " << errBuf << std::endl;
        }
    }

public:
    CryptoEngine() {
        // Initialize OpenSSL Algorithms and Error strings
        OpenSSL_add_all_algorithms();
        ERR_load_crypto_strings();
        
        // Generate a P-256 ECDSA Keypair for signing/verifying
        EVP_PKEY_CTX* ctx = EVP_PKEY_CTX_new_id(EVP_PKEY_EC, nullptr);
        if (ctx) {
            if (EVP_PKEY_keygen_init(ctx) > 0) {
                if (EVP_PKEY_CTX_set_ec_paramgen_curve_nid(ctx, NID_X9_62_prime256v1) > 0) {
                    if (EVP_PKEY_keygen(ctx, &ecdsa_keypair) <= 0) {
                        std::cerr << "[CryptoEngine] Failed to generate ECDSA keypair." << std::endl;
                        logSSLErrors();
                    }
                }
            }
            EVP_PKEY_CTX_free(ctx);
        }
    }

    ~CryptoEngine() {
        if (ecdsa_keypair) {
            EVP_PKEY_free(ecdsa_keypair);
        }
        EVP_cleanup();
        ERR_free_strings();
    }

    // AES-256-GCM Encryption
    std::string encryptBiometrics(const std::string& plaintext) {
        std::string key = zve::config::BIOMETRIC_AES_KEY;
        std::string iv_str = zve::config::AES_IV;

        EVP_CIPHER_CTX* ctx = EVP_CIPHER_CTX_new();
        if (!ctx) return "";

        int len = 0;
        int ciphertext_len = 0;
        std::vector<unsigned char> ciphertext(plaintext.size() + 16);
        unsigned char tag[16];

        if (EVP_EncryptInit_ex(ctx, EVP_aes_256_gcm(), nullptr, nullptr, nullptr) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        if (EVP_EncryptInit_ex(ctx, nullptr, nullptr, 
                               reinterpret_cast<const unsigned char*>(key.c_str()), 
                               reinterpret_cast<const unsigned char*>(iv_str.c_str())) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        if (EVP_EncryptUpdate(ctx, ciphertext.data(), &len, 
                              reinterpret_cast<const unsigned char*>(plaintext.c_str()), plaintext.size()) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }
        ciphertext_len = len;

        if (EVP_EncryptFinal_ex(ctx, ciphertext.data() + len, &len) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }
        ciphertext_len += len;

        // Get tag
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_GET_TAG, 16, tag) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        EVP_CIPHER_CTX_free(ctx);

        // Package as: hex(ciphertext) + ":" + hex(tag)
        std::stringstream ss;
        for (int i = 0; i < ciphertext_len; ++i) {
            ss << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(ciphertext[i]);
        }
        ss << ":";
        for (int i = 0; i < 16; ++i) {
            ss << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(tag[i]);
        }

        return ss.str();
    }

    // AES-256-GCM Decryption
    std::string decryptBiometrics(const std::string& hex_payload) {
        std::string key = zve::config::BIOMETRIC_AES_KEY;
        std::string iv_str = zve::config::AES_IV;

        size_t colon_pos = hex_payload.find(':');
        if (colon_pos == std::string::npos) return "";

        std::string cipher_hex = hex_payload.substr(0, colon_pos);
        std::string tag_hex = hex_payload.substr(colon_pos + 1);

        // Convert hex back to bytes
        auto hex_to_bytes = [](const std::string& hex) -> std::vector<unsigned char> {
            std::vector<unsigned char> bytes;
            for (size_t i = 0; i < hex.length(); i += 2) {
                std::string byteString = hex.substr(i, 2);
                unsigned char byte = static_cast<unsigned char>(strtol(byteString.c_str(), nullptr, 16));
                bytes.push_back(byte);
            }
            return bytes;
        };

        std::vector<unsigned char> ciphertext = hex_to_bytes(cipher_hex);
        std::vector<unsigned char> tag = hex_to_bytes(tag_hex);

        EVP_CIPHER_CTX* ctx = EVP_CIPHER_CTX_new();
        if (!ctx) return "";

        std::vector<unsigned char> decrypted(ciphertext.size());
        int len = 0;
        int decrypted_len = 0;

        if (EVP_DecryptInit_ex(ctx, EVP_aes_256_gcm(), nullptr, nullptr, nullptr) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        if (EVP_DecryptInit_ex(ctx, nullptr, nullptr, 
                               reinterpret_cast<const unsigned char*>(key.c_str()), 
                               reinterpret_cast<const unsigned char*>(iv_str.c_str())) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        if (EVP_DecryptUpdate(ctx, decrypted.data(), &len, ciphertext.data(), ciphertext.size()) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }
        decrypted_len = len;

        // Set expected tag
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_TAG, 16, tag.data()) != 1) {
            EVP_CIPHER_CTX_free(ctx);
            return "";
        }

        int ret = EVP_DecryptFinal_ex(ctx, decrypted.data() + len, &len);
        EVP_CIPHER_CTX_free(ctx);

        if (ret > 0) {
            decrypted_len += len;
            return std::string(reinterpret_cast<char*>(decrypted.data()), decrypted_len);
        } else {
            std::cerr << "[CryptoEngine] Biometric decryption integrity check failed!" << std::endl;
            return "";
        }
    }

    // ECDSA Sign (P-256)
    std::string signPayload(const std::string& message) {
        if (!ecdsa_keypair) return "";

        EVP_MD_CTX* ctx = EVP_MD_CTX_new();
        if (!ctx) return "";

        if (EVP_DigestSignInit(ctx, nullptr, EVP_sha256(), nullptr, ecdsa_keypair) != 1) {
            EVP_MD_CTX_free(ctx);
            return "";
        }

        if (EVP_DigestSignUpdate(ctx, message.c_str(), message.size()) != 1) {
            EVP_MD_CTX_free(ctx);
            return "";
        }

        size_t sig_len = 0;
        if (EVP_DigestSignFinal(ctx, nullptr, &sig_len) != 1) {
            EVP_MD_CTX_free(ctx);
            return "";
        }

        std::vector<unsigned char> signature(sig_len);
        if (EVP_DigestSignFinal(ctx, signature.data(), &sig_len) != 1) {
            EVP_MD_CTX_free(ctx);
            return "";
        }

        EVP_MD_CTX_free(ctx);

        // Convert signature to hex representation
        std::stringstream ss;
        for (size_t i = 0; i < sig_len; ++i) {
            ss << std::hex << std::setw(2) << std::setfill('0') << static_cast<int>(signature[i]);
        }
        return ss.str();
    }

    // ECDSA Verify (P-256)
    bool verifyPayload(const std::string& message, const std::string& signature_hex) {
        if (!ecdsa_keypair) return false;

        auto hex_to_bytes = [](const std::string& hex) -> std::vector<unsigned char> {
            std::vector<unsigned char> bytes;
            for (size_t i = 0; i < hex.length(); i += 2) {
                std::string byteString = hex.substr(i, 2);
                unsigned char byte = static_cast<unsigned char>(strtol(byteString.c_str(), nullptr, 16));
                bytes.push_back(byte);
            }
            return bytes;
        };

        std::vector<unsigned char> signature = hex_to_bytes(signature_hex);

        EVP_MD_CTX* ctx = EVP_MD_CTX_new();
        if (!ctx) return false;

        if (EVP_DigestVerifyInit(ctx, nullptr, EVP_sha256(), nullptr, ecdsa_keypair) != 1) {
            EVP_MD_CTX_free(ctx);
            return false;
        }

        if (EVP_DigestVerifyUpdate(ctx, message.c_str(), message.size()) != 1) {
            EVP_MD_CTX_free(ctx);
            return false;
        }

        int status = EVP_DigestVerifyFinal(ctx, signature.data(), signature.size());
        EVP_MD_CTX_free(ctx);

        return (status == 1);
    }
};

// Global singleton instance for easy backend access
inline CryptoEngine& getCryptoEngine() {
    static CryptoEngine engine;
    return engine;
}

} // namespace zve::security
