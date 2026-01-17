# syntax=docker/dockerfile:1

# Use Node.js LTS as the base image
FROM node:20-slim AS builder

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN --mount=type=cache,target=/root/.npm npm ci --ignore-scripts --omit-dev

# Copy source code
COPY . .

# Build the package
RUN --mount=type=cache,target=/root/.npm npm run build:tsup

# Install package globally
RUN --mount=type=cache,target=/root/.npm npm link

# Minimal image for runtime
FROM node:20-slim

# Copy built package from builder stage
COPY --from=builder /usr/local/lib/node_modules/xcodebuildmcp /usr/local/lib/node_modules/xcodebuildmcp
COPY --from=builder /usr/local/bin/xcodebuildmcp /usr/local/bin/xcodebuildmcp

# Set entrypoint
ENTRYPOINT ["xcodebuildmcp"]
