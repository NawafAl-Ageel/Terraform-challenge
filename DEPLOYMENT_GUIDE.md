# Application Deployment Guide

## Step 1: Download the Application

Clone the application repository:
```bash
git clone https://github.com/AHdevoteam/simple-webapp-mysql.git
cd simple-webapp-mysql
```

Copy the application files to your Terraform directory (or work from the cloned directory).

## Step 2: Update Dockerfile

Review the application structure and update the `Dockerfile` in this directory to match the application's requirements (Node.js, Python, Java, etc.).

## Step 3: Get CloudSQL Private IP

First, get the CloudSQL private IP address:
```bash
gcloud sql instances describe webapp-mysql --project mc-nawaf-ag-sandbox1 --format="value(ipAddresses[0].ipAddress)"
```

Update the `DB_HOST` value in `k8s/deployment.yaml` with the actual CloudSQL private IP.

## Step 4: Build and Push Docker Image

### Option A: Using Cloud Build (Recommended)
```bash
gcloud builds submit --config=cloudbuild.yaml \
  --substitutions=_REGION=us-central1,_REPO_NAME=webapp-repo,_IMAGE_NAME=simple-webapp \
  --project=mc-nawaf-ag-sandbox1
```

### Option B: Manual Build and Push
```bash
# Authenticate Docker
gcloud auth configure-docker us-central1-docker.pkg.dev

# Build image
docker build -t us-central1-docker.pkg.dev/mc-nawaf-ag-sandbox1/webapp-repo/simple-webapp:latest .

# Push image
docker push us-central1-docker.pkg.dev/mc-nawaf-ag-sandbox1/webapp-repo/simple-webapp:latest
```

## Step 5: Reserve Static IP for Load Balancer

```bash
gcloud compute addresses create webapp-ip --global --project=mc-nawaf-ag-sandbox1
```

## Step 6: Connect to Bastion and Deploy to GKE

### Connect to Bastion via IAP:
```bash
gcloud compute ssh bastion-mgmt --tunnel-through-iap --project=mc-nawaf-ag-sandbox1 --zone=us-central1-a
```

### On the Bastion:

1. **Get GKE credentials:**
```bash
gcloud container clusters get-credentials private-gke --region=us-central1 --project=mc-nawaf-ag-sandbox1
```

2. **Create the secret:**
```bash
kubectl apply -f k8s/secret.yaml
```

3. **Deploy the application:**
```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml
```

4. **Check deployment status:**
```bash
kubectl get pods
kubectl get services
kubectl get ingress
```

5. **Get the Load Balancer IP:**
```bash
kubectl get ingress simple-webapp-ingress
```

The IP address will be shown in the ADDRESS column. This is your public URL!

## Step 7: Verify Health Check

The application has health check endpoints configured. You can check:
```bash
kubectl describe ingress simple-webapp-ingress
```

## Troubleshooting

- If pods are not starting, check logs: `kubectl logs <pod-name>`
- If database connection fails, verify CloudSQL private IP and firewall rules
- If ingress is not getting an IP, check that the static IP was created and assigned

