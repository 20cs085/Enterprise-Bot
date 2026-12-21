# Enterprise Bot – DevOps Automation Project

## 1. Project Overview

Enterprise Bot is a containerized Flask application deployed on a local Kubernetes cluster using Docker, kind, kubectl, and Helm.

This project automates the installation of required DevOps tools, Kubernetes cluster creation, Docker image building, and application deployment using a single command.

### Project Objectives

- Develop a Flask application.
- Containerize the application using Docker.
- Create a local Kubernetes cluster using kind.
- Load the Docker image into the kind cluster.
- Deploy the application using a Helm chart.
- Automate the complete setup and deployment process using shell scripts.
- Verify the application deployment and health status.

## 2. Prerequisites

The following tools and technologies are used:

- Windows operating system
- WSL 2
- Ubuntu 24.04
- Git
- Docker
- kind
- kubectl
- Helm

**Note:** Python does not need to be installed separately on Ubuntu. The Dockerfile uses the `python:3.12-slim` image, which includes Python and provides the runtime required by the application.

## 3. Install WSL 2 and Ubuntu

WSL (Windows Subsystem for Linux) allows Linux environments to run directly on Windows.

**Step 1: Open PowerShell as Administrator.**

Execute:

```powershell
wsl --install
```

**Explanation:**

- `wsl --install` – Installs WSL and the default Ubuntu Linux distribution.

**Step 2:** Restart the system if required.

**Step 3:** Open Ubuntu from the Windows Start menu.

Create your Ubuntu username and password when prompted.

**Step 4: Verify Ubuntu installation.**

```bash
lsb_release -a
```
![alt text](image-3.png)

**Explanation:**

- `lsb_release -a` – Displays the installed Ubuntu distribution and version.

## 4.Open Ubuntu Terminal

1. Open the **Windows Start Menu**.
2. Search for **Ubuntu**.
3. Open the Ubuntu Terminal.

![alt text](<Screenshot (308).png>)

### Update the Package List

Execute the following commands:

```bash
sudo apt update
sudo apt upgrade -y
```

**Explanation:**
- `sudo apt update` – Updates the package lists from the configured repositories.
- `sudo apt upgrade -y` – Upgrades the installed packages to their latest available versions and automatically confirms the installation.


## 5.Check Git Installation

Execute the following command to check whether Git is installed:

```bash
git --version
```

If Git is not installed, install it using:

```bash
sudo apt install git -y
```

Verify the Git installation:

```bash
git --version
```
![alt text](image-5.png)

**Explanation:**
- `git --version` – Checks the installed Git version.
- `sudo apt install git -y` – Installs Git and automatically confirms the installation.
- Run `git --version` again to verify successful installation.

## 6. Create the Enterprise Bot Project

Create the main project directory:

```bash
mkdir Enterprise-Bot
cd Enterprise-Bot
```
![alt text](image-4.png)

Create the required directories:

```bash
mkdir service chart script
mkdir chart/templates
```

**Explanation:**

- `mkdir Enterprise-Bot` – Creates the main project directory.
- `cd Enterprise-Bot` – Moves into the project directory.
- `mkdir service chart script` – Creates directories for the application, Helm chart, and installation scripts.
- `mkdir chart/templates` – Creates the directory for Kubernetes YAML templates used by Helm.

## 7. Create the Flask Application

Move into the service directory:

```bash
cd service
nano app.py
```

Add the following code:

```python
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "message": "Welcome to Enterprise Bot!",
        "status": "Running"
    })

@app.route("/healthz")
def health():
    return jsonify({
        "status": "healthy"
    }), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
```

**Explanation:**

- `Flask(__name__)` – Creates the Flask application.
- `@app.route("/")` – Defines the main application endpoint.
- `@app.route("/healthz")` – Defines the health-check endpoint.
- `host="0.0.0.0"` – Allows the application to accept connections from outside the container.
- `port=8080` – Defines the application port inside the container.
- `jsonify()` – Returns the application response in JSON format.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.


## 8. ## Create requirements.txt

The `requirements.txt` file contains the Python dependencies required to run the Flask application.

Navigate to the service directory:

```bash
cd service
```

Create the dependency file:

```bash
nano requirements.txt
```

Add the following dependencies:

```text
Flask==3.1.2
gunicorn==23.0.0
```

