# Jenkins pipelines for EasyCRUD on EKS

Copy these into your repo (same folder names):
  backend/Jenkinsfile
  frontend/Jenkinsfile
  database/Jenkinsfile

Jenkins jobs (Pipeline script from SCM, branch */main):
  database-pipeline  -> database/Jenkinsfile   (run once)
  backend-pipeline   -> backend/Jenkinsfile
  frontend-pipeline  -> frontend/Jenkinsfile

Run order: database -> backend -> frontend.

One-time Jenkins setup:
  1. Credentials -> Username with password, ID: dockerhub-creds
     (Docker Hub username + access token)
  2. On the Jenkins server:
     sudo usermod -aG docker jenkins && sudo systemctl restart jenkins
  3. Jenkins server IAM role needs EKS access (AdministratorAccess in a lab).

Build with Parameters: set AWS_REGION to your cluster's region
(ap-northeast-1 Tokyo, ap-northeast-2 Seoul, ap-northeast-3 Osaka).

Assumes your YAML is already edited and lives in kubernetes/mariadb/ and
kubernetes/app/ (file names containing "backend" / "frontend"), namespace
student-app, services backend-service and frontend-service, statefulset mariadb.
The gp3 StorageClass must exist before the database pipeline.
