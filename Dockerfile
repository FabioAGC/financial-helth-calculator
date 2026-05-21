# Build stage for frontend
FROM node:20-alpine AS frontend-builder

WORKDIR /app/client

COPY client/package*.json ./
RUN npm ci

COPY client/ ./
RUN npm run build

# Main application stage
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    build-essential \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js for potential runtime needs
RUN apt-get update && apt-get install -y nodejs npm && rm -rf /var/lib/apt/lists/*

# Copy backend dependencies
COPY server/requirements.txt ./server/
RUN pip install --no-cache-dir -r server/requirements.txt

# Add pytest for testing
RUN pip install --no-cache-dir pytest pytest-asyncio pytest-cov

# Copy application files
COPY server/ ./server/
COPY client/ ./client/
COPY --from=frontend-builder /app/client/dist ./client/dist

# Create necessary directories
RUN mkdir -p /app/reports /app/artifacts

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/app

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/docs || exit 1

# Expose ports
EXPOSE 8000

# Default command
CMD ["uvicorn", "server.main:app", "--host", "0.0.0.0", "--port", "8000"]
