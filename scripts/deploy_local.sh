#!/usr/bin/env bash
# ==============================================================================
# ZAMBIA VERIFY & ENFORCE (ZVE) SYSTEM - LOCAL DEPLOYMENT ORCHESTRATION
# ==============================================================================
set -e

echo "======================================================================="
echo "Initializing Zambia Verify & Enforce (ZVE) Local Deployment Stack..."
echo "======================================================================="

# Step 1: Create Directories
echo "Step 1: Establishing directories..."
mkdir -p ../backend_cpp/build
mkdir -p ../backend_python/proto

# Step 2: Compile Protobuf Definitions for Python & C++
echo "Step 2: Compiling protobuf schemas..."
if command -v protoc >/dev/null 2>&1; then
    # Generate C++ Stubs
    protoc -I=../backend_cpp/src/grpc \
           --cpp_out=../backend_cpp/src/grpc \
           --grpc_out=../backend_cpp/src/grpc \
           --plugin=protoc-gen-grpc=$(which grpc_cpp_plugin) \
           ../backend_cpp/src/grpc/ai_service.proto
    echo "C++ Protobuf generated."
else
    echo "protoc not found. C++ core will generate stubs via CMake during build."
fi

# Step 3: Spin up Docker PostgreSQL & Redis containers if Docker is available
echo "Step 3: Launching core database containers..."
if command -v docker-compose >/dev/null 2>&1; then
    docker-compose up -d postgres redis
    echo "PostgreSQL & Redis database containers online."
else
    echo "docker-compose not found. Core will run in Resilient In-Memory Fallback mode."
fi

# Step 4: Python AI Service Setup
echo "Step 4: Setting up Python AI microservice environment..."
if command -v python3 >/dev/null 2>&1; then
    cd ../backend_python
    if [ ! -d "venv" ]; then
        python3 -m venv venv
    fi
    source venv/bin/activate || . venv/Scripts/activate || true
    pip install -r requirements.txt
    echo "Python virtual environment configured and dependencies installed."
    cd ../scripts
else
    echo "Python 3 not found. Please install Python to run the AI microservice."
fi

# Step 5: Web Dashboard Setup
echo "Step 5: Setting up React Super Dashboard..."
if command -v npm >/dev/null 2>&1; then
    cd ../web_dashboard
    npm install
    echo "React dependencies configured."
    cd ../scripts
else
    echo "Node.js/npm not found. Please install Node to run the Web Dashboard."
fi

echo "======================================================================="
echo "ZVE System Mock Orchestration Complete!"
echo "To boot the modules:"
echo "  - C++ Core:      cd backend_cpp/build && cmake .. && make && ./zve_backend"
echo "  - AI Service:    cd backend_python && source venv/bin/activate && python main.py"
echo "  - Dashboard:     cd web_dashboard && npm run dev"
echo "  - Mobile Apps:   cd mobile_app && flutter run"
echo "======================================================================="
