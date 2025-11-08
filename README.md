# Task Manager - Full Stack Application

A production-ready fullstack task management application built with **FastAPI**, **React**, **PostgreSQL**, deployed on **AWS EKS** using **Terraform** and **Kubernetes**.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Cloud                            │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                    VPC (10.0.0.0/16)                  │  │
│  │  ┌────────────────┐         ┌────────────────┐       │  │
│  │  │ Public Subnets │         │Private Subnets │       │  │
│  │  │                │         │                │       │  │
│  │  │  ┌──────────┐  │         │  ┌──────────┐  │       │  │
│  │  │  │   ALB    │  │         │  │   EKS    │  │       │  │
│  │  │  │ Ingress  │──┼────────▶│  │  Nodes   │  │       │  │
│  │  │  └──────────┘  │         │  └──────────┘  │       │  │
│  │  │                │         │                │       │  │
│  │  │  ┌──────────┐  │         │  ┌──────────┐  │       │  │
│  │  │  │   NAT    │  │         │  │   RDS    │  │       │  │
│  │  │  │ Gateway  │──┼────────▶│  │Postgres  │  │       │  │
│  │  │  └──────────┘  │         │  └──────────┘  │       │  │
│  │  └────────────────┘         └────────────────┘       │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘

Application Components:
┌──────────┐     ┌──────────┐     ┌──────────┐
│ Frontend │────▶│ Backend  │────▶│PostgreSQL│
│  React   │     │ FastAPI  │     │          │
└──────────┘     └──────────┘     └──────────┘
```

## Tech Stack

- **Backend**: FastAPI (Python 3.11)
- **Frontend**: React 18 with TypeScript
- **Database**: PostgreSQL 15
- **Infrastructure**: AWS (VPC, EKS, RDS, ALB)
- **IaC**: Terraform
- **Orchestration**: Kubernetes
- **CI/CD**: GitHub Actions
- **Containerization**: Docker with multi-stage builds

## Project Structure

```
.
├── backend/                 # FastAPI backend application
│   ├── app/
│   │   ├── api/            # API endpoints
│   │   ├── core/           # Configuration
│   │   ├── database/       # Database setup
│   │   ├── models/         # SQLAlchemy models
│   │   ├── schemas/        # Pydantic schemas
│   │   └── main.py         # Application entry point
│   ├── Dockerfile          # Backend container image
│   └── requirements.txt    # Python dependencies
│
├── frontend/               # React frontend application
│   ├── public/
│   ├── src/
│   │   ├── services/       # API services
│   │   ├── types/          # TypeScript types
│   │   ├── App.tsx         # Main component
│   │   └── index.tsx       # Entry point
│   ├── Dockerfile          # Frontend container image
│   ├── nginx.conf          # Nginx configuration
│   └── package.json        # Node dependencies
│
├── database/               # Database initialization
│   └── init/
│       └── 01-init.sql     # Schema and seed data
│
├── kubernetes/             # Kubernetes manifests
│   └── base/
│       ├── namespace.yaml
│       ├── configmap.yaml
│       ├── secret.yaml
│       ├── postgres.yaml   # PostgreSQL StatefulSet
│       ├── backend.yaml    # Backend deployment
│       ├── frontend.yaml   # Frontend deployment
│       └── ingress.yaml    # ALB ingress
│
├── terraform/              # Infrastructure as Code
│   ├── modules/
│   │   ├── vpc/           # VPC module
│   │   ├── eks/           # EKS cluster module
│   │   └── rds/           # RDS module (optional)
│   └── environments/
│       └── dev/           # Development environment
│
├── .github/
│   └── workflows/
│       └── ci-cd.yml      # CI/CD pipeline
│
├── docker-compose.yml      # Production-like local setup
├── docker-compose.dev.yml  # Development with hot-reload
└── README.md              # This file
```

## Prerequisites

Before you begin, ensure you have the following installed:

- **Docker** (v20.10+) and **Docker Compose** (v2.0+)
- **Node.js** (v18+) and **npm**
- **Python** (v3.11+)
- **AWS CLI** (v2.0+)
- **kubectl** (v1.28+)
- **Terraform** (v1.6+)
- **git**

For AWS deployment:
- AWS Account with appropriate permissions
- AWS credentials configured (`aws configure`)

## Local Development

### Quick Start with Docker Compose

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd aws_k8b_terraform
   ```

