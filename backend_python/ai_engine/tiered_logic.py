import logging

logger = logging.getLogger("ZVE-AI-TieredLogic")

# Status Enum values matching Protobuf VerifyFaceResponse.Status:
# APPROVED = 0
# MANUAL_REVIEW = 1
# REJECTED = 2

def evaluate_tiered_verification(confidence_score: float, liveness_passed: bool) -> tuple[int, str]:
    """
    Applies the three-tiered verification logic mandated by the ZVE System rules:
    - Tier 1: Confidence >= 0.95 & Liveness passed -> APPROVED (0)
    - Tier 2: 0.60 <= Confidence < 0.95 & Liveness passed -> MANUAL_REVIEW (1)
    - Tier 3: Confidence < 0.60 OR Liveness failed -> REJECTED (2)
    """
    if not liveness_passed:
        logger.warning("Biometric verification rejected: Liveness test failed (potential presentation attack).")
        return 2, "REJECTED: Biometric spoof check failed. Presentation attack suspected."

    if confidence_score >= 0.95:
        logger.info(f"Verification APPROVED automatically (confidence: {confidence_score:.3f})")
        return 0, f"APPROVED: Identity confirmed with high confidence ({confidence_score * 100:.1f}%)."
    
    elif confidence_score >= 0.60:
        logger.info(f"Verification flagged for MANUAL_REVIEW (confidence: {confidence_score:.3f})")
        return 1, f"MANUAL_REVIEW: Medium confidence ({confidence_score * 100:.1f}%). Pending manual dispatch approval."
    
    else:
        logger.warning(f"Verification REJECTED (confidence: {confidence_score:.3f})")
        return 2, f"REJECTED: Facial matching score too low ({confidence_score * 100:.1f}%). Secondary authentication required."
 Skinner: Online deep dive (warrants).
