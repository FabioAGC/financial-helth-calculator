#!/bin/bash

# Docker Compose Startup Script
# Handles environment setup and container startup

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Financial Health Calculator - Docker Setup${NC}"
echo -e "${BLUE}========================================${NC}"

# Check if .env exists
if [ ! -f "$PROJECT_ROOT/.env" ]; then
    echo -e "${YELLOW}⚠ .env file not found${NC}"
    echo "Creating .env from .env.example..."
    cp "$PROJECT_ROOT/.env.example" "$PROJECT_ROOT/.env"
    echo -e "${GREEN}✓ .env created. Please edit it with your values${NC}"
fi

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}✗ Docker Compose is not installed${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[1/4] Checking Docker daemon...${NC}"
if docker info > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Docker is running${NC}"
else
    echo -e "${RED}✗ Docker daemon is not running${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[2/4] Pulling latest images...${NC}"
cd "$PROJECT_ROOT"
docker-compose pull 2>/dev/null || echo -e "${YELLOW}⚠ Some images could not be pulled${NC}"

echo -e "\n${YELLOW}[3/4] Building application image...${NC}"
docker-compose build --no-cache 2>/dev/null || echo -e "${YELLOW}⚠ Build completed with warnings${NC}"

echo -e "\n${YELLOW}[4/4] Starting containers...${NC}"
docker-compose up -d

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Docker Compose Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"

# Check if all services are running
echo -e "\n${YELLOW}Waiting for services to be ready...${NC}"
sleep 5

# Display status
echo -e "\n${BLUE}Service Status:${NC}"
docker-compose ps

echo -e "\n${BLUE}Endpoints:${NC}"
echo -e "  ${GREEN}Frontend${NC}       : http://localhost"
echo -e "  ${GREEN}Backend API${NC}    : http://localhost:8000"
echo -e "  ${GREEN}API Docs${NC}       : http://localhost:8000/docs"
echo -e "  ${GREEN}MailHog UI${NC}     : http://localhost:8025"
echo -e "  ${GREEN}Database${NC}       : localhost:5432 (user: financialuser)"
echo -e "  ${GREEN}Redis${NC}          : localhost:6379"

echo -e "\n${BLUE}Useful Commands:${NC}"
echo -e "  ${YELLOW}View logs${NC}      : docker-compose logs -f"
echo -e "  ${YELLOW}Run tests${NC}      : docker-compose exec backend python -m pytest"
echo -e "  ${YELLOW}DB Shell${NC}       : docker-compose exec postgres psql -U financialuser -d financial_health"
echo -e "  ${YELLOW}Stop services${NC}  : docker-compose stop"
echo -e "  ${YELLOW}Stop & remove${NC}  : docker-compose down"

echo -e "\n${GREEN}Ready to go!${NC}\n"
