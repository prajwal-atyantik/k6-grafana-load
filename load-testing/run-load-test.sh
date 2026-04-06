#!/bin/bash
# Bash script to run K6 load tests

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}K6 Load Testing Runner${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Check if K6 is installed
if ! command -v k6 &> /dev/null; then
    echo -e "${RED}K6 is not installed. Please run setup-k6-grafana.sh first.${NC}"
    exit 1
fi

# Check if Docker is running
if ! docker ps > /dev/null 2>&1; then
    echo -e "${RED}Docker is not running. Please start Docker.${NC}"
    exit 1
fi

# Menu
echo -e "${YELLOW}Select test type:${NC}"
echo "1. Quick Test (Low load - 10 users)"
echo "2. Medium Test (Medium load - 50 users)"
echo "3. Full Test (Full load - 100 users)"
echo "4. Custom Test"
echo ""

read -p "Enter your choice (1-4): " choice

case $choice in
    1)
        echo -e "${YELLOW}Running Quick Test (10 users, 5 minutes)...${NC}"
        k6 run --vus 10 --duration 5m --out influxdb=http://localhost:8086/k6 scripts/load-test.js
        ;;
    2)
        echo -e "${YELLOW}Running Medium Test (50 users, 10 minutes)...${NC}"
        k6 run --vus 50 --duration 10m --out influxdb=http://localhost:8086/k6 scripts/load-test.js
        ;;
    3)
        echo -e "${YELLOW}Running Full Test (100 users with stages)...${NC}"
        k6 run --out influxdb=http://localhost:8086/k6 scripts/load-test.js
        ;;
    4)
        read -p "Enter number of virtual users: " vus
        read -p "Enter duration (e.g., 5m, 1h): " duration
        echo -e "${YELLOW}Running Custom Test with $vus users for $duration...${NC}"
        k6 run --vus $vus --duration $duration --out influxdb=http://localhost:8086/k6 scripts/load-test.js
        ;;
    *)
        echo -e "${RED}Invalid choice.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Load test completed!${NC}"
echo -e "${GREEN}View results in Grafana: http://localhost:3000${NC}"
echo ""
