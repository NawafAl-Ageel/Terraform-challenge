#!/bin/bash

# Deployment script for simple-webapp
# This script helps automate the deployment process

set -e

PROJECT_ID="mc-nawaf-ag-sandbox1"
REGION="us-central1"
ZONE="us-central1-a"
CLUSTER_NAME="private-gke"
BASTION_NAME="bastion-mgmt"
IMAGE_NAME="simple-webapp"
REPO_NAME="webapp-repo"

echo "=== Step 1: Getting CloudSQL Private IP ==="
CLOUDSQL_IP=$(gcloud sql instances describe webapp-mysql --project=$PROJECT_ID --format="value(ipAddresses[0].ipAddress)")
echo "CloudSQL Private IP: $CLOUDSQL_IP"

# Update deployment.yaml with CloudSQL IP
if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "s/value: \"10.10.0.3\"/value: \"$CLOUDSQL_IP\"/" k8s/deployment.yaml
else
    sed -i "s/value: \"10.10.0.3\"/value: \"$CLOUDSQL_IP\"/" k8s/deployment.yaml
fi
echo "Updated deployment.yaml with CloudSQL IP"

echo ""
echo "=== Step 2: Building and Pushing Docker Image ==="
echo "Make sure you're in the directory with the Dockerfile and application code"
read -p "Press Enter to continue with Cloud Build..."

gcloud builds submit --config=cloudbuild.yaml \
  --substitutions=_REGION=$REGION,_REPO_NAME=$REPO_NAME,_IMAGE_NAME=$IMAGE_NAME \
  --project=$PROJECT_ID

echo ""
echo "=== Step 3: Connecting to Bastion ==="
echo "You'll now be connected to the bastion. Run these commands:"
echo ""
echo "1. Get GKE credentials:"
echo "   gcloud container clusters get-credentials $CLUSTER_NAME --region=$REGION --project=$PROJECT_ID"
echo ""
echo "2. Create secret:"
echo "   kubectl apply -f k8s/secret.yaml"
echo ""
echo "3. Deploy application:"
echo "   kubectl apply -f k8s/deployment.yaml"
echo "   kubectl apply -f k8s/service.yaml"
echo "   kubectl apply -f k8s/ingress.yaml"
echo ""
echo "4. Check status:"
echo "   kubectl get pods"
echo "   kubectl get ingress"
echo ""
read -p "Press Enter to connect to bastion..."

gcloud compute ssh $BASTION_NAME --tunnel-through-iap --project=$PROJECT_ID --zone=$ZONE