2. **Start all services**
   ```bash
   docker-compose up -d
   ```

3. **Access the application**
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:8000
   - API Docs: http://localhost:8000/docs
   - Database: localhost:5432

4. **Stop all services**
   ```bash
   docker-compose down
   ```

### Development Mode with Hot Reload

For active development with automatic code reloading:

```bash
docker-compose -f docker-compose.dev.yml up
```

This mounts your local code into the containers and enables hot-reload for both frontend and backend.

### Running Components Individually

#### Backend Only

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt

# Set environment variables
export POSTGRES_HOST=localhost
export POSTGRES_USER=postgres
export POSTGRES_PASSWORD=postgres123
export POSTGRES_DB=taskdb

# Run the application
uvicorn app.main:app --reload
```

#### Frontend Only

```bash
cd frontend
npm install
npm start
```

## AWS Deployment

### Step 1: Configure AWS Credentials

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Default region: us-west-2
# Default output format: json
```

### Step 2: Deploy Infrastructure with Terraform

```bash
cd terraform/environments/dev

# Copy and customize variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your desired configuration

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the infrastructure
terraform apply
```

This will create:
- VPC with public and private subnets across 2 AZs
- EKS cluster with managed node group
- Security groups and IAM roles
- NAT gateways for private subnets
- (Optional) RDS PostgreSQL instance

**Expected time**: 15-20 minutes

### Step 3: Configure kubectl

```bash
aws eks update-kubeconfig --region us-west-2 --name task-manager-dev-eks
```

Verify connection:
```bash
kubectl get nodes
```

### Step 4: Install AWS Load Balancer Controller

```bash
# Install using Helm
helm repo add eks https://aws.github.io/eks-charts
helm repo update

# Create service account
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: aws-load-balancer-controller
  namespace: kube-system
  annotations:
    eks.amazonaws.com/role-arn: $(terraform output -raw aws_load_balancer_controller_role_arn)
EOF

# Install the controller
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=task-manager-dev-eks \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
```

### Step 5: Build and Push Docker Images

```bash
# Get ECR login credentials
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-west-2.amazonaws.com

# Create ECR repositories
aws ecr create-repository --repository-name task-manager-backend --region us-west-2
aws ecr create-repository --repository-name task-manager-frontend --region us-west-2

# Build and push backend
cd backend
docker build -t task-manager-backend:latest .
docker tag task-manager-backend:latest <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-backend:latest
docker push <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-backend:latest

# Build and push frontend
cd ../frontend
docker build -t task-manager-frontend:latest .
docker tag task-manager-frontend:latest <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-frontend:latest
docker push <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-frontend:latest
```

### Step 6: Update Kubernetes Manifests

Update the image references in `kubernetes/base/backend.yaml` and `kubernetes/base/frontend.yaml`:

```yaml
# Replace "task-manager-backend:latest" with:
image: <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-backend:latest

# Replace "task-manager-frontend:latest" with:
image: <account-id>.dkr.ecr.us-west-2.amazonaws.com/task-manager-frontend:latest
```

### Step 7: Deploy to Kubernetes

```bash
# Apply all Kubernetes manifests
kubectl apply -k kubernetes/base/

# Or apply individually:
kubectl apply -f kubernetes/base/namespace.yaml
kubectl apply -f kubernetes/base/configmap.yaml
kubectl apply -f kubernetes/base/secret.yaml
kubectl apply -f kubernetes/base/postgres.yaml
kubectl apply -f kubernetes/base/backend.yaml
kubectl apply -f kubernetes/base/frontend.yaml
kubectl apply -f kubernetes/base/ingress.yaml
```

### Step 8: Verify Deployment

```bash
# Check all resources
kubectl get all -n task-manager

# Check pods status
kubectl get pods -n task-manager

# Check ingress and get Load Balancer URL
kubectl get ingress -n task-manager

# View logs
kubectl logs -f deployment/backend -n task-manager
kubectl logs -f deployment/frontend -n task-manager
```

### Step 9: Access the Application

Get the Load Balancer URL:
```bash
kubectl get ingress task-manager-ingress -n task-manager -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Access the application at: `http://<alb-dns-name>`

## Environment Variables

### Backend (.env)

