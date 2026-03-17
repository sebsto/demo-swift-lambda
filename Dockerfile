# ================================
# Build stage
# ================================
FROM swift:6.2-amazonlinux2 AS build

WORKDIR /build

# Copy manifest first for dependency caching
COPY Package.swift .
RUN swift package resolve

# Copy sources and build
COPY Sources/ Sources/
RUN swift build -c release --static-swift-stdlib

# ================================
# Runtime stage
# ================================
FROM amazonlinux:2023

# COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:1.0.0-rc1 /lambda-adapter /opt/extensions/lambda-adapter

WORKDIR /app

COPY --from=build /build/.build/release/RomanAPI .

EXPOSE 8080

ENTRYPOINT ["./RomanAPI"]
