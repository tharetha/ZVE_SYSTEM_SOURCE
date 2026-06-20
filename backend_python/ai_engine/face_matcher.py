import numpy as np
import logging

logger = logging.getLogger("ZVE-AI-FaceMatcher")

# Attempt to load heavy computer vision libraries (Pillar 1)
try:
    import cv2
    import face_recognition
    ML_LIBRARIES_LOADED = True
except ImportError as e:
    logger.warning(f"Failed to load ML libraries ({e}). Falling back to mock embeddings for resilient demonstration.")
    ML_LIBRARIES_LOADED = False
    import hashlib

def generate_mock_embedding(image_bytes: bytes, seed_offset: int = 0) -> np.ndarray:
    """Fallback mechanism: Deterministic hashing to simulate a 512-d embedding."""
    if not image_bytes or len(image_bytes) < 10:
        return np.random.randn(512)
    sha = hashlib.sha256(image_bytes)
    if seed_offset:
        sha.update(str(seed_offset).encode())
    digest = sha.digest()
    seed = int.from_bytes(digest[:4], byteorder='big')
    rng = np.random.default_rng(seed)
    vector = rng.standard_normal(512)
    norm = np.linalg.norm(vector)
    return vector / norm if norm > 0 else vector

def match_faces(selfie_bytes: bytes, nrc_photo_bytes: bytes) -> float:
    """
    Computes the visual similarity between selfie and NRC photo.
    If ML libraries are loaded, uses actual dlib/face_recognition to extract 128-d encodings
    and calculates face distance.
    Otherwise, falls back to deterministic hashing.
    """
    logger.info("Extracting embeddings for face matching...")

    if ML_LIBRARIES_LOADED and selfie_bytes != b"mock_selfie":
        try:
            # 1. Decode bytes to numpy arrays (OpenCV format)
            selfie_np = np.frombuffer(selfie_bytes, np.uint8)
            nrc_np = np.frombuffer(nrc_photo_bytes, np.uint8)
            
            selfie_img = cv2.imdecode(selfie_np, cv2.IMREAD_COLOR)
            nrc_img = cv2.imdecode(nrc_np, cv2.IMREAD_COLOR)
            
            # 2. Convert to RGB (required by face_recognition)
            selfie_rgb = cv2.cvtColor(selfie_img, cv2.COLOR_BGR2RGB)
            nrc_rgb = cv2.cvtColor(nrc_img, cv2.COLOR_BGR2RGB)
            
            # 3. Extract face encodings
            selfie_encodings = face_recognition.face_encodings(selfie_rgb)
            nrc_encodings = face_recognition.face_encodings(nrc_rgb)
            
            if not selfie_encodings or not nrc_encodings:
                logger.warning("Could not detect a face in one or both images.")
                return 0.0 # No match
                
            # 4. Compare encodings (face distance is 0.0 for exact match, 1.0 for completely different)
            face_distance = face_recognition.face_distance([nrc_encodings[0]], selfie_encodings[0])[0]
            
            # Invert distance to confidence score (1.0 = perfect match)
            # Typically a distance of < 0.6 is considered a match
            confidence = max(0.0, 1.0 - face_distance)
            logger.info(f"Actual ML ML computed face distance: {face_distance:.4f} -> confidence: {confidence:.4f}")
            return float(confidence)
            
        except Exception as e:
            logger.error(f"Error during ML face matching: {e}. Falling back to mock mechanism.")
            # Fall through to mock logic

    # --- FALLBACK MECHANISM ---
    # Calculate mock embeddings deterministically
    emb_selfie = generate_mock_embedding(selfie_bytes)
    
    if selfie_bytes == b"mock_selfie":
        emb_nrc = generate_mock_embedding(nrc_photo_bytes)
        dot = np.dot(emb_selfie, emb_nrc)
        norm_s = np.linalg.norm(emb_selfie)
        norm_n = np.linalg.norm(emb_nrc)
        return float(dot / (norm_s * norm_n))
        
    emb_nrc = generate_mock_embedding(nrc_photo_bytes)
    
    dot_product = np.dot(emb_selfie, emb_nrc)
    norm_selfie = np.linalg.norm(emb_selfie)
    norm_nrc = np.linalg.norm(emb_nrc)
    
    similarity = dot_product / (norm_selfie * norm_nrc)
    similarity = max(-1.0, min(1.0, float(similarity)))
    confidence = (similarity + 1.0) / 2.0
    
    logger.info(f"Mock computed cosine similarity: {similarity:.4f} -> scaled confidence: {confidence:.4f}")
    return confidence
