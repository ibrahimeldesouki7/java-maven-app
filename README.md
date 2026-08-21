# 🚀 Java Maven Application - DevOps CI/CD Showcase

[![Java](https://img.shields.io/badge/Java-8%2B-007396?style=flat-square&logo=openjdk&logoColor=white)](https://www.oracle.com/java/)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-2.3.4-6DB33F?style=flat-square&logo=spring-boot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Maven](https://img.shields.io/badge/Maven-3.6%2B-5B6987?style=flat-square&logo=apache-maven&logoColor=white)](https://maven.apache.org/)
[![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD-335061?style=flat-square&logo=jenkins&logoColor=white)](https://www.jenkins.io/)
[![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED?style=flat-square&logo=docker&logoColor=white)](https://www.docker.com/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?style=flat-square&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Ansible-Automation-5B6987?style=flat-square&logo=ansible&logoColor=white)](https://www.ansible.com/)
[![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20ECR%20%7C%20S3-232F3E?style=flat-square&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)

A production-grade **Spring Boot** web application and end-to-end **DevOps reference repository** demonstrating automated builds, unit testing, containerization, Infrastructure as Code (IaC), configuration management, Jenkins shared libraries, and multi-environment cloud deployments.

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Architecture & DevOps Flow](#-architecture--devops-flow)
- [Comprehensive Branch Catalog & Tools Used](#-comprehensive-branch-catalog--tools-used)
- [Technologies & Tools Summary](#-technologies--tools-summary)
- [Project Directory Structure](#-project-directory-structure)
- [Getting Started & Local Development](#-getting-started--local-development)
- [Docker & Containerization](#-docker--containerization)
- [CI/CD Pipeline Implementation (Jenkins)](#-cicd-pipeline-implementation-jenkins)
- [Infrastructure as Code & Configuration Management](#-infrastructure-as-code--configuration-management)
- [Logging & Observability](#-logging--observability)
- [License](#-license)

---

## 📖 Overview

**`05.java-maven-app`** demonstrates a complete enterprise software delivery lifecycle:

- **Continuous Integration**: Automated compilation, JUnit test execution, and semantic version bumps via Jenkins.
- **Containerization**: Lightweight Alpine JRE Docker images and multi-container Docker Compose definitions.
- **Infrastructure as Code**: Terraform configurations provisioning AWS VPCs, Subnets, Security Groups, and EC2 instances.
- **Configuration Management**: Ansible playbooks automating host bootstrapping and Docker engine installation.
- **Container Orchestration**: Kubernetes deployment and service manifests with dynamic environment substitution.

---

## 🔄 Architecture & DevOps Flow

### System Architecture Exhibit

```text
+---------------------------------------------------------------------------------------------------------+
|                                    DEVOPS PIPELINE ARCHITECTURE                                         |
+---------------------------------------------------------------------------------------------------------+
|                                                                                                         |
|   +------------------+         +------------------+         +---------------------------------------+   |
|   |  Developer Code  |  Push   |  Git Repository  | Webhook |         Jenkins CI/CD Engine          |   |
|   |  Java + Maven    | ------> |  (GitLab / Git)  | ------> |  1. Version Bump (pom.xml)            |   |
|   +------------------+         +------------------+         |  2. Maven Compile & JUnit Test        |   |
|                                                             |  3. Docker Build (Alpine JRE)         |   |
|                                                             +-------------------+-------------------+   |
|                                                                                 |                       |
|                                                                                 | Push Tagged Image     |
|                                                                                 v                       |
|                                                             +---------------------------------------+   |
|                                                             |          Container Registry           |   |
|                                                             |         (AWS ECR / Docker Hub)        |   |
|                                                             +-------------------+-------------------+   |
|                                                                                 |                       |
|                                  +----------------------------------------------+                       |
|                                  | Pull & Deploy                                                        |
|                                  v                                                                      |
|        +-------------------------+-------------------------+-------------------------+                  |
|        |                                                   |                         |                  |
|        v                                                   v                         v                  |
|  +--------------------+                             +-------------+           +-------------------+     |
|  |  Kubernetes (K8s)  |                             |  AWS EC2    |           |  Ansible Control  |     |
|  |  - Deployment.yaml |                             |  (Terraform |           |  - Dynamic AWS    |     |
|  |  - Service.yaml    |                             |   IaC VPC)  |           |    EC2 Inventory  |     |
|  |  - Rolling Updates |                             |  - Compose  |           |  - Server Config  |     |
|  +--------------------+                             +-------------+           +-------------------+     |
|                                                                                                         |
+---------------------------------------------------------------------------------------------------------+
```

```mermaid
flowchart LR
    DEV([Developer]) -->|Git Push| GIT[(Git Repository)]
    GIT -->|Webhook| JENKINS[Jenkins Pipeline]
    
    subgraph CI ["Continuous Integration"]
        JENKINS --> BUILD[Maven Build & Test]
        BUILD --> PKG[Docker Build & Tag]
        PKG --> REGISTRY[(AWS ECR / Docker Hub)]
    end
    
    subgraph CD ["Continuous Deployment Options"]
        REGISTRY --> K8S[Kubernetes Cluster]
        REGISTRY --> EC2[AWS EC2 + Docker Compose]
        REGISTRY --> ANSIBLE[Ansible Managed Hosts]
    end
```

---

## 🌿 Comprehensive Branch Catalog & Tools Used

This repository organizes distinct DevOps practices and architectural patterns across dedicated branches:

| # | Branch Name | Primary Focus & Purpose | Technologies & Tools Used | Key Files |
|:---|:---|:---|:---|:---|
| 1 | **`main` / `master`** | Base Spring Boot application, Maven lifecycle, and baseline CI pipeline. | Java 8, Spring Boot 2.3.4, Apache Maven, JUnit 4, Jenkins | `pom.xml`, `Jenkinsfile`, `src/` |
| 2 | **`k8s`** | Container orchestration using Kubernetes manifests with Docker Compose local stack. | Kubernetes (`kubectl`), Docker, Docker Compose, AWS ECR, Bash | `kubernetes/deployment.yaml`, `kubernetes/service.yaml`, `docker-compose.yaml`, `Dockerfile` |
| 3 | **`deploy-on-k8s`** | End-to-end Kubernetes CI/CD deployment with automated versioning and AWS ECR publishing. | Kubernetes, AWS ECR, Docker, Jenkinsfile, GitLab CI, `envsubst` | `Jenkinsfile`, `kubernetes/`, `server-cmds.sh` |
| 4 | **`feature/sshagent-terraform`** | Automated cloud infrastructure provisioning on AWS followed by SSH container deployment. | Terraform, AWS (VPC, Subnet, IGW, SG, EC2, S3), SSH Agent, Docker | `Terraform/main.tf`, `Terraform/variables.tf`, `entry-script.sh`, `server-cmds.sh` |
| 5 | **`feature/ansible`** | Configuration management, dynamic AWS EC2 host discovery, and automated Docker installation. | Ansible, AWS EC2 Dynamic Inventory, Boto3, Python, SSH, Jenkins | `ansible/my_playbook.yaml`, `ansible/inventory_aws_ec2.yaml`, `ansible/ansible.cfg`, `prepare-ansible-server.sh` |
| 6 | **`jenkins-shared-lib` / `jenkins_shared_lib`** | Modular, reusable Jenkins CI/CD pipeline logic using Pipeline Shared Libraries. | Jenkins Shared Libraries, Groovy, Docker, Maven | `Jenkinsfile`, `script.groovy` |
| 7 | **`jenkins-job` / `jenkins_job`** | Multi-stage Jenkins pipeline execution integrating Kubernetes deployment and EKS cluster rollouts. | Jenkins Pipelines, Kubernetes (EKS), Docker, Docker Compose, Git | `Jenkinsfile`, `deployment.yaml`, `service.yaml`, `docker-compose.yaml` |
| 8 | **`bugfix/jenkins-pipeline`** | Pipeline troubleshooting, credentials integration, and pipeline script fixes. | Jenkins Declarative Pipeline, Groovy, Maven, Docker | `Jenkinsfile`, `script.groovy` |
| 9 | **`feature/script`** | Scripted deployment automation and container lifecycle control. | Groovy, Bash, Docker Compose, Jenkins | `script.groovy`, `server-cmds.sh`, `docker-compose.yaml` |
| 10 | **`feature/payment`** | Application feature expansion branch verifying build integrity and test execution. | Java 8, Spring Boot, Maven, JUnit | `src/main/java/`, `pom.xml` |
| 11 | **`feature/test` / `feature/test2`** | Automated testing, pipeline validation, and CI version bump experiments. | JUnit 4, Maven Surefire, Docker, Jenkins | `src/test/java/AppTest.java`, `Jenkinsfile` |

---

## 🛠️ Technologies & Tools Summary

| Category | Tool / Technology | Version | Key Function in Project |
|:---|:---|:---|:---|
| **Language & Runtime** | **Java (OpenJDK)** | `8 (1.8)` | Backend service runtime |
| **Framework** | **Spring Boot** | `2.3.4.RELEASE` | Embedded Tomcat web server and REST endpoints |
| **Build Automation** | **Apache Maven** | `3.6.0+` | Compilation, artifact management, and plugin execution |
| **Testing** | **JUnit** | `4.13.1` | Unit test execution in Maven lifecycle |
| **Logging** | **Logstash Logback** | `6.4` | JSON structured logs for ELK and log collectors |
| **CI/CD Automation** | **Jenkins** | Declarative & Scripted | Automated build, test, containerization, and release |
| **Modular CI** | **Jenkins Shared Libraries** | Groovy | Reusable pipeline steps and deployment functions |
| **Container Engine** | **Docker** | Multi-stage / Alpine | Lightweight container packaging (`openjdk:8-jre-alpine`) |
| **Container Composition** | **Docker Compose** | `3.8` | Multi-container setup (Spring Boot App + PostgreSQL) |
| **Orchestration** | **Kubernetes** | `Apps/v1`, `v1` | ReplicaSets, Rolling Updates, and Service discovery |
| **IaC** | **Terraform** | `>= 0.12` | AWS VPC, Subnets, Routing, Security Groups, and EC2 |
| **State Storage** | **AWS S3** | S3 Backend | Terraform remote state management |
| **Configuration** | **Ansible** | `2.9+` | Dynamic AWS inventory and remote host configuration |
| **Cloud Provider** | **Amazon Web Services (AWS)** | EC2, ECR, S3, VPC | Cloud infrastructure host and container registry |

---

## 📂 Project Directory Structure

```plaintext
05.java-maven-app/
├── src/
│   ├── main/
│   │   ├── java/com/example/Application.java    # Spring Boot application entry & status endpoint
│   │   └── resources/static/index.html          # Static HTML web interface
│   └── test/
│       └── java/AppTest.java                    # Automated JUnit unit tests
├── Jenkinsfile                                  # Multi-stage CI/CD pipeline script
├── pom.xml                                      # Maven project descriptors, dependencies, plugins
├── Dockerfile                                   # Alpine JRE container image build configuration
├── docker-compose.yaml                          # Container orchestration for App and PostgreSQL
├── kubernetes/                                  # Kubernetes Deployment and Service manifests
│   ├── deployment.yaml                          # Pod replica count, containers, and image pull secrets
│   └── service.yaml                             # Port 80 to 8080 service exposure
├── Terraform/                                   # Infrastructure as Code templates for AWS
│   ├── main.tf                                  # VPC, Subnet, IGW, Security Group, and EC2 instance
│   ├── variables.tf                             # Parameterized AWS infrastructure inputs
│   └── entry-script.sh                          # EC2 user-data cloud-init script for Docker setup
├── ansible/                                     # Server automation configuration
│   ├── ansible.cfg                              # Ansible settings
│   ├── inventory_aws_ec2.yaml                   # Dynamic AWS EC2 inventory file
│   └── my_playbook.yaml                         # Playbook installing Docker and Docker Compose
├── script.groovy                                # Jenkins Shared Library module
├── server-cmds.sh                               # Remote host container deployment script
├── prepare-ansible-server.sh                    # Ansible control node initialization script
└── freestyle_build.sh                           # Jenkins Freestyle job execution script
```

---

## ⚡ Getting Started & Local Development

### Prerequisites
- **JDK 8+** (`java -version`)
- **Apache Maven 3.6+** (`mvn -version`)
- **Docker & Docker Compose** (`docker --version`)
- **Git** (`git --version`)

### 1. Build & Test
```bash
# Run unit test suite
mvn clean test

# Build executable JAR package
mvn clean package
```

### 2. Run Application
```bash
# Execute JAR directly
java -jar target/java-maven-app-*.jar

# Alternatively run using Spring Boot plugin
mvn spring-boot:run
```
> Web endpoint: **`http://localhost:8080`**

---

## 🐳 Docker & Containerization

### Standalone Docker Image
```bash
# Build Alpine-based Docker container
docker build -t java-maven-app:latest .

# Run container on port 8080
docker run -d -p 8080:8080 --name java-app java-maven-app:latest
```

### Docker Compose Multi-Service Stack
```bash
export TAG=latest
docker-compose up -d
```
To stop the environment:
```bash
docker-compose down
```

---

## 🔄 CI/CD Pipeline Implementation (Jenkins)

### Pipeline Stages Overview
1. **Initialize**: Extracts version string from `pom.xml` and appends `$BUILD_NUMBER`.
2. **Build & Test**: Compiles code and verifies test passes via `mvn clean package`.
3. **Docker Build**: Packages application into an Alpine Docker image.
4. **Registry Push**: Logs into AWS ECR / Docker Hub and pushes the versioned image.
5. **Deploy**: Deploys container to Kubernetes or remote EC2 instances.

### Required Jenkins Credentials
- `ecr-credentials`: AWS ECR username and password.
- `jenkins-aws-access-key-id` & `jenkins-aws-secret-access-key`: AWS programmatic access keys.
- `ansible_server_key`: SSH private key for remote server execution.
- `gitlab-credentials`: Credentials for automated Git version commits.

---

## ☁️ Infrastructure as Code & Configuration Management

### Terraform (AWS Infrastructure)
```bash
cd Terraform
terraform init
terraform plan
terraform apply --auto-approve
```

### Ansible (Node Configuration)
```bash
ansible-playbook -i ansible/inventory_aws_ec2.yaml ansible/my_playbook.yaml
```

### Kubernetes Manifests Deployment
```bash
export APP_NAME=java-maven-app
export DOCKER_REPO=<aws-account-id>.dkr.ecr.<region>.amazonaws.com/my-app
export IMAGE_NAME=1.1.0-SNAPSHOT-1

envsubst < kubernetes/deployment.yaml | kubectl apply -f -
envsubst < kubernetes/service.yaml | kubectl apply -f -
```

---

## 📊 Logging & Observability

The application integrates `logstash-logback-encoder:6.4` to produce structured JSON logs:

```json
{
  "@timestamp": "2026-08-21T06:00:00.000+00:00",
  "@version": "1",
  "message": "Java app started",
  "logger_name": "com.example.Application",
  "thread_name": "main",
  "level": "INFO"
}
```
Ready for ingestion by log collectors (**Logstash**, **Fluentd**, **AWS CloudWatch**, **Prometheus/Loki**).

---

## 📄 License

This project is licensed under the MIT License.
