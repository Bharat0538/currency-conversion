# Kubernetes Setup for Currency Conversion System

This guide explains how to run the Currency Conversion System on a local Kubernetes cluster using Minikube or Docker Desktop.

## 📋 Prerequisites

### 1. Install Kubernetes Tools

**macOS:**
```bash
# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Option 1: Using Minikube (Recommended)
brew install minikube

# Option 2: Using Docker Desktop (Easier setup)
brew install --cask docker
# Then enable Kubernetes in Docker Desktop preferences

# Install kubectl
brew install kubectl

# Verify installation
kubectl version --client
minikube version  # if using Minikube
```

**Linux:**
```bash
# Install Minikube
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

### 2. Start Kubernetes Cluster

**Using Minikube:**
```bash
# Start Minikube cluster
minikube start --cpus=4 --memory=4096 --driver=docker

# Verify cluster is running
kubectl cluster-info

# Enable metrics-server (optional, for monitoring)
minikube addons enable metrics-server
```

**Using Docker Desktop:**
```bash
# Enable Kubernetes:
# 1. Open Docker Desktop
# 2. Go to Preferences → Kubernetes
# 3. Check "Enable Kubernetes"
# 4. Wait for Kubernetes to start

# Verify cluster is running
kubectl cluster-info
```

## 🐳 Step 1: Build Docker Images

The Kubernetes manifests use local Docker images. Build them before deploying:

```bash
cd /Users/bharatahirwar/Projects/currency-conversion

# Build Eureka Server image
cd eureka-server
mvn clean package -DskipTests
docker build -t currency-conversion-eureka-server:1.0 .
cd ..

# Build Forex Service image
cd forex-service
mvn clean package -DskipTests
docker build -t currency-conversion-forex-service:1.0 .
cd ..

# Build Currency Conversion Service image
cd currency-conversion-service
mvn clean package -DskipTests
docker build -t currency-conversion-currency-conversion-service:1.0 .
cd ..

# Build API Gateway image
cd api-gateway
mvn clean package -DskipTests
docker build -t currency-conversion-api-gateway:1.0 .
cd ..
```

**Or use the automated script:**
```bash
chmod +x build-and-run.sh
./build-and-run.sh  # This will build all Docker images
```

## ✅ Step 2: Deploy to Kubernetes

### Option 1: Deploy All Services at Once

```bash
# Navigate to k8s directory
cd k8s

# Apply all manifests in order
kubectl apply -f 0-namespace.yaml
kubectl apply -f 1-configmaps.yaml
kubectl apply -f 2-eureka-server.yaml
kubectl apply -f 3-forex-service.yaml
kubectl apply -f 4-currency-conversion-service.yaml
kubectl apply -f 5-api-gateway.yaml

# Or apply all at once
kubectl apply -f .
```

### Option 2: Use the Deploy Script

```bash
chmod +x k8s-deploy.sh
./k8s-deploy.sh
```

## 🔍 Verify Deployment

### Check Namespace
```bash
kubectl get namespace
# Output should include: currency-conversion
```

### Check Pods
```bash
# Watch pods startup
kubectl get pods -n currency-conversion -w

# Expected output:
# NAME                                          READY   STATUS    RESTARTS   AGE
# eureka-server-5f7d8c4d9-abc12                 1/1     Running   0          2m
# forex-service-7f4e9d5c2-def45                 1/1     Running   0          1m
# currency-conversion-service-4c2b9e1f-ghi78   1/1     Running   0          1m
# api-gateway-9d3e8c7b-jkl01                    1/1     Running   0          1m
```

### Check Services
```bash
kubectl get svc -n currency-conversion

