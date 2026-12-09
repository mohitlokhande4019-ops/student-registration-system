# 🎓 Student Registration System | CloudBlitz

A full-stack Student Registration System deployed on **Amazon EKS** using Docker, Kubernetes, Jenkins CI/CD and MariaDB.

The project demonstrates how to containerize a full-stack application, automate application delivery through Jenkins pipelines, deploy workloads on Kubernetes and expose the application using AWS Application Load Balancer (ALB).

---

## 📌 Project Overview

The Student Registration System is a web-based CRUD application that allows users to:

- Register new students.
- View registered student records.
- Store student information in MariaDB.
- Delete existing student records.
- Access the application through a public AWS Application Load Balancer URL.

The application is divided into three independent components:

1. **Frontend:** React / Vite application.
2. **Backend:** Java Spring Boot REST API.
3. **Database:** MariaDB relational database.

Each component is deployed separately on Amazon EKS using Kubernetes resources.

## 🏗️ Architecture

```mermaid
flowchart TB
    U[User / Browser]
    ALB[AWS Application Load Balancer]
    ING[AWS ALB Ingress Controller]

    FE[Frontend Service]
    BE[Backend Service]
    DB[MariaDB Headless Service]

    FP[Frontend Pods]
    BP[Spring Boot Backend Pods]
    MP[MariaDB StatefulSet]

    PVC[Persistent Volume Claim]
    EBS[AWS EBS gp3]

    U --> ALB
    ALB --> ING
    ING -->|Path /| FE
    ING -->|Path /api| BE

    FE --> FP
    BE --> BP
    BP --> DB
    DB --> MP
    MP --> PVC
    PVC --> EBS
```

### Application Request Flow

1. The user opens the application using the ALB DNS URL.
2. AWS Application Load Balancer receives incoming HTTP traffic.
3. Kubernetes Ingress routes `/` requests to the frontend service.
4. The frontend serves the React application through Nginx.
5. Frontend JavaScript sends API requests to `/api`.
6. Ingress routes API requests to the Spring Boot backend.
7. Spring Boot processes requests and communicates with MariaDB.
8. MariaDB stores or retrieves student records.
9. The response travels back to the browser.

---

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Frontend | React, Vite, JavaScript, HTML, CSS |
| Backend | Java 17, Spring Boot 3.3.5 |
| Build Tool | Maven |
| Database | MariaDB 10.11, SQL |
| Containerization | Docker |
| Container Registry | Docker Hub |
| Orchestration | Kubernetes |
| Cloud Platform | AWS |
| Kubernetes Service | Amazon EKS |
| CI/CD | Jenkins |
| Load Balancing | AWS Application Load Balancer |
| Ingress | AWS Load Balancer Controller |
| Storage | AWS EBS gp3, Persistent Volume Claim |
| Infrastructure | Terraform / HCL |
| Configuration | Kubernetes ConfigMaps and Secrets |
| Package Management | Helm |
| Cloud CLI | AWS CLI |

---

# 🚀 Implementation Guide

This section explains the implementation workflow from application source code to deployment on Amazon EKS.

## 1. Prerequisites

Before starting the deployment, prepare the following:

### Required tools

- AWS Account
- AWS CLI
- Docker
- kubectl
- eksctl
- Helm
- Terraform
- Jenkins
- Git
- GitHub Account
- Docker Hub Account
- Java 17
- Maven
- Node.js and npm

### AWS Requirements

The AWS environment should have:

- VPC and networking configuration.
- Amazon EKS cluster.
- EKS worker nodes.
- Appropriate IAM roles and policies.
- EKS cluster access configured.
- AWS Load Balancer Controller.
- IAM OIDC provider for IRSA.
- EBS CSI driver for persistent storage.

**AWS Region:** `ap-south-1`

Make sure your AWS CLI credentials and permissions are configured before proceeding.

## 2. Clone the Repository

Clone the project repository:

```bash
git clone https://github.com/mohitlokhande4019-ops/Student-Registration-System.git

cd Student-Registration-System
```

Inspect the project:

```bash
ls -la
```

The repository contains the application source and deployment-related project files. Review the actual frontend, backend, Jenkins and Kubernetes configuration directories before executing deployment commands.

## 3. Configure the Database

The application uses MariaDB 10.11 as its relational database.

### Database configuration

| Configuration | Value |
|---|---|
| Database | MariaDB |
| Database Name | student_db |
| Table | user |
| Port | 3306 |
| Deployment | Kubernetes StatefulSet |
| Storage | Persistent Volume Claim |
| Storage Backend | AWS EBS gp3 |

The database stores student information submitted through the frontend.

### Database deployment workflow

1. Create the `student-app` Kubernetes namespace.
2. Configure database environment variables.
3. Create Kubernetes Secrets for database credentials.
4. Configure persistent storage.
5. Deploy MariaDB using a StatefulSet.
6. Configure a headless Kubernetes Service.
7. Verify database Pod readiness.

