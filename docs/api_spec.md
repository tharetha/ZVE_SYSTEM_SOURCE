# API Specification: ZVE Gateway

The Zambia Verify & Enforce (ZVE) system API consists of REST endpoints exposed by the C++ Drogon core server, and internal gRPC services exposed by the Python AI server.

---

## 1. Public REST API Endpoints

### 1.1 Officer Authentication
*   **Path**: `/api/v1/auth/officer`
*   **Method**: `POST`
*   **Request Body**:
    ```json
    {
      "man_number": "MAN1001",
      "password": "password123",
      "device_uuid": "RTSA-OFFICER-BIND-UUID-92A3"
    }
    ```
*   **Response (200 OK)**:
    ```json
    {
      "status": "success",
      "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
      "officer": "MAN1001"
    }
    ```

---

### 1.2 Identity Biometric Verification
*   **Path**: `/api/v1/verify/identity`
*   **Method**: `POST`
*   **Headers**: `Authorization: Bearer <JWT_TOKEN>`
*   **Request Body**:
    ```json
    {
      "citizen_id": "112233/11/1",
      "selfie_image": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
      "nrc_photo": "data:image/jpeg;base64,/9j/4x2QSkZJRg..."
    }
    ```
*   **Response (200 OK - Approved)**:
    ```json
    {
      "status": "APPROVED",
      "confidence": 0.982,
      "liveness_passed": true,
      "liveness_score": 0.941,
      "message": "APPROVED: Identity confirmed with high confidence (98.2%)."
    }
    ```
*   **Response (200 OK - Manual Review)**:
    ```json
    {
      "status": "MANUAL_REVIEW",
      "confidence": 0.784,
      "liveness_passed": true,
      "liveness_score": 0.852,
      "message": "MANUAL_REVIEW: Medium confidence (78.4%). Pending manual dispatcher review."
    }
    ```
*   **Response (403 Forbidden - Rejected)**:
    ```json
    {
      "status": "REJECTED",
      "confidence": 0.421,
      "liveness_passed": false,
      "liveness_score": 0.312,
      "message": "REJECTED: Biometric spoof check failed. Presentation attack suspected."
    }
    ```

---

### 1.3 Traffic Citation Issuance
*   **Path**: `/api/v1/fine/issue`
*   **Method**: `POST`
*   **Headers**: `Authorization: Bearer <JWT_TOKEN>`
*   **Request Body**:
    ```json
    {
      "citizen_nrc": "112233/11/1",
      "offense_id": "TS001",
      "vehicle_plate": "ALR 2948",
      "gps_location": "Great East Road, Lusaka",
      "amount": 300.00,
      "signature": "OFFICER_SIGNATURE_SECURE_ECDSA_HASH"
    }
    ```
*   **Response (200 OK)**:
    ```json
    {
      "status": "success",
      "message": "Fine issued and synchronized."
    }
    ```

---

### 1.4 Citizen Complaint Submission
*   **Path**: `/api/v1/complaint/submit`
*   **Method**: `POST`
*   **Request Body**:
    ```json
    {
      "officer_man": "MAN1001",
      "complaint_type": "Bribery Solicitation",
      "description": "Officer requested payment to dismiss seatbelt violation.",
      "evidence_link": "evidence_audio_rec.mp3"
    }
    ```
*   **Response (200 OK)**:
    ```json
    {
      "status": "success",
      "message": "Complaint filed successfully and flagged for review.",
      "officer_suspended": true
    }
    ```

---

## 2. gRPC Protobuf API (Internal AI Service)

### Service: `AIService`
Exposes the face verification logic to the C++ core gateway.

*   **RPC Method**: `VerifyFace`
*   **Input Request**:
    ```protobuf
    message VerifyFaceRequest {
        bytes selfie_image = 1;
        bytes nrc_photo = 2;
        string citizen_id = 3;
    }
    ```
*   **Output Response**:
    ```protobuf
    message VerifyFaceResponse {
        enum Status {
            APPROVED = 0;
            MANUAL_REVIEW = 1;
            REJECTED = 2;
        }
        Status status = 1;
        float confidence = 2;
        float liveness_score = 3;
        bool liveness_passed = 4;
        string message = 5;
    }
    ```