# Expected output:
# NAME                            TYPE       CLUSTER-IP    EXTERNAL-IP   PORT(S)
# eureka-server                   NodePort   10.96.0.1     <none>        8761:30761/TCP
# forex-service                   ClusterIP  10.96.0.2     <none>        8000/TCP
# forex-service-np                NodePort   10.96.0.3     <none>        8000:30000/TCP
# currency-conversion-service     ClusterIP  10.96.0.4     <none>        8100/TCP
# currency-conversion-service-np  NodePort   10.96.0.5     <none>        8100:30100/TCP
# api-gateway                     NodePort   10.96.0.6     <none>        8765:30765/TCP
```

### Check Deployments
```bash
kubectl get deployments -n currency-conversion

# Expected output:
# NAME                          READY   UP-TO-DATE   AVAILABLE   AGE
# eureka-server                 1/1     1            1           2m
# forex-service                 1/1     1            1           1m
# currency-conversion-service   1/1     1            1           1m
# api-gateway                   1/1     1            1           1m
```

### View Logs
```bash
# View Eureka Server logs
kubectl logs -f deployment/eureka-server -n currency-conversion

# View Forex Service logs
kubectl logs -f deployment/forex-service -n currency-conversion

# View Currency Conversion Service logs
kubectl logs -f deployment/currency-conversion-service -n currency-conversion

# View API Gateway logs
kubectl logs -f deployment/api-gateway -n currency-conversion
```

## 🌐 Access Services

### Using Minikube

**Get Minikube IP:**
```bash
minikube ip
# Example output: 192.168.49.2
```

### Access NodePort Services

**Eureka Dashboard:**
```bash
# Using Minikube
minikube service eureka-server -n currency-conversion

# Or manually
# Minikube IP: $(minikube ip)
# URL: http://$(minikube ip):30761
```

**API Gateway:**
```bash
# Test via curl (replace with your minikube ip)
MINIKUBE_IP=$(minikube ip)

# Get exchange rate
curl http://$MINIKUBE_IP:30765/api/forex/exchange-rate/from/USD/to/INR

# Convert currency
curl http://$MINIKUBE_IP:30765/api/convert/convert/from/USD/to/INR/amount/100
```

**Direct Service Access:**
```bash
MINIKUBE_IP=$(minikube ip)

# Forex Service (NodePort)
curl http://$MINIKUBE_IP:30000/exchange-rate/from/USD/to/INR

# Currency Conversion Service (NodePort)
curl http://$MINIKUBE_IP:30100/convert/from/USD/to/INR/amount/100
```

### Using Docker Desktop

Services are accessible at `localhost`:

```bash
# Eureka Dashboard
http://localhost:30761

# API Gateway
curl http://localhost:30765/api/forex/exchange-rate/from/USD/to/INR

# Forex Service (direct)
curl http://localhost:30000/exchange-rate/from/USD/to/INR

# Currency Conversion Service (direct)
curl http://localhost:30100/convert/from/USD/to/INR/amount/100
```

## 🔄 Port Mapping

| Service | Container Port | NodePort | Access |
|---------|----------------|----------|--------|
| Eureka Server | 8761 | 30761 | http://localhost:30761 |
| Forex Service | 8000 | 30000 | http://localhost:30000 |
| Currency Conversion | 8100 | 30100 | http://localhost:30100 |
| API Gateway | 8765 | 30765 | http://localhost:30765 |

## 📊 Monitoring & Debugging

### Watch Real-time Pod Status
```bash
kubectl get pods -n currency-conversion -w
```

### Describe Pod (for troubleshooting)
```bash
kubectl describe pod <pod-name> -n currency-conversion
# Example:
kubectl describe pod eureka-server-5f7d8c4d9-abc12 -n currency-conversion
```

### Execute Commands in Pod
```bash
kubectl exec -it <pod-name> -n currency-conversion -- /bin/sh
# Example:
kubectl exec -it eureka-server-5f7d8c4d9-abc12 -n currency-conversion -- /bin/sh
```

### Get Pod Logs with Timestamps
```bash
kubectl logs --timestamps=true <pod-name> -n currency-conversion
```

### Get Last N Lines of Logs
```bash
kubectl logs --tail=100 <pod-name> -n currency-conversion
```

### Monitor Resource Usage (requires metrics-server)
```bash
kubectl top pods -n currency-conversion
kubectl top nodes
```

## 🚀 Common Operations

### Scale a Deployment
```bash
kubectl scale deployment forex-service --replicas=3 -n currency-conversion
```

### Update Image
```bash
kubectl set image deployment/forex-service \
  forex-service=currency-conversion-forex-service:2.0 \
  -n currency-conversion