```env
APP_NAME=Task Manager API
APP_VERSION=1.0.0
DEBUG=False

POSTGRES_USER=postgres
POSTGRES_PASSWORD=<your-secure-password>
POSTGRES_HOST=postgres-service
POSTGRES_PORT=5432
POSTGRES_DB=taskdb

CORS_ORIGINS=["http://localhost:3000","http://your-domain.com"]
```

### Frontend (.env)

```env
REACT_APP_API_URL=http://localhost:8000
```

## API Documentation

Once the backend is running, visit:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

### Available Endpoints

- `GET /` - Root endpoint
- `GET /health` - Health check
- `GET /api/v1/tasks` - Get all tasks
- `GET /api/v1/tasks/{id}` - Get task by ID
- `POST /api/v1/tasks` - Create new task
- `PUT /api/v1/tasks/{id}` - Update task
- `DELETE /api/v1/tasks/{id}` - Delete task

## CI/CD Pipeline

The project includes a GitHub Actions workflow that:

1. **Tests and Lints** code on every push/PR
2. **Builds Docker images** for backend and frontend
3. **Validates Terraform** configurations
4. **Deploys to AWS** on merge to main branch

### Setup GitHub Secrets

Add the following secrets to your GitHub repository:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

## Monitoring and Debugging

### View Application Logs

```bash
# Backend logs
kubectl logs -f deployment/backend -n task-manager

# Frontend logs
kubectl logs -f deployment/frontend -n task-manager

# Database logs
kubectl logs -f statefulset/postgres -n task-manager
```

### Connect to Database

```bash
# Port forward to access PostgreSQL locally
kubectl port-forward svc/postgres-service 5432:5432 -n task-manager

# Connect using psql
psql -h localhost -U postgres -d taskdb
```

### Debugging Pods

```bash
# Describe pod
kubectl describe pod <pod-name> -n task-manager

# Execute commands in pod
kubectl exec -it <pod-name> -n task-manager -- /bin/sh

# Get pod events
kubectl get events -n task-manager --sort-by='.lastTimestamp'
```

## Scaling

### Horizontal Pod Autoscaling

```bash
# Scale backend manually
kubectl scale deployment backend --replicas=5 -n task-manager

# Auto-scaling based on CPU
kubectl autoscale deployment backend --cpu-percent=70 --min=2 --max=10 -n task-manager
```

### EKS Node Group Scaling

Update the node group size in Terraform:

```hcl
eks_min_size     = 2
eks_desired_size = 3
eks_max_size     = 10
```

Then apply:
```bash
terraform apply
```

## Cleanup

### Local Environment

```bash
docker-compose down -v
```

### AWS Resources

```bash
# Delete Kubernetes resources
kubectl delete -k kubernetes/base/

# Destroy Terraform infrastructure
cd terraform/environments/dev
terraform destroy
```

**Important**: Ensure all resources are deleted to avoid ongoing charges.

## Troubleshooting

### Common Issues

1. **Pods stuck in Pending state**
   - Check node capacity: `kubectl describe nodes`
   - Check PVC status: `kubectl get pvc -n task-manager`

2. **Database connection errors**
   - Verify PostgreSQL is running: `kubectl get pods -n task-manager`
   - Check service: `kubectl get svc postgres-service -n task-manager`
   - Verify secrets: `kubectl get secret task-manager-secret -n task-manager -o yaml`

3. **Ingress not creating Load Balancer**
   - Check ALB controller logs: `kubectl logs -n kube-system deployment/aws-load-balancer-controller`
   - Verify IAM roles and policies
   - Check security groups

4. **Frontend can't reach backend**
   - Update CORS_ORIGINS in backend configuration
   - Check ingress routing rules
   - Verify backend service is accessible

## Performance Optimization

- Enable CDN (CloudFront) for frontend static assets
- Implement Redis caching for API responses
- Use RDS read replicas for read-heavy workloads
- Enable EKS cluster autoscaler
- Implement connection pooling (already configured)

## Security Best Practices

- ✅ Use AWS Secrets Manager for sensitive data
- ✅ Enable encryption at rest for RDS
- ✅ Run containers as non-root users
- ✅ Use private subnets for workloads
- ✅ Implement network policies in Kubernetes
- ✅ Regular security scanning of Docker images
- ✅ Enable AWS CloudTrail for audit logging

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues and questions:
- Create an issue in the GitHub repository
- Check existing documentation
- Review logs for error messages

---

**Built with ❤️ using FastAPI, React, PostgreSQL, Kubernetes, and Terraform**
