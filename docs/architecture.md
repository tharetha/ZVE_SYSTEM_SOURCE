# System Architecture: Zambia Verify & Enforce (ZVE)

The Zambia Verify & Enforce (ZVE) System is designed as a secure, high-performance, government-grade digital identity and traffic citation platform. It incorporates microservice isolation, local biometric data residency (Data Sovereignty), and tamper-evident forensic accounting.

---

## 1. Network & Component Architecture

```mermaid
graph TD
    classDef cpp fill:#132B4F,stroke:#0EA5E9,stroke-width:2px,color:#fff;
    classDef python fill:#1e1e2f,stroke:#10B981,stroke-width:2px,color:#fff;
    classDef react fill:#0B0F19,stroke:#0EA5E9,stroke-width:2px,color:#fff;
    classDef flutter fill:#151D30,stroke:#10B981,stroke-width:2px,color:#fff;
    classDef database fill:#0F172A,stroke:#64748B,stroke-width:2px,color:#fff;

    subgraph Client Apps
        C[Citizen Wallet]:::flutter
        O[Officer Enforcer]:::flutter
        D[React Admin Super Dashboard]:::react
    end

    subgraph Gov Network [Security Edge Network]
        Gateway[C++ Drogon Core Core Gateway: 8080]:::cpp
        AIService[Python AI Microservice: 50051]:::python
        Postgres[(PostgreSQL DB: 5432)]:::database
        Redis[(Redis Cache: 6379)]:::database
    end

    C -->|HTTPS/JSON| Gateway
    O -->|HTTPS/JSON| Gateway
    D -->|HTTPS/JSON & WebSockets| Gateway
    
    Gateway -->|gRPC/Proto3| AIService
    Gateway -->|libpqxx| Postgres
    Gateway -->|hiredis| Redis
```

---

## 2. Ports and Communications Protocol

| Component | Technology | Default Port | Communication Type | Security Level |
| :--- | :--- | :--- | :--- | :--- |
| **C++ Core Gateway** | Drogon | `8080` | HTTP / WebSockets | TLS 1.3 / JWT |
| **AI Microservice** | FastAPI / gRPC | `8000` / `50051` | gRPC over HTTP/2 | Localhost Isolated |
| **React Dashboard** | Vite / React 18 | `5173` | Static Web Assets | HTTPS |
| **Database Store** | PostgreSQL | `5432` | TCP Connection | SSL Required |
| **Cache Cluster** | Redis | `6379` | TCP Connection | Localhost Binded |

---

## 3. Security Engine & Encryption Details

### 3.1 Biometric Template Protection (AES-256-GCM)
Citizen biometric templates (facial embeddings) are encrypted prior to insertion into PostgreSQL using OpenSSL's Advanced Encryption Standard (AES) in Galois/Counter Mode (GCM) with a 256-bit key length.
*   **IV Length**: 12 bytes.
*   **Authentication Tag**: 16 bytes (appended to payload to guarantee cipher text integrity).
*   **Format**: `hex(ciphertext):hex(tag)`

### 3.2 Offline QR Signature Verification (ECDSA P-256)
Citizen Wallets generate dynamic QR codes refreshing every 30 seconds. The QR code contains a payload signed by the government central PKI root authority:
*   **Algorithm**: Elliptic Curve Digital Signature Algorithm (ECDSA) on the SECG P-256 curve NID (`prime256v1`).
*   **Payload structure**: `nrc_number|timestamp|revocation_status`
*   **Signature verify**: Officers scan the QR, extract the signature, and verify against the public key stored inside the enforcer's local secure database (Hive). This allows **100% offline verification** at checkpoints with no active network connectivity.

### 3.3 Forensic WORM Audit Logs (Tamper-Evident Chaining)
WORM (Write Once Read Many) compliance is achieved through a SHA-256 hash chaining system. Every logged system action is bound to the hash of the preceding record:

$$\text{record\_hash}_k = \text{SHA-256}(\text{timestamp} \mathbin{\Vert} \text{event\_type} \mathbin{\Vert} \text{actor} \mathbin{\Vert} \text{details} \mathbin{\Vert} \text{record\_hash}_{k-1})$$

A break in this hash chain points to an unauthorized database modification (tampering) and is automatically highlighted on the forensic dashboard page.