**Explanation:**

- `Flask==3.1.2` – Installs the specified version of the Flask framework used to develop the web application.
- `gunicorn==23.0.0` – Installs Gunicorn, a production-ready WSGI server used to run the Flask application.
- `==` – Specifies the exact package version to install.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

Verify the contents:

```bash
cat requirements.txt
```

**Expected output:**

```text
Flask==3.1.2
gunicorn==23.0.0
```

## 9. Create the Dockerfile

Create:

```bash
nano Dockerfile
```

Add:

```dockerfile
# Stage 1: Build dependencies
FROM python:3.12-slim AS builder

WORKDIR /build

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# Stage 2: Run application
FROM python:3.12-slim AS runtime

WORKDIR /app

COPY --from=builder /install /usr/local

COPY app.py .

RUN useradd --create-home --uid 10001 appuser

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
```

**Explanation:**

- `FROM python:3.12-slim AS builder` – Uses a lightweight Python image to build the dependencies.
- `WORKDIR /build` – Sets the working directory inside the builder stage.
- `COPY requirements.txt .` – Copies the dependency file into the container.
- `RUN pip install` – Installs Python dependencies.
- `FROM python:3.12-slim AS runtime` – Creates the runtime stage.
- `WORKDIR /app` – Sets the application working directory.
- `COPY --from=builder` – Copies installed dependencies from the builder stage.
- `COPY app.py .` – Copies the Flask application into the container.
- `RUN useradd` – Creates a non-root application user.
- `USER appuser` – Runs the application using the non-root user.
- `EXPOSE 8080` – Documents the application port.
- `CMD` – Starts the application using Gunicorn.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

## 10. Create the Helm Chart

Move back to the main project directory:

```bash
cd ..
cd chart
```

### 10.1 Chart.yaml

Create:

```bash
nano Chart.yaml
```

Add:

```yaml
apiVersion: v2
name: enterprise-bot
description: Helm chart for Enterprise Bot application
type: application
version: 0.1.0
appVersion: "1.0"
```

**Explanation:**

- `apiVersion` – Specifies the Helm chart format version.
- `name` – Defines the Helm chart name.
- `description` – Describes the application chart.
- `type` – Identifies this as an application chart.
- `version` – Defines the Helm chart version.
- `appVersion` – Defines the application version.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 10.2 values.yaml

Create:

```bash
nano values.yaml
```

Add:

```yaml
replicaCount: 2

image:
  repository: enterprise-bot
  tag: "1.0"
  pullPolicy: IfNotPresent

service:
  type: NodePort
  port: 80
  targetPort: 8080
  nodePort: 30080

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 500m
    memory: 256Mi

config:
  APP_ENV: production

ingress:
  enabled: false
  className: nginx
  host: enterprise-bot.local
  path: /
  pathType: Prefix
```

**Explanation:**

- `replicaCount` – Specifies the number of application replicas.
- `repository` – Defines the Docker image name.
- `tag` – Specifies the Docker image version.
- `pullPolicy` – Controls when Kubernetes pulls the Docker image.
- `service.type` – Defines the Kubernetes Service type.
- `port` – Specifies the Service port.
- `targetPort` – Specifies the application container port.
- `nodePort` – Defines the NodePort value.
- `config` – Defines application environment variables.
- `resources` – Defines CPU and memory requests and limits.
- `ingress.enabled` – Controls whether Ingress is enabled.
- `className` – Defines the Ingress controller class.
- `host` – Defines the hostname used for Ingress.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 10.3 Create Deployment Template

Move into the templates directory:

```bash
cd templates
nano deployment.yaml
```

Add:

```yaml
apiVersion: apps/v1
kind: Deployment

metadata:
  name: enterprise-bot

spec:
  replicas: 2

  selector:
    matchLabels:
      app: enterprise-bot

  template:
    metadata:
      labels:
        app: enterprise-bot

    spec:
      containers:
        - name: enterprise-bot
          image: "enterprise-bot:1.0"
          imagePullPolicy: IfNotPresent

          ports:
            - containerPort: 8080

          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080

          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080

          resources:
            limits:
              cpu: 500m
              memory: 256Mi
            requests:
              cpu: 100m
              memory: 128Mi

          envFrom:
            - configMapRef:
                name: enterprise-bot-config
```