Check the database workload:

```bash
kubectl get pods -n student-app
```

Check StatefulSet:

```bash
kubectl get statefulset -n student-app
```

Check persistent volumes:

```bash
kubectl get pvc -n student-app
```

Check database services:

```bash
kubectl get svc -n student-app
```

**Important:** Configure real database credentials through Kubernetes Secrets. Never commit passwords or other sensitive information to GitHub.

## 4. Backend Implementation

The backend is developed using Java 17 and Spring Boot.

### Backend responsibilities

- Handle student registration requests.
- Provide REST API endpoints.
- Process incoming frontend requests.
- Connect to MariaDB.
- Insert student records.
- Retrieve student information.
- Delete student records.

### Backend configuration

The backend connects to MariaDB using the configured database endpoint, username and password.

The database connection settings should be supplied through environment variables or Kubernetes configuration.

### Build the backend

Navigate to the backend source directory containing `pom.xml`:

```bash
mvn clean package
```

The build generates a Spring Boot JAR file inside the Maven `target` directory.

### Dockerize the backend

Build the backend Docker image using the backend Dockerfile:

```bash
docker build -t <dockerhub-username>/student-backend:<version> .
```

Authenticate with Docker Hub:

```bash
docker login
```

Push the image:

```bash
docker push <dockerhub-username>/student-backend:<version>
```

### Backend Kubernetes deployment

Deploy the backend using a Kubernetes Deployment and ClusterIP Service.

The backend Deployment maintains two replicas in the captured project configuration.

Verify the backend:

```bash
kubectl get pods -n student-app
```

```bash
kubectl get deployments -n student-app
```

```bash
kubectl logs -l app=backend -n student-app
```

Check backend rollout:

```bash
kubectl rollout status deployment/backend -n student-app
```

Use the actual Deployment name from your Kubernetes manifests if it differs.

## 5. Frontend Implementation

The frontend is developed using React, Vite, JavaScript, HTML and CSS.

### Frontend responsibilities

- Display the student registration form.
- Accept student details.
- Send registration requests to the backend.
- Display registered students.
- Provide a delete action.
- Communicate with the backend through REST API requests.

### Build and containerize the frontend

Navigate to the frontend source directory:

```bash
npm install
```

Build the application:

```bash
npm run build
```

Build the Docker image using the frontend Dockerfile:

```bash
docker build -t <dockerhub-username>/student-frontend:<version> .
```

Push the image:

```bash
docker push <dockerhub-username>/student-frontend:<version>
```

The frontend API endpoint must be configured to communicate with the backend through the `/api` path.

### Frontend Kubernetes deployment

Deploy the frontend using Kubernetes Deployment and ClusterIP Service resources.

The captured configuration uses two frontend replicas.

Verify:

```bash
kubectl get deployments -n student-app
```

```bash
kubectl get pods -n student-app
```

## 6. AWS Application Load Balancer and Ingress

AWS Application Load Balancer provides the public entry point to the application.

The AWS Load Balancer Controller manages ALB resources through Kubernetes Ingress.

### Prerequisites

- EKS cluster access.
- IAM OIDC provider.
- IAM permissions for the controller.
- Kubernetes service account configured using IRSA.
- AWS Load Balancer Controller installed.
- Correct Ingress class configuration.

### Ingress routing

| Path | Destination |
|---|---|
| `/` | frontend-service |
| `/api` | backend-service |

Apply your Ingress manifest:

```bash
kubectl apply -f <ingress-manifest>.yaml
```

Check Ingress:

```bash
kubectl get ingress -n student-app
```

Check its details:

```bash
kubectl describe ingress -n student-app
```

Wait for the ALB address to be provisioned:

```bash
kubectl get ingress -n student-app -w
```

Once the ALB DNS address is available, open it in your browser.

**Note:** The presentation's captured browser evidence uses HTTP. HTTPS with AWS Certificate Manager (ACM) is a recommended production improvement.

---

# ⚙️ CI/CD Implementation Using Jenkins

Three separate Jenkins pipelines are used to automate delivery of the database, backend and frontend components.

## 7. Jenkins Pipeline 1 – Database

The database pipeline manages database configuration and deployment.

### Pipeline workflow

```text
GitHub Checkout
      |
      v
Connect to EKS
      |
      v
Apply Database Configuration
      |
      v
Deploy Database Infrastructure
      |
      v
Deploy MariaDB StatefulSet
      |
      v
Wait for Database Readiness
      |
      v
Verify Deployment
```

### Main responsibilities

- Checkout source code from GitHub.
- Configure Kubernetes access.
- Apply database configuration.
- Deploy MariaDB StatefulSet.
- Configure persistent storage.
- Wait for database readiness.
- Verify database resources.

