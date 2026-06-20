FROM ubuntu:22.04

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install Drogon, PQXX, and Protobuf dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    uuid-dev \
    zlib1g-dev \
    openssl \
    libssl-dev \
    libjsoncpp-dev \
    libpq-dev \
    libpqxx-dev \
    protobuf-compiler \
    libprotobuf-dev \
    grpc-cli \
    libgrpc++-dev \
    protobuf-compiler-grpc \
    && rm -rf /var/lib/apt/lists/*

# Clone and build Drogon
RUN git clone https://github.com/drogonframework/drogon && \
    cd drogon && \
    git submodule update --init && \
    mkdir build && cd build && \
    cmake .. && make -j$(nproc) && make install && \
    cd ../.. && rm -rf drogon

WORKDIR /app
COPY . .

# Build ZVE Core
RUN mkdir build && cd build && \
    cmake .. && make -j$(nproc)

EXPOSE 8080

CMD ["./build/zve_backend"]