**Explanation:**

- `kind: Deployment` – Creates a Kubernetes Deployment.
- `replicas` – Specifies the number of application Pods.
- `selector` – Identifies the application Pods managed by the Deployment.
- `image` – Specifies the Docker image used by the container.
- `containerPort` – Defines the application container port.
- `livenessProbe` – Checks whether the application is running properly.
- `readinessProbe` – Checks whether the application is ready to receive traffic.
- `resources` – Applies CPU and memory requirements.
- `envFrom` – Loads environment variables from the ConfigMap.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 10.4 Create ConfigMap Template

```bash
nano configmap.yaml
```

Add:

```yaml
apiVersion: v1
kind: ConfigMap

metadata:
  name: enterprise-bot-config

data:
  APP_ENV: "production"
```

**Explanation:**

- `kind: ConfigMap` – Creates a Kubernetes ConfigMap.
- `metadata.name` – Defines the ConfigMap name.
- `data` – Stores application configuration values.
- `APP_ENV` – Defines the application environment.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 10.5 Create Service Template

```bash
nano service.yaml
```

Add:

```yaml
apiVersion: v1
kind: Service

metadata:
  name: enterprise-bot

spec:
  type: NodePort

  selector:
    app: enterprise-bot

  ports:
    - protocol: TCP
      port: 80
      targetPort: 8080
      nodePort: 30080
```

**Explanation:**

- `kind: Service` – Creates a Kubernetes Service.
- `type: NodePort` – Exposes the Service through a port on the Kubernetes node.
- `selector` – Selects the application Pods.
- `port` – Defines the Service port.
- `targetPort` – Forwards traffic to the application container port.
- `nodePort` – Defines the NodePort value.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 10.6 Create Ingress Template

```bash
nano ingress.yaml
```

Add:

```yaml
{{- if .Values.ingress.enabled }}
apiVersion: networking.k8s.io/v1
kind: Ingress

metadata:
  name: {{ .Release.Name }}

spec:
  ingressClassName: {{ .Values.ingress.className }}

  rules:
    - host: {{ .Values.ingress.host | quote }}
      http:
        paths:
          - path: {{ .Values.ingress.path }}
            pathType: {{ .Values.ingress.pathType }}
            backend:
              service:
                name: {{ .Release.Name }}
                port:
                  number: {{ .Values.service.port }}
{{- end }}
```

**Explanation:**

- `ingress.enabled` – Checks whether Ingress is enabled.
- `ingressClassName` – Defines the Ingress controller class.
- `host` – Defines the hostname used to access the application.
- `backend` – Routes incoming requests to the Kubernetes Service.
- `.Release.Name` – Gets the Helm release name.
- `.Values` – Reads configuration values from values.yaml.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

**Note:** Ingress is disabled by default. This project uses Kubernetes port forwarding to access the application.

## 11. Create Installation Scripts

Move back to the project root:

```bash
cd ../..
```

### 11.1 Install Docker

Create:

```bash
nano script/install-docker.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "Installing Docker..."

sudo apt update
sudo apt install -y docker.io

echo "Starting Docker service..."
sudo service docker start

echo "Checking Docker version..."
docker --version

echo "Running Docker hello-world test..."
sudo docker run hello-world

echo "Docker installation and verification completed!"
```

**Explanation:**

- `#!/bin/bash` – Runs the script using Bash.
- `set -e` – Stops the script if a command fails.
- `sudo apt update` – Updates Ubuntu package information.
- `sudo apt install -y docker.io` – Installs Docker.
- `sudo service docker start` – Starts the Docker service.
- `docker --version` – Verifies the Docker installation.
- `sudo docker run hello-world` – Tests whether Docker can run a container.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 11.2 Install kubectl

Create:

```bash
nano script/install-kubectl.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "Installing kubectl..."

sudo apt update
sudo apt install -y curl

ARCH=$(dpkg --print-architecture)

curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/${ARCH}/kubectl"

sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

rm -f kubectl

echo "Verifying kubectl..."
kubectl version --client

echo "kubectl installation completed!"
```

**Explanation:**

- `ARCH` – Detects the Ubuntu system architecture.
- `curl` – Downloads the latest stable kubectl binary.
- `sudo install` – Installs kubectl in the system executable directory.
- `rm -f kubectl` – Removes the downloaded temporary binary.
- `kubectl version --client` – Verifies the kubectl installation.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 11.3 Install kind

