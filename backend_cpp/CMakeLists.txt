cmake_minimum_required(VERSION 3.15)
project(zve_backend CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find dependencies
find_package(Drogon REQUIRED)
find_package(OpenSSL REQUIRED)
find_package(gRPC REQUIRED)
find_package(Protobuf REQUIRED)
find_package(PostgreSQL REQUIRED) # libpqxx typically links against libpq

# Protobuf/gRPC generation helper
set(PROTO_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/src/grpc")
set(PROTO_FILE "${PROTO_SRC_DIR}/ai_service.proto")

# Output files from protoc
set(PROTO_GEN_SRC "${CMAKE_CURRENT_BINARY_DIR}/ai_service.pb.cc")
set(PROTO_GEN_HDR "${CMAKE_CURRENT_BINARY_DIR}/ai_service.pb.h")
set(GRPC_GEN_SRC "${CMAKE_CURRENT_BINARY_DIR}/ai_service.grpc.pb.cc")
set(GRPC_GEN_HDR "${CMAKE_CURRENT_BINARY_DIR}/ai_service.grpc.pb.h")

add_custom_command(
    OUTPUT "${PROTO_GEN_SRC}" "${PROTO_GEN_HDR}" "${GRPC_GEN_SRC}" "${GRPC_GEN_HDR}"
    COMMAND protobuf::protoc
    ARGS --cpp_out "${CMAKE_CURRENT_BINARY_DIR}"
         --grpc_out "${CMAKE_CURRENT_BINARY_DIR}"
         --plugin=protoc-gen-grpc=$<TARGET_FILE:gRPC::grpc_cpp_plugin>
         -I "${PROTO_SRC_DIR}"
         "${PROTO_FILE}"
    DEPENDS "${PROTO_FILE}"
    COMMENT "Generating gRPC/Protobuf C++ files from ${PROTO_FILE}"
)

# Source files
set(SOURCES
    src/main.cpp
    src/server/http_server.cpp
    src/server/routes.cpp
    src/server/admin_routes.cpp
    src/security/crypto_engine.cpp
    src/security/auth_middleware.cpp
    src/database/db_connector.cpp
    src/database/audit_log.cpp
    src/database/fine_manager.cpp
    src/grpc/ai_client.cpp
    ${PROTO_GEN_SRC}
    ${GRPC_GEN_SRC}
)

include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${CMAKE_CURRENT_BINARY_DIR}
)

add_executable(zve_backend ${SOURCES})

target_link_libraries(zve_backend
    PRIVATE
    Drogon::Drogon
    OpenSSL::SSL
    OpenSSL::Crypto
    gRPC::grpc++
    protobuf::libprotobuf
    pqxx
    pq
)
