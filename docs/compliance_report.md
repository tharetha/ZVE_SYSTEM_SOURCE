# ZDPA Compliance Mapping Report

**Product**: Zambia Verify & Enforce (ZVE) System  
**Framework**: Zambia Data Protection Act (ZDPA) No. 3 of 2021  
**Scope**: MVP Biometric & Traffic Citations Review  

This report outlines how the architectural and functional implementations of the ZVE system directly satisfy the legal provisions of the Zambia Data Protection Act No. 3 of 2021.

---

## 1. Compliance Mapping Matrix

| ZDPA Section | Legal Requirement | ZVE Technical Implementation | Compliance Status |
| :--- | :--- | :--- | :--- |
| **Section 12** | **Principles of Data Protection** | Data is processed lawfully, limited to traffic enforcement scope, and encrypted at rest. | **COMPLIANT** |
| **Section 14** | **Data Sovereignty (Local Storage)** | Biometric verification occurs on local servers (192.168.x.x networks) inside SZI. | **COMPLIANT** |
| **Section 32** | **Processing of Sensitive Data** | Biometrics (facial matching) processed only upon scanning a citizen's dynamic QR code. | **COMPLIANT** |
| **Section 35** | **Security & Encryption** | Facial templates encrypted in PostgreSQL using OpenSSL **AES-256-GCM**. | **COMPLIANT** |
| **Section 52** | **Mandatory 24h Breach Notification** | Automated detection of decryption errors or chain breaks triggers instant system alert. | **COMPLIANT** |
| **Section 53** | **Immutable Records & Audit Trail** | WORM-compliant system logging featuring **SHA-256 hash chaining** on all database changes. | **COMPLIANT** |

---

## 2. Technical Implementations Breakdown

### 2.1 Data Sovereignty (ZDPA Section 14)
*   **Provision**: Personal data must be stored in server centers located inside the Republic of Zambia.
*   **Enforcement**: ZVE forbids cloud routing of biometric files. All gRPC connections to the AI facial matcher (`backend_python`) are bound to private government intranets (localhost or 192.168.x.x addresses).

### 2.2 Security of Processing (ZDPA Section 35)
*   **Provision**: Data controllers must implement appropriate technical measures to prevent unauthorized access.
*   **Enforcement**: Raw images (selfies/NRC photos) are processed in memory and never written to disk in plain text. Biometric template embeddings are protected in PostgreSQL using **AES-256-GCM** encryption, binding the cryptographic integrity tag to prevent record modification.

### 2.3 Tamper-Evident Records (ZDPA Section 53)
*   **Provision**: The data processor must keep secure records of all operations.
*   **Enforcement**: The C++ core implements a cryptographic ledger where every record is hashed with the previous record's signature. Administrators can verify this chain at any time to guarantee that no officer login, verification, or fine has been deleted or backdated.