Create:

```bash
nano script/install-kind.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "Installing kind..."

sudo apt update
sudo apt install -y curl

ARCH=$(uname -m)

if [ "$ARCH" = "x86_64" ]; then
    KIND_ARCH="amd64"
elif [ "$ARCH" = "aarch64" ]; then
    KIND_ARCH="arm64"
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

curl -Lo ./kind "https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-${KIND_ARCH}"

chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

echo "Verifying kind..."
kind version

echo "kind installation completed!"
```

**Explanation:**

- `ARCH` – Detects the system architecture.
- `if` – Checks whether the system uses x86_64 or aarch64 architecture.
- `KIND_ARCH` – Selects the appropriate kind binary architecture.
- `curl` – Downloads the kind executable.
- `chmod +x` – Gives execution permission to the binary.
- `sudo mv` – Moves kind into the system executable directory.
- `kind version` – Verifies the installation.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 11.4 Install Helm

Create:

```bash
nano script/install-helm.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "Installing Helm..."

sudo apt-get update
sudo apt-get install -y curl

curl -fsSL -o get_helm.sh \
https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4

chmod 700 get_helm.sh
./get_helm.sh

rm -f get_helm.sh

echo "Verifying Helm..."
helm version

echo "Helm installation completed!"
```

**Explanation:**

- `sudo apt-get update` – Updates package information.
- `sudo apt-get install -y curl` – Installs curl.
- `curl` – Downloads the Helm installation script.
- `chmod 700` – Gives the owner permission to execute the script.
- `./get_helm.sh` – Installs Helm.
- `rm -f get_helm.sh` – Removes the temporary installation script.
- `helm version` – Verifies the installation.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

### 11.5 Validate Installed Tools

Create:

```bash
nano script/validate.sh
```

Add:

```bash
echo "=====DOCKER======"
docker --version

echo "=====KUBECTL====="
kubectl --version --client

echo "======KIND======"
kind version

echo "=====HELM======="
helm version

echo "====DOCKER STATUS ====="
systemctl is-active docker
```

**Explanation:**

- `docker --version` – Checks the Docker installation.
- `kubectl version --client` – Checks the kubectl installation.
- `kind version` – Checks the kind installation.
- `helm version` – Checks the Helm installation.
- `systemctl is-active docker` – Checks whether the Docker service is active.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

## 12. Create the Main Setup Script

Create:

```bash
nano setup.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "Step 1: Installing Docker"
./script/install-docker.sh

echo "Step 2: Installing kubectl"
./script/install-kubectl.sh

echo "Step 3: Installing kind"
./script/install-kind.sh

echo "Step 4: Installing Helm"
./script/install-helm.sh

echo "Step 5: Validating installed tools"
./script/validate.sh

echo "Step 6: Creating Kubernetes cluster"

if ! kind get clusters | grep -q "^enterprise-bot-cluster$"; then
    kind create cluster --name enterprise-bot-cluster
else
    echo "Kubernetes cluster already exists. Skipping creation."
fi

echo "Step 7: Building Docker image"
docker build -t enterprise-bot:1.0 ./service

echo "Step 8: Loading Docker image into kind"
kind load docker-image enterprise-bot:1.0 --name enterprise-bot-cluster

echo "Step 9: Validating Helm chart"
helm lint ./chart

echo "Step 10: Deploying application using Helm"
helm upgrade --install enterprise-bot ./chart

echo "Setup completed successfully!"
```

**Explanation:**

- `set -e` – Stops the script if a command fails.
- Step 1 – Installs Docker.
- Step 2 – Installs kubectl.
- Step 3 – Installs kind.
- Step 4 – Installs Helm.
- Step 5 – Validates the installed tools.
- Step 6 – Creates a local Kubernetes cluster using kind if it does not already exist.
- Step 7 – Builds the Enterprise Bot Docker image.
- Step 8 – Loads the Docker image into the kind cluster so Kubernetes can use it.
- Step 9 - Validates the Helm chart using helm lint ./chart to identify configuration and template issues before deployment.
- Step 10 – Deploys or upgrades the application using the Helm chart.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

## 13. Create the One-Command Execution Script

