FROM python:3.10-slim

WORKDIR /app

# Install system dependencies required for OpenCV and dlib
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    libgl1-mesa-glx \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Generate gRPC stubs if necessary
RUN python -m grpc_tools.protoc -I../backend_cpp/src/grpc --python_out=./proto --grpc_python_out=./proto ../backend_cpp/src/grpc/ai_service.proto || true

EXPOSE 50051 8000

CMD ["python", "main.py"]
