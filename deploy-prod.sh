#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Currency Conversion System - Production Deployment (EKS)${NC}"
echo ""

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl is not installed. Please install kubectl first.${NC}"
    exit 1
fi

# Check if cluster is reachable
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}❌ Cannot connect to Kubernetes cluster. Please check your kubeconfig.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Connected to Kubernetes cluster${NC}"
echo ""

# Deploy to Kubernetes
echo -e "${YELLOW}Deploying to EKS...${NC}"
echo ""

cd k8s-prod

echo -e "${GREEN}1️⃣  Creating namespace...${NC}"
kubectl apply -f 0-namespace.yaml
echo ""

echo -e "${GREEN}2️⃣  Creating ConfigMaps...${NC}"
kubectl apply -f 1-configmaps.yaml
echo ""

echo -e "${GREEN}3️⃣  Deploying Eureka Server...${NC}"
kubectl apply -f 2-eureka-server.yaml
echo ""

echo -e "${GREEN}4️⃣  Deploying Forex Service...${NC}"
kubectl apply -f 3-forex-service.yaml
echo ""

echo -e "${GREEN}5️⃣  Deploying Currency Conversion Service...${NC}"
kubectl apply -f 4-currency-conversion-service.yaml
echo ""

echo -e "${GREEN}6️⃣  Deploying API Gateway...${NC}"
kubectl apply -f 5-api-gateway.yaml
echo ""

cd ..

echo -e "${GREEN}✅ All manifests applied!${NC}"
echo ""

# Wait for pods to be ready
echo -e "${YELLOW}Waiting for pods to be ready...${NC}"
echo ""

# Monitor pod status
kubectl get pods -n currency-conversion -w &
POD_WATCH_PID=$!

# Give it some time to start
sleep 20

# Kill the watch process
kill $POD_WATCH_PID 2>/dev/null

echo ""
echo -e "${GREEN}✅ Deployment completed!${NC}"
echo ""
echo -e "${YELLOW}To check the Load Balancer URL:${NC}"
echo "kubectl get svc api-gateway -n currency-conversion"
echo ""
