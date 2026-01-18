#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Currency Conversion System - Kubernetes Deployment${NC}"
echo ""

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl is not installed. Please install kubectl first.${NC}"
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}❌ Kubernetes cluster is not running. Please start a cluster first.${NC}"
    echo "Use: minikube start or enable Kubernetes in Docker Desktop"
    exit 1
fi

echo -e "${GREEN}✅ Kubernetes cluster is running${NC}"
echo ""

# Get cluster info
CLUSTER_INFO=$(kubectl cluster-info)
echo -e "${YELLOW}Cluster Info:${NC}"
echo "$CLUSTER_INFO"
echo ""

# Deploy to Kubernetes
echo -e "${YELLOW}Deploying to Kubernetes...${NC}"
echo ""

cd k8s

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
echo -e "${YELLOW}Pod Status:${NC}"
kubectl get pods -n currency-conversion -w &
POD_WATCH_PID=$!

# Give it some time to start
sleep 15

# Kill the watch process
kill $POD_WATCH_PID 2>/dev/null

echo ""
echo -e "${GREEN}✅ Deployment completed!${NC}"
echo ""

# Display service information
echo -e "${YELLOW}Service Access Information:${NC}"
echo ""

# Check if using minikube
if command -v minikube &> /dev/null; then
    MINIKUBE_IP=$(minikube ip)
    echo -e "${GREEN}Minikube IP: $MINIKUBE_IP${NC}"
    echo ""
    echo "Services are accessible at:"
    echo "  • Eureka Dashboard: http://$MINIKUBE_IP:30761"
    echo "  • API Gateway: http://$MINIKUBE_IP:30765"
    echo "  • Forex Service: http://$MINIKUBE_IP:30000"
    echo "  • Currency Conversion: http://$MINIKUBE_IP:30100"
else
    echo -e "${GREEN}Using Docker Desktop or other Kubernetes distribution${NC}"
    echo ""
    echo "Services are accessible at:"
    echo "  • Eureka Dashboard: http://localhost:30761"
    echo "  • API Gateway: http://localhost:30765"
    echo "  • Forex Service: http://localhost:30000"
    echo "  • Currency Conversion: http://localhost:30100"
fi

echo ""
echo -e "${YELLOW}Quick Test Commands:${NC}"
echo ""
echo "# Set your cluster IP"
if command -v minikube &> /dev/null; then
    echo "CLUSTER_IP=\$(minikube ip)"
else
    echo "CLUSTER_IP=localhost"
fi
echo ""
echo "# Test Forex endpoint"
echo "curl http://\$CLUSTER_IP:30765/api/forex/exchange-rate/from/USD/to/INR"
echo ""
echo "# Test Conversion endpoint"
echo "curl http://\$CLUSTER_IP:30765/api/convert/convert/from/USD/to/INR/amount/100"
echo ""
echo "# View Eureka Dashboard"
echo "Open browser: http://\$CLUSTER_IP:30761"
echo ""

# Show deployment status
echo -e "${YELLOW}Deployment Status:${NC}"
kubectl get deployments -n currency-conversion
echo ""

echo -e "${YELLOW}Pod Status:${NC}"
kubectl get pods -n currency-conversion
echo ""

echo -e "${YELLOW}Service Status:${NC}"
kubectl get svc -n currency-conversion
echo ""

echo -e "${GREEN}✅ Kubernetes deployment ready!${NC}"
echo ""
echo -e "${YELLOW}Useful commands:${NC}"
echo "  • View pod logs: kubectl logs -f deployment/<name> -n currency-conversion"
echo "  • Describe pod: kubectl describe pod <pod-name> -n currency-conversion"
echo "  • Port forward: kubectl port-forward svc/<name> 8765:8765 -n currency-conversion"
echo "  • Scale deployment: kubectl scale deployment <name> --replicas=3 -n currency-conversion"
echo "  • Delete all: kubectl delete namespace currency-conversion"
echo ""