Create:

```bash
nano runApp.sh
```

Add:

```bash
#!/bin/bash
set -e

echo "App started"

./setup.sh
```

**Explanation:**

- `#!/bin/bash` – Runs the script using Bash.
- `set -e` – Stops execution if a command fails.
- `echo "App started"` – Displays the application startup message.
- `./setup.sh` – Starts the complete installation and deployment process.

**Save the file:**

1. Press `Ctrl + O` to save.
2. Press `Enter` to confirm.
3. Press `Ctrl + X` to exit Nano.

## 14. Give Execution Permissions

Before running the automation script, we need to provide execute permissions to the shell scripts.

Execute the following commands from the project root directory:

chmod +x setup.sh
chmod +x runApp.sh
chmod +x script/*.sh

Command Explanation

1. chmod +x setup.sh

chmod – Stands for Change Mode. It is a Linux command used to modify file permissions.

+x – Adds execute permission to the file.

setup.sh – Main automation script responsible for installing the required tools, creating the Kubernetes cluster, building the Docker image and deploying the application.

Why do we use it?

To allow Linux to execute the setup.sh script.

2. chmod +x runApp.sh

chmod – Modifies file permissions.

+x – Adds execute permission.

runApp.sh – Startup script that executes the main setup.sh automation script.

Why do we use it?

To execute the application setup process directly using ./runApp.sh.

3. chmod +x script/*.sh

script/ – Directory containing the installation and validation scripts.

* – Wildcard character that matches all filenames.

.sh – Identifies shell script files.

chmod +x – Adds execute permission to all matching shell scripts.

Why do we use it?

The automation script calls other shell scripts to install Docker, kubectl, Kind and Helm. Those scripts must have the appropriate execution permissions.

Verify Script Permissions

Execute:

ls -l setup.sh runApp.sh script/*.sh

![alt text](image-2.png)

Command Explanation:

ls – Lists files and directories.

-l – Displays detailed file information, including permissions.

The remaining arguments specify the scripts to inspect.

Expected Result:

The permission output should contain x for the file owner, for example:

-rwxr-xr-x setup.sh
-rwxr-xr-x runApp.sh
-rwxr-xr-x script/install-docker.sh

Note: The exact permissions may differ depending on the existing file permissions.

## 15. Final Project Structure

```text
Enterprise-Bot/
│
├── service/
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
│
├── chart/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── configmap.yaml
│       ├── deployment.yaml
│       ├── ingress.yaml
│       └── service.yaml
│
├── script/
│   ├── install-docker.sh
│   ├── install-kubectl.sh
│   ├── install-kind.sh
│   ├── install-helm.sh
│   └── validate.sh
│
├── setup.sh
├── runApp.sh
└── README.md
```

## 16. Execute the Automation Script

Run the following command from the project root:

```bash
./runApp.sh
```

**Explanation:**

- `./runApp.sh` – Executes the main script, which installs the required tools, creates the Kubernetes cluster, builds the Docker image, loads the image into kind, and deploys the application using Helm.

The deployment process runs automatically.

## 17. Deployment Flow

The following flow explains how the application is deployed:

```text
                    START
                      |
                      v
                   runApp.sh
                      |
                      v
                    setup.sh
                      |
                      v
              Install Required Tools
                      |
          ---------------------------
          |          |       |      |
          v          v       v      v
        Docker    kubectl   kind   Helm
                      |
                      v
           Create Kubernetes Cluster
                  using kind
                      |
                      v
            Build Docker Image
             enterprise-bot:1.0
                      |
                      v
          Load Image into kind Cluster
                      |
                      v
           Deploy Using Helm Chart
                      |
                      v
           Kubernetes Resources
                      |
          ---------------------------
          |            |            |
          v            v            v
      Deployment    ConfigMap    Service
          |
          v
      Create Application Pods
          (2 replicas)
          |
          v
       Service Routes Traffic
          |
          v
       Port Forwarding
          |
          v
       localhost:9091
          |
          v
          END
```

### Deployment Process Explanation

1. `runApp.sh` starts the automation process.
2. `setup.sh` executes the installation and deployment steps.
3. Docker, kubectl, kind, and Helm are installed.
4. kind creates the local Kubernetes cluster using Docker containers as Kubernetes nodes.
5. Docker builds the Enterprise Bot application image.
6. kind loads the Docker image into the Kubernetes cluster.
7. Helm reads the chart and generates Kubernetes resource configurations.
8. Kubernetes creates the Deployment, ConfigMap, and Service.
9. The Deployment creates and manages two application Pods.
10. The Service routes traffic to the application Pods.
11. Port forwarding allows the application to be accessed from the local browser.

## 18. Verify the Deployment

### 18.1 Check Docker Image

```bash
docker images
```
![alt text](image-6.png)

**Explanation:**

- `docker images` – Lists the Docker images available on the system.

Verify that `enterprise-bot:1.0` is available.

### 18.2 Check kind Cluster

```bash
kind get clusters
```
![alt text](image-7.png)

**Explanation:**

- `kind get clusters` – Lists Kubernetes clusters created using kind.

Verify that `enterprise-bot-cluster` is available.

### 18.3 Check Docker Containers

```bash
docker ps
```
![alt text](image-8.png)

**Explanation:**

- `docker ps` – Displays running Docker containers, including the kind Kubernetes node container.

### 18.4 Check Kubernetes Nodes

```bash
kubectl get nodes
```
![alt text](image-9.png)

**Explanation:**

- `kubectl get nodes` – Displays Kubernetes nodes and their status.

### 18.5 Check Application Pods

```bash
kubectl get pods
```
![alt text](image-10.png)

**Explanation:**

- `kubectl get pods` – Displays the application Pods and their current status.

Expected: Two application Pods should be in the `Running` state.

### 18.6 Check Kubernetes Service

```bash
kubectl get svc
```
![alt text](image-11.png)

**Explanation:**

- `kubectl get svc` – Displays Kubernetes Services and their exposed ports.

### 18.7 Check Helm Release

```bash
helm list
```
![alt text](image-12.png)

**Explanation:**

- `helm list` – Displays the Helm releases deployed in the current namespace.

## 19. Access the Application

Execute:

```bash
kubectl port-forward svc/enterprise-bot 9091:80
```
![alt text](image-13.png)

**Explanation:**

- `kubectl port-forward` – Forwards traffic from your local machine to the Kubernetes Service.
- `9091:80` – Maps local port `9091` to Kubernetes Service port `80`.

Keep this terminal running while accessing the application.

Open the following URL in your browser:

**Application URL:**

http://localhost:9091/


**Health Check URL:**

http://localhost:9091/healthz

### Expected Application Response

```json
{
  "message": "Welcome to Enterprise Bot!",
  "status": "Running"
}
```
![alt text](image-14.png)

### Expected Health Check Response

```json
{
  "status": "healthy"
}
```
![alt text](image-15.png)

## 20. Port Configuration

| Component | Port |
|---|---:|
| Flask application inside container | 8080 |
| Kubernetes Service | 80 |
| Local browser | 9091 |

**Traffic Flow:**

```text
Browser
localhost:9091
       |
       v
Kubernetes Service
Port 80
       |
       v
Application Container
Port 8080
```

## 21. Technologies Used

| Technology | Purpose |
|---|---|
| WSL 2 | Linux environment on Windows |
| Ubuntu | Operating system |
| Python Flask | Application development |
| Docker | Application containerization |
| kind | Local Kubernetes cluster creation |
| Kubernetes | Container orchestration |
| kubectl | Kubernetes command-line management |
| Helm | Kubernetes application deployment |
| Bash | Automation scripting |
| Git | Version control |

## 22. GitHub Repository

**Repository:**

https://github.com/20cs085/Enterprise-Bot.git

Clone the repository:

```bash
git clone https://github.com/20cs085/Enterprise-Bot.git

cd Enterprise-Bot

chmod +x runApp.sh setup.sh script/*.sh

./runApp.sh
```

**Explanation:**

- `git clone` – Downloads the project repository from GitHub.
- `cd Enterprise-Bot` – Moves into the project directory.
- `chmod +x` – Gives execution permission to the scripts.
- `./runApp.sh` – Starts the automated installation and deployment process.

## 23. AI Tool Usage

AI tools were used during development to assist with understanding DevOps concepts, troubleshooting issues, reviewing configuration files, and preparing documentation.

All project configurations and deployment steps were reviewed and tested in the local WSL Ubuntu environment.

