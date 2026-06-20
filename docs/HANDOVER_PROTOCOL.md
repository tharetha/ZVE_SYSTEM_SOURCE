# Government Handover Strategy & Protocol

This document details the transition strategy to hand over ownership of the "Zambia Verify & Enforce" (ZVE) System to the **Smart Zambia Institute (SZI)** and the **Road Transport and Safety Agency (RTSA)**.

---

## 1. Governance & Legal Transfer

Under the **Zambia Data Protection Act No. 3 of 2021 (ZDPA)**, the developers act as the *Data Processor*, while the government entity is the *Data Controller*. 

### 1.1 Appointing Data Protection Officer (DPO)
SZI must appoint a registered DPO within 14 days of system takeover. The DPO's registration number must be loaded into the server environment files:
*   `DPA_CONTROLLER_NAME="Smart Zambia Institute"`
*   `DPA_DPO_REGISTRATION_ID="ZDPA-DPO-XXXX"`

---

## 2. Cryptographic Key Custody Transition

All encryption and signing keys must be rotated immediately upon deployment of the production server.

```mermaid
sequenceDiagram
    participant Dev as Development Team
    participant Gov as Smart Zambia Institute (SZI)
    participant HSM as Government HSM Node

    Dev->>Gov: 1. Deliver Codebase & Deployment Scripts
    Gov->>HSM: 2. Generate New P-256 ECDSA Keypair in HSM
    Gov->>Gov: 3. Replace BIOMETRIC_AES_KEY in config.h
    Gov->>Gov: 4. Compile C++ core inside secure Gov intranet
    Note over Gov: Old biometric templates decrypted with old key,<br/>then re-encrypted with SZI production key.
```

### 2.1 Rotating the ECDSA P-256 Root Signing Key
1.  Initialize the government-owned Hardware Security Module (HSM).
2.  Generate a new Elliptic Curve keypair:
    ```bash
    openssl ecparam -name prime256v1 -genkey -noout -out szi_authority_private.pem
    openssl ec -in szi_authority_private.pem -pubout -out szi_authority_public.pem
    ```
3.  Inject the public key `szi_authority_public.pem` into the Mobile App release configurations to verify dynamic QR code signatures.

---

## 3. Database Migration & Sovereignty

### 3.1 Biometric Local Server Deployment
Biometric templates must never leave Zambian physical server space. The AI service must run on endpoints inside SZI private local server spaces:
1.  Configure target servers in SZI data center (Lusaka).
2.  Update Docker networks to redirect API requests to SZI private IP range:
    *   `ZVE_AI_GRPC_URL="192.168.10.205:50051"`
3.  Run PostgreSQL migration:
    ```bash
    pg_dump -h localhost -U zve_user zve_db > zve_genesis_backup.sql
    psql -h gov-db-server -U szi_db_user zve_prod_db < zve_genesis_backup.sql
    ```

---

## 4. Operational Sign-off Checklist

- [ ] **Check 1**: Rotate JWT secret string in `config.h`.
- [ ] **Check 2**: Run WORM log forensic chain integrity test (confirm `VERIFIED` status).
- [ ] **Check 3**: Update support email in Citizen Wallet profile to `dpo@smartzambia.gov.zm`.
- [ ] **Check 4**: Verify 24-hour Data Protection Commissioner breach warning webhook is active.