```

### Restart a Deployment
```bash
kubectl rollout restart deployment/forex-service -n currency-conversion
```

### Delete a Deployment
```bash
kubectl delete deployment forex-service -n currency-conversion
```

## 🧹 Cleanup

### Delete All Resources
```bash
kubectl delete namespace currency-conversion
```

### Stop Minikube
```bash
minikube stop
```

### Delete Minikube Cluster
```bash
minikube delete
```

## 🆚 Kubernetes vs Docker Compose

| Feature | Docker Compose | Kubernetes |
|---------|---|---|
| **Setup Complexity** | Simple | Moderate |
| **Local Development** | ✅ Best | ✅ Good |
| **Production Ready** | ❌ No | ✅ Yes |
| **Scaling** | Manual | Automatic |
| **Health Management** | Basic | Advanced |
| **Networking** | Bridge | Service DNS |
| **Persistent Storage** | Volumes | PersistentVolumes |
| **Resource Limits** | Yes | Advanced |
| **Learning Curve** | Easy | Steep |

## 📚 Kubernetes Manifest Explanation

### Namespace (`0-namespace.yaml`)
- Creates an isolated environment for all currency-conversion resources
- Prevents naming conflicts with other applications

### ConfigMaps (`1-configmaps.yaml`)
- Stores application.yml configurations for each service
- Changes can be made without rebuilding Docker images
- Mounted into pods as volumes

### Deployments & Services
- **Deployment**: Manages pod replicas, updates, and rollbacks
- **Service (ClusterIP)**: Internal pod-to-pod communication
- **Service (NodePort)**: External access via node IP + port

### Init Containers
- `wait-for-eureka`: Ensures Eureka starts before other services
- `wait-for-forex`: Ensures Forex Service starts before Currency Conversion Service
- Prevents startup race conditions

### Health Probes
- **Liveness Probe**: Restarts pod if unhealthy
- **Readiness Probe**: Removes pod from load balancing if not ready
- Both use `/actuator/health` endpoint

## 🔧 Troubleshooting

### Pods Not Starting
```bash
# Check pod status
kubectl describe pod <pod-name> -n currency-conversion

# Check logs
kubectl logs <pod-name> -n currency-conversion

# Common causes:
# - Image not found: Rebuild Docker images
# - Port already in use: Change NodePort
# - Resource limits: Increase node resources
```

### Services Not Discovering Each Other
```bash
# Verify DNS resolution
kubectl exec -it <pod-name> -n currency-conversion -- nslookup eureka-server

# Verify service endpoints
kubectl get endpoints -n currency-conversion
```

### Connection Refused
```bash
# Verify service is running
kubectl get svc -n currency-conversion

# Port forward for debugging
kubectl port-forward svc/eureka-server 8761:8761 -n currency-conversion
```

## 📖 Next Steps

1. **Add Ingress**: Replace NodePorts with Ingress for better routing
2. **Add Persistent Storage**: Use PersistentVolumes for data
3. **Add Secrets**: Store sensitive data securely
4. **Add HPA**: Auto-scale based on CPU/memory
5. **Add Network Policies**: Restrict traffic between pods
6. **Add RBAC**: Control who can access what
7. **Add Service Mesh**: Add Istio for advanced networking

## 🎓 Learning Resources

- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [Kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [Spring Boot on Kubernetes](https://spring.io/guides/gs/spring-boot-kubernetes/)