## 8. Jenkins Pipeline 2 – Backend

The backend pipeline automates Java application delivery.

### Pipeline workflow

```text
GitHub Checkout
      |
      v
Maven Build
      |
      v
AWS Authentication
      |
      v
Configure EKS Access
      |
      v
Docker Build
      |
      v
Push Image to Docker Hub
      |
      v
Deploy Backend to EKS
      |
      v
Verify Rollout and API
```

### Main responsibilities

- Checkout backend source code.
- Build the application using Maven.
- Authenticate with AWS.
- Configure kubectl.
- Build and push the Docker image.
- Update Kubernetes Deployment.
- Verify backend rollout and API availability.

## 9. Jenkins Pipeline 3 – Frontend

The frontend pipeline automates frontend delivery.

### Pipeline workflow

```text
GitHub Checkout
      |
      v
AWS Authentication
      |
      v
Configure Frontend Environment
      |
      v
Docker Build
      |
      v
Push Image to Docker Hub
      |
      v
Deploy Frontend to EKS
      |
      v
Verify Deployment
```

### Main responsibilities

- Checkout frontend source code.
- Configure the frontend API endpoint.
- Build the Docker image.
- Push the image to Docker Hub.
- Deploy the frontend to Kubernetes.
- Verify the frontend rollout.

### CI/CD Architecture

```mermaid
flowchart TD
    A[Developer Pushes Code to GitHub]
    B[Jenkins Pipeline]
    C[Maven / Frontend Build]
    D[Docker Image Build]
    E[Docker Hub]
    F[Amazon EKS]
    G[Kubernetes Deployment]
    H[Running Application]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
```

### Jenkins Credentials

Configure the necessary credentials securely in Jenkins:

- GitHub repository access.
- Docker Hub username and password/token.
- AWS authentication.
- EKS cluster access.

Do not hardcode passwords, access keys or tokens inside Jenkinsfiles.

---

# ☸️ Kubernetes Resources

The application uses multiple Kubernetes resources to manage the frontend, backend and database.

| Kubernetes Resource | Purpose |
|---|---|
| Namespace | Isolates application resources |
| Deployment | Manages frontend and backend Pods |
| Service | Provides stable internal communication |
| StatefulSet | Manages MariaDB |
| Headless Service | Provides stable database Pod networking |
| Ingress | Routes external HTTP traffic |
| ConfigMap | Stores non-sensitive configuration |
| Secret | Stores database credentials |
| PersistentVolumeClaim | Requests persistent storage |
| HorizontalPodAutoscaler | Configures application scaling |

### Check Kubernetes resources

List Pods:

```bash
kubectl get pods -n student-app
```

List Deployments:

```bash
kubectl get deployments -n student-app
```

List Services:

```bash
kubectl get svc -n student-app
```

List Ingress:

```bash
kubectl get ingress -n student-app
```

List storage:

```bash
kubectl get pvc -n student-app
```

View all application resources:

```bash
kubectl get all -n student-app
```

---

# 💾 Database Persistence and Verification

MariaDB uses a Kubernetes StatefulSet with persistent storage backed by AWS EBS gp3.

This allows database storage to remain available when a database Pod is replaced, provided the persistent volume is retained and correctly reattached.

### Database verification

Connect to the MariaDB Pod using the appropriate database credentials:

```bash
kubectl exec -it mariadb-0 -n student-app -- mariadb -u <username> -p
```

Select the database:

```sql
USE student_db;
```

View the tables:

```sql
SHOW TABLES;
```

Check student records:

```sql
SELECT * FROM user;
```

The project presentation includes database verification showing two student records present at the time of capture.

---

# 🧪 Testing and Verification

The project uses build, deployment, functional and database verification.

### 1. Build Verification

- Backend Maven build.
- Frontend Docker build.
- Docker image push.
- Jenkins pipeline execution.

### 2. Deployment Verification

```bash
kubectl get pods -n student-app
```

```bash
kubectl get deployments -n student-app
```

```bash
kubectl get svc -n student-app
```

```bash
kubectl get ingress -n student-app
```

### 3. Functional Verification

- Open the application through the ALB DNS URL.
- Submit student registration details.
- Verify student records in the interface.
- Test the delete functionality.

### 4. Database Verification

Execute:

```sql
SELECT * FROM user;
```

Verify that registered student information is stored in MariaDB.

---

# 📊 Project Deployment Evidence

The project presentation includes screenshots documenting the application and deployment.

### Application Screenshots

**Empty registration state**

The registration form is displayed with an empty student records table.

**Registered student records**

The registration interface displays two student records, including the student details and delete action.

### Jenkins Pipeline Evidence

The presentation documents successful execution of:

- Frontend Pipeline – Run #2.
- Database Pipeline – Run #2.
- Backend Pipeline – Run #4.

