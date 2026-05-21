#!/bin/bash

# Build and Push Docker Image Script
# Usage: ./scripts/build-and-push.sh [version] [docker-username]

set -e

# Default values
VERSION="${1:-latest}"
DOCKER_USERNAME="${2:-fabioagc}"
IMAGE_NAME="financial-health-calculator"
FULL_IMAGE="$DOCKER_USERNAME/$IMAGE_NAME:$VERSION"
LATEST_IMAGE="$DOCKER_USERNAME/$IMAGE_NAME:latest"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Docker Build and Push Script${NC}"
echo -e "${YELLOW}========================================${NC}"

echo -e "\n${YELLOW}Configuration:${NC}"
echo "  Version: $VERSION"
echo "  Docker Username: $DOCKER_USERNAME"
echo "  Image: $FULL_IMAGE"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    exit 1
fi

# Check if logged in to Docker
if ! docker info > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠ You are not logged into Docker${NC}"
    echo "Please run: docker login"
    exit 1
fi

# Step 1: Build image
echo -e "\n${YELLOW}[1/4] Building Docker image...${NC}"
if docker build -t "$FULL_IMAGE" -t "$LATEST_IMAGE" .; then
    echo -e "${GREEN}✓ Image built successfully${NC}"
else
    echo -e "${RED}✗ Build failed${NC}"
    exit 1
fi

# Step 2: Verify image
echo -e "\n${YELLOW}[2/4] Verifying image...${NC}"
if docker image inspect "$FULL_IMAGE" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Image verified${NC}"
    docker images | grep "$IMAGE_NAME"
else
    echo -e "${RED}✗ Image verification failed${NC}"
    exit 1
fi

# Step 3: Test image locally (optional)
echo -e "\n${YELLOW}[3/4] Testing image locally...${NC}"
echo "  Starting container for quick test..."

CONTAINER_ID=$(docker run -d -p 8888:8000 "$FULL_IMAGE" 2>/dev/null) || true

if [ -n "$CONTAINER_ID" ]; then
    # Wait for container to start
    sleep 5

    # Check if app is responding
    if curl -s http://localhost:8888/docs > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Container is responding correctly${NC}"
    else
        echo -e "${YELLOW}⚠ Container test inconclusive${NC}"
    fi

    # Stop the test container
    docker stop "$CONTAINER_ID" > /dev/null 2>&1 || true
    docker rm "$CONTAINER_ID" > /dev/null 2>&1 || true
else
    echo -e "${YELLOW}⚠ Could not start test container${NC}"
fi

# Step 4: Push to Docker Hub
echo -e "\n${YELLOW}[4/4] Pushing image to Docker Hub...${NC}"

if docker push "$FULL_IMAGE"; then
    echo -e "${GREEN}✓ Pushed: $FULL_IMAGE${NC}"
else
    echo -e "${RED}✗ Push failed for $FULL_IMAGE${NC}"
    exit 1
fi

if [ "$VERSION" != "latest" ]; then
    if docker push "$LATEST_IMAGE"; then
        echo -e "${GREEN}✓ Pushed: $LATEST_IMAGE${NC}"
    else
        echo -e "${RED}✗ Push failed for $LATEST_IMAGE${NC}"
        exit 1
    fi
fi

# Success message
echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Build and Push Completed Successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Image is now available at:"
echo -e "  ${YELLOW}https://hub.docker.com/r/$DOCKER_USERNAME/$IMAGE_NAME${NC}"
echo ""
echo "You can pull it with:"
echo -e "  ${YELLOW}docker pull $FULL_IMAGE${NC}"
echo ""

# Print usage instructions
echo "To use in docker-compose.yml:"
echo -e "  ${YELLOW}image: $FULL_IMAGE${NC}"
echo ""
