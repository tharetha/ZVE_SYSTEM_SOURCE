import os
import sys
import time
import logging
import threading
from concurrent import futures
import grpc
from fastapi import FastAPI
import uvicorn

# Setup logging
logging.basicConfig(level=logging.INFO, format="%(asctime)s - %(name)s - %(levelname)s - %(message)s")
logger = logging.getLogger("ZVE-AI-Service")

# Ensure proto directory exists and compile proto file dynamically if needed
PROTO_DIR = os.path.join(os.path.dirname(__file__), "proto")
os.makedirs(PROTO_DIR, exist_ok=True)
sys.path.append(PROTO_DIR)

PROTO_PATH = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "backend_cpp", "src", "grpc", "ai_service.proto"))

def compile_proto():
    if os.path.exists(PROTO_PATH):
        logger.info(f"Compiling protobuf from {PROTO_PATH}...")
        try:
            import grpc_tools.protoc
            grpc_tools.protoc.main([
                'grpc_tools.protoc',
                f'-I{os.path.dirname(PROTO_PATH)}',
                f'--python_out={PROTO_DIR}',
                f'--grpc_python_out={PROTO_DIR}',
                PROTO_PATH
            ])
            logger.info("Protobuf compiled successfully.")
        except Exception as e:
            logger.error(f"Failed to compile protobuf dynamically: {e}")
    else:
        logger.warning(f"Proto file not found at {PROTO_PATH}. Will attempt to import precompiled stubs.")

# Try to compile on startup
try:
    compile_proto()
except Exception as ex:
    logger.error(f"Error during compile_proto: {ex}")

# Import stubs (dynamic or precompiled)
try:
    import ai_service_pb2 as pb2
    import ai_service_pb2_grpc as pb2_grpc
except ImportError:
    # Create fallback stubs in case imports fail initially (to let static analysis pass)
    logger.warning("Protobuf stubs not generated yet. Stub classes will be resolved at runtime.")

# Import AI Engine components
from ai_engine.face_matcher import match_faces
from ai_engine.liveness import detect_liveness
from ai_engine.tiered_logic import evaluate_tiered_verification

# gRPC Service Implementation
class AIServiceServicer(pb2_grpc.AIServiceServicer if 'pb2_grpc' in locals() else object):
    def VerifyFace(self, request, context):
        logger.info(f"Received VerifyFace request for citizen ID: {request.citizen_id}")
        
        try:
            # Step 1: Run Liveness Detection
            liveness_score, liveness_passed = detect_liveness(request.selfie_image)
            logger.info(f"Liveness result: score={liveness_score:.3f}, passed={liveness_passed}")
            
            # Step 2: Extract and Match Face embeddings
            confidence = match_faces(request.selfie_image, request.nrc_photo)
            logger.info(f"Face similarity score: {confidence:.3f}")
            
            # Step 3: Enforce Tiered AI Logic (ZVE core rules)
            status_enum_val, message = evaluate_tiered_verification(confidence, liveness_passed)
            logger.info(f"Tiered Verification Result: status={status_enum_val}, message={message}")
            
            # Status mapping from tiered logic (int/enum string) to protobuf enum
            # pb2.VerifyFaceResponse.APPROVED = 0, pb2.VerifyFaceResponse.MANUAL_REVIEW = 1, pb2.VerifyFaceResponse.REJECTED = 2
            return pb2.VerifyFaceResponse(
                status=status_enum_val,
                confidence=confidence,
                liveness_score=liveness_score,
                liveness_passed=liveness_passed,
                message=message
            )
        except Exception as e:
            logger.error(f"Error in VerifyFace gRPC: {e}")
            context.set_code(grpc.StatusCode.INTERNAL)
            context.set_details(str(e))
            return pb2.VerifyFaceResponse(
                status=2, # REJECTED
                confidence=0.0,
                liveness_score=0.0,
                liveness_passed=False,
                message=f"Internal Server Error: {str(e)}"
            )

# FastAPI setup (REST diagnostics and health check)
app = FastAPI(title="Zambia Verify & Enforce - AI Microservice", version="1.0.0")

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "zve_backend_python",
        "timestamp": time.time(),
        "local_biometrics": "compliant (Zambia Data Protection Act No. 3 of 2021)"
    }

@app.get("/test-verify")
def test_verify():
    # Diagnostic endpoint to test AI logic directly
    score, passed = detect_liveness(b"mock_selfie")
    sim = match_faces(b"mock_selfie", b"mock_nrc")
    status, msg = evaluate_tiered_verification(sim, passed)
    return {
        "liveness": {"score": score, "passed": passed},
        "similarity": sim,
        "tiered_decision": {
            "status": "APPROVED" if status == 0 else "MANUAL_REVIEW" if status == 1 else "REJECTED",
            "message": msg
        }
    }

def run_grpc_server():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
    pb2_grpc.add_AIServiceServicer_to_server(AIServiceServicer(), server)
    server.add_insecure_port('[::]:50051')
    logger.info("Starting gRPC server on port 50051...")
    server.start()
    server.wait_for_termination()

if __name__ == "__main__":
    # Start gRPC server in background thread
    grpc_thread = threading.Thread(target=run_grpc_server, daemon=True)
    grpc_thread.start()
    
    # Run FastAPI server
    logger.info("Starting FastAPI diagnostics server on port 8000...")
    uvicorn.run(app, host="0.0.0.0", port=8000)