The screenshots also show earlier failed attempts followed by successful runs, demonstrating troubleshooting and correction.

### Kubernetes Runtime Evidence

The captured Kubernetes state showed:

| Component | Observed Ready Pods |
|---|---:|
| Frontend | 2/2 |
| Backend | 2/2 |
| MariaDB | 1/1 |
| EKS Worker Nodes | 2 Ready |

### Database Evidence

The MariaDB verification screenshots demonstrate:

- Database: `student_db`
- Table: `user`
- Database version: MariaDB 10.11
- Two student records in the final captured SQL output.

---

# 📈 Scaling and Availability

The captured configuration includes:

| Component | Configuration |
|---|---|
| Frontend | 2 replicas |
| Backend | 2 replicas |
| MariaDB | 1 StatefulSet replica |
| Backend HPA | Minimum 2, maximum 5 |
| CPU Target | 70% |
| Memory Target | 80% |

**Important operational note:** HPA metrics were reported as unknown in the captured environment. Metrics Server and resource metrics must be verified before claiming successful automatic scaling.

MariaDB uses persistent storage, but a single StatefulSet replica does not provide database high availability.

---

# 🔐 Security Considerations

Security practices used or recommended for this deployment:

- Use IAM roles for AWS permissions.
- Use IRSA for AWS Load Balancer Controller access.
- Store database credentials in Kubernetes Secrets.
- Keep sensitive information out of GitHub.
- Restrict database access to backend workloads.
- Use restricted security groups.
- Prefer private worker nodes.
- Use versioned Docker images.
- Scan Docker images for vulnerabilities.
- Encrypt EBS volumes.
- Configure HTTPS using AWS Certificate Manager.
- Implement centralized logging and monitoring.

---

# 🛠️ Challenges and Learnings

During implementation, several practical DevOps challenges were encountered.

### Challenges

1. AWS region environment variable was empty in a Jenkins shell, producing an invalid STS endpoint.
2. EKS OIDC provider and IAM trust relationship required correct configuration.
3. AWS Load Balancer Controller required appropriate IAM permissions.
4. Kubernetes Secrets needed to exist before database deployment checks.
5. Jenkins pipeline failures required stage-level log analysis.

### Key Learnings

- Building automated Jenkins CI/CD pipelines.
- Containerizing frontend and backend applications.
- Managing Kubernetes Deployments and StatefulSets.
- Configuring AWS EKS and worker nodes.
- Understanding IAM roles and IRSA.
- Configuring ALB Ingress.
- Implementing persistent storage using EBS and PVC.
- Troubleshooting application-to-database connectivity.
- Verifying database persistence using SQL.
- Managing application configuration through Kubernetes resources.

---

# 🔄 Backup and Disaster Recovery

The captured project demonstrates persistent MariaDB storage using EBS gp3. A scheduled backup and completed restore process were not documented in the project evidence.

Recommended production improvements:

- Schedule MariaDB logical backups.
- Store encrypted backups in Amazon S3.
- Configure S3 versioning and lifecycle policies.
- Use EBS snapshots for volume recovery.
- Maintain separate backup credentials.
- Test database restoration regularly.
- Document recovery point objective (RPO) and recovery time objective (RTO).

---

# 🚀 Future Enhancements

Planned improvements for production readiness:

- Enable HTTPS using AWS Certificate Manager.
- Configure and verify Horizontal Pod Autoscaler metrics.
- Add automated unit and integration tests.
- Implement API testing.
- Add browser-based end-to-end testing.
- Integrate monitoring and centralized logging.
- Configure scheduled database backups.
- Implement database high availability.
- Add disaster recovery and restore testing.
- Improve container image security.

---

# 👨‍💻 Project Information

**Project Name:** CloudBlitz – Student Registration System

**Project Type:** Full-Stack Application / DevOps / Cloud Deployment

**Cloud Platform:** Amazon Web Services

**Kubernetes Platform:** Amazon EKS

**CI/CD Tool:** Jenkins

**Containerization:** Docker

**Database:** MariaDB

**Region:** AWS Asia Pacific (Mumbai) – `ap-south-1`

**Developer:** Mohit Mahendra Lokhande

**Batch:** CDEC-B75

---

## ⭐ Key Highlights

- Full-stack student registration application.
- React frontend and Java Spring Boot backend.
- MariaDB relational database.
- Docker-based application containerization.
- Three separate Jenkins CI/CD pipelines.
- Kubernetes deployment on Amazon EKS.
- AWS Application Load Balancer integration.
- Persistent database storage using AWS EBS.
- Database verification through SQL.
- Automated deployment and rollout verification.

---

**Thank you for visiting this project!**

If you find this project useful, feel free to explore the source code and implementation.

**GitHub Repository:**  
https://github.com/mohitlokhande4019-ops/Student-Registration-System

