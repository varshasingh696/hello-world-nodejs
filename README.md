# Hello World Node.js — Docker + GitHub Actions CI/CD

A production-ready Hello World Node.js application, containerized with Docker and automatically built and pushed to Docker Hub via GitHub Actions whenever code is pushed to the `main` branch.

---

## Table of Contents

1. [Assignment Objective](#1-assignment-objective)
2. [Architecture](#2-architecture)
3. [Technology Stack](#3-technology-stack)
4. [Folder Structure](#4-folder-structure)
5. [Prerequisites](#5-prerequisites)
6. [Local Development](#6-local-development)
7. [Docker — Build & Run Locally](#7-docker--build--run-locally)
8. [Verify Application](#8-verify-application)
9. [Docker Hub Setup](#9-docker-hub-setup)
10. [GitHub Repository Setup](#10-github-repository-setup)
11. [GitHub Secrets Setup](#11-github-secrets-setup)
12. [CI/CD Pipeline](#12-cicd-pipeline)
13. [Git Commands (Full Workflow)](#13-git-commands-full-workflow)
14. [Execution Flow: Git Push → Docker Hub](#14-execution-flow-git-push--docker-hub)
15. [Screenshots Checklist](#15-screenshots-checklist)
16. [Interview Questions & Answers](#16-interview-questions--answers)
17. [Viva Questions & Answers](#17-viva-questions--answers)
18. [Common Errors & Fixes](#18-common-errors--fixes)

---

## 1. Assignment Objective

Build an end-to-end DevOps pipeline that:

1. **Creates** a simple Hello World Node.js web application.
2. **Containerizes** it using Docker so it runs consistently on any machine.
3. **Automates deployment** with GitHub Actions CI/CD — every push to `main` automatically builds the Docker image and pushes it to Docker Hub.

This demonstrates the core DevOps workflow: **Code → Build → Container → Registry → Deploy**.

---

## 2. Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         DEVELOPER WORKFLOW                              │
│                                                                         │
│   Local Machine                                                         │
│   ┌──────────────┐    git push     ┌─────────────────────────────────┐│
│   │  server.js   │ ──────────────► │         GitHub Repository         ││
│   │  Dockerfile  │                 │         (main branch)             ││
│   │  package.json│                 └──────────────┬──────────────────┘│
│   └──────────────┘                                │                     │
│                                                   │ triggers            │
│                                                   ▼                     │
│                                    ┌─────────────────────────────────┐  │
│                                    │       GitHub Actions Runner     │  │
│                                    │       (ubuntu-latest VM)        │  │
│                                    │                                 │  │
│                                    │  1. Checkout code               │  │
│                                    │  2. Setup Docker Buildx         │  │
│                                    │  3. Login to Docker Hub         │  │
│                                    │  4. Build Docker image          │  │
│                                    │  5. Push image to Docker Hub    │  │
│                                    └──────────────┬──────────────────┘  │
│                                                   │                     │
│                                                   ▼                     │
│                                    ┌─────────────────────────────────┐  │
│                                    │          Docker Hub             │  │
│                                    │  yourusername/hello-world-nodejs│  │
│                                    │  Tags: latest, <commit-sha>     │  │
│                                    └──────────────┬──────────────────┘  │
│                                                   │                     │
│                                                   ▼                     │
│                                    ┌─────────────────────────────────┐  │
│                                    │   Anyone can pull & run:        │  │
│                                    │   docker pull <image>           │  │
│                                    │   docker run -p 3000:3000 <img> │  │
│                                    └─────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
```

### Component Diagram

```mermaid
flowchart LR
    A[Developer] -->|git push| B[GitHub Repo]
    B -->|webhook trigger| C[GitHub Actions]
    C -->|docker build| D[Docker Image]
    D -->|docker push| E[Docker Hub]
    E -->|docker pull| F[Production / Local]
    F -->|HTTP :3000| G[Hello World App]
```

---

## 3. Technology Stack

| Technology | Purpose | Why This Choice |
|---|---|---|
| **Node.js** | Runtime for the web server | Lightweight, fast, widely used for web APIs |
| **HTTP module** | Built-in web server | No external dependencies; keeps image small |
| **Docker** | Containerization | Consistent environment across dev/staging/prod |
| **Alpine Linux** | Base OS in container | Minimal image size (~50MB vs ~900MB for full Ubuntu) |
| **GitHub Actions** | CI/CD automation | Free for public repos, native GitHub integration |
| **Docker Hub** | Container image registry | Industry-standard public/private image storage |
| **Docker Buildx** | Advanced image builder | Multi-platform builds, layer caching |
| **Git** | Version control | Tracks changes, triggers CI/CD on push |

---

## 4. Folder Structure

```
NodeJsApp/
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # GitHub Actions CI/CD pipeline
├── .dockerignore              # Files excluded from Docker build context
├── .gitignore                 # Files excluded from Git tracking
├── Dockerfile                 # Instructions to build the Docker image
├── package.json               # Node.js project metadata and scripts
├── server.js                  # Main application entry point
└── README.md                  # Project documentation (this file)
```

---

## 5. Prerequisites

Install the following before starting:

| Tool | Version | Download |
|---|---|---|
| Node.js | 18+ | https://nodejs.org |
| Docker Desktop | Latest | https://www.docker.com/products/docker-desktop |
| Git | Latest | https://git-scm.com |
| GitHub Account | — | https://github.com |
| Docker Hub Account | — | https://hub.docker.com |

Verify installations:

```bash
node --version
docker --version
git --version
```

---

## 6. Local Development

### Run without Docker

```bash
# Install dependencies (none required for this app, but good practice)
npm install

# Start the server
npm start
```

Open http://localhost:3000 in your browser.

---

## 7. Docker — Build & Run Locally

### Build the image

```bash
docker build -t hello-world-nodejs:latest .
```

| Flag | Meaning |
|---|---|
| `-t` | Tag/name the image |
| `.` | Build context (current directory) |

### Run the container

```bash
docker run -d -p 3000:3000 --name hello-app hello-world-nodejs:latest
```

| Flag | Meaning |
|---|---|
| `-d` | Run in detached (background) mode |
| `-p 3000:3000` | Map host port 3000 to container port 3000 |
| `--name hello-app` | Assign a friendly name to the container |

### Useful Docker commands

```bash
# List running containers
docker ps

# View container logs
docker logs hello-app

# Stop the container
docker stop hello-app

# Remove the container
docker rm hello-app

# List images
docker images

# Remove the image
docker rmi hello-world-nodejs:latest
```

---

## 8. Verify Application

### Browser

Open http://localhost:3000 — you should see **"Hello World!"**

### curl (command line)

```bash
# Main page
curl http://localhost:3000

# Health check endpoint
curl http://localhost:3000/health
# Expected: {"status":"ok","uptime":...}
```

### Docker health status

```bash
docker inspect --format='{{.State.Health.Status}}' hello-app
# Expected: healthy
```

---

## 9. Docker Hub Setup

### Step 1: Create Docker Hub Account

1. Go to https://hub.docker.com/signup
2. Enter username, email, and password
3. Verify your email address
4. Remember your **username** — you will need it for secrets and image naming

### Step 2: Create Repository

1. Log in to Docker Hub
2. Click **"Create Repository"**
3. Set:
   - **Name:** `hello-world-nodejs`
   - **Visibility:** Public
   - **Description:** Hello World Node.js app
4. Click **Create**

> **Note:** The CI/CD pipeline will create the repository automatically on first push if it does not exist. Manual creation is optional but recommended.

### Step 3: Create Access Token

1. Go to **Account Settings → Security → Access Tokens**
2. Click **"New Access Token"**
3. Description: `github-actions`
4. Permissions: **Read, Write, Delete**
5. Click **Generate**
6. **Copy the token immediately** — it is shown only once

---

## 10. GitHub Repository Setup

### Step 1: Create Repository

1. Go to https://github.com/new
2. Repository name: `hello-world-nodejs`
3. Visibility: Public
4. Do **not** initialize with README (we already have one)
5. Click **Create repository**

### Step 2: Push Local Code

See [Section 13 — Git Commands](#13-git-commands-full-workflow) for the full sequence.

---

## 11. GitHub Secrets Setup

GitHub Actions needs your Docker Hub credentials stored securely as **Secrets**.

### Add Secrets

1. Open your GitHub repository
2. Go to **Settings → Secrets and variables → Actions**
3. Click **"New repository secret"**
4. Add these two secrets:

| Secret Name | Value |
|---|---|
| `DOCKERHUB_USERNAME` | Your Docker Hub username |
| `DOCKERHUB_TOKEN` | The access token you generated (NOT your password) |

> **Security:** Never commit credentials to code. Always use GitHub Secrets for sensitive values.

---

## 12. CI/CD Pipeline

The pipeline is defined in `.github/workflows/ci-cd.yml`.

### What is CI/CD?

- **CI (Continuous Integration):** Automatically build and test code on every push.
- **CD (Continuous Delivery/Deployment):** Automatically deploy built artifacts (Docker images) to a registry.

### Pipeline Trigger

- Runs on every `push` to the `main` branch.

### Pipeline Steps

1. **Checkout** — Clone the repository code
2. **Setup Buildx** — Enable advanced Docker build features
3. **Login** — Authenticate with Docker Hub using secrets
4. **Metadata** — Generate image tags (`latest` + commit SHA)
5. **Build & Push** — Build the Docker image and push to Docker Hub

### View Pipeline Runs

1. Go to your GitHub repository
2. Click the **Actions** tab
3. Click on any workflow run to see logs

---

## 13. Git Commands (Full Workflow)

```bash
# 1. Navigate to project directory
cd NodeJsApp

# 2. Initialize Git repository
git init

# 3. Configure Git (replace with your details)
git config user.name "Your Name"
git config user.email "your.email@example.com"

# 4. Stage all files
git add .

# 5. Create initial commit
git commit -m "feat: add Hello World Node.js app with Docker and CI/CD"

# 6. Rename branch to main
git branch -M main

# 7. Add GitHub remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/hello-world-nodejs.git

# 8. Push to GitHub (triggers CI/CD pipeline)
git push -u origin main

# --- After making changes ---

# 9. Stage changes
git add .

# 10. Commit changes
git commit -m "fix: update server response message"

# 11. Push (triggers CI/CD again)
git push origin main
```

---

## 14. Execution Flow: Git Push → Docker Hub

```
Step 1: Developer runs `git push origin main`
           │
           ▼
Step 2: GitHub receives the push event
           │
           ▼
Step 3: GitHub Actions workflow is triggered (ci-cd.yml)
           │
           ▼
Step 4: GitHub provisions an ubuntu-latest virtual machine (runner)
           │
           ▼
Step 5: Runner checks out the repository code
           │
           ▼
Step 6: Docker Buildx is set up on the runner
           │
           ▼
Step 7: Runner logs in to Docker Hub using encrypted secrets
           │
           ▼
Step 8: Image metadata/tags are generated (latest + commit SHA)
           │
           ▼
Step 9: Docker builds the image using the Dockerfile
           │
           ▼
Step 10: Built image is pushed to Docker Hub
           │   Repository: yourusername/hello-world-nodejs
           │   Tags: latest, abc1234 (commit SHA)
           ▼
Step 11: Pipeline completes ✅ — image is available worldwide
```

### Pull and run the CI-built image

```bash
docker pull YOUR_DOCKERHUB_USERNAME/hello-world-nodejs:latest
docker run -d -p 3000:3000 YOUR_DOCKERHUB_USERNAME/hello-world-nodejs:latest
```

---

## 15. Screenshots Checklist

Capture these screenshots for your assignment submission:

| # | Screenshot | What to Show |
|---|---|---|
| 1 | Project folder structure | VS Code / File Explorer showing all files |
| 2 | `server.js` code | Application source code |
| 3 | `Dockerfile` | Docker build instructions |
| 4 | `ci-cd.yml` | GitHub Actions workflow file |
| 5 | Local app in browser | http://localhost:3000 showing Hello World |
| 6 | `docker build` terminal | Successful image build output |
| 7 | `docker run` + `docker ps` | Container running |
| 8 | `curl /health` response | `{"status":"ok",...}` |
| 9 | Docker Hub account | Profile page |
| 10 | Docker Hub repository | Image with tags (latest, sha) |
| 11 | GitHub repository | Code pushed to main branch |
| 12 | GitHub Secrets | DOCKERHUB_USERNAME and DOCKERHUB_TOKEN set |
| 13 | GitHub Actions — workflow run | Green checkmark / success status |
| 14 | GitHub Actions — build logs | Build and push step logs |
| 15 | Pulled image running | `docker pull` + browser showing app |

---

## 16. Interview Questions & Answers

**Q1: What is containerization?**
> Containerization packages an application with all its dependencies into a single, isolated unit (container) that runs consistently on any system with a container runtime.

**Q2: What is the difference between a Docker image and a container?**
> An image is a read-only template (blueprint). A container is a running instance of an image. You can create multiple containers from one image.

**Q3: Why use Alpine Linux as a base image?**
> Alpine is minimal (~5MB base) compared to Ubuntu (~80MB), resulting in smaller, faster-to-pull images with a reduced attack surface.

**Q4: What is CI/CD?**
> CI automatically builds and tests code on every change. CD automatically deploys the built artifact. Together they enable fast, reliable software delivery.

**Q5: Why use GitHub Secrets instead of hardcoding credentials?**
> Secrets are encrypted, never exposed in logs, and not visible in the repository. Hardcoded credentials are a critical security vulnerability.

**Q6: What is Docker Buildx?**
> Buildx is Docker's extended build toolkit supporting multi-platform builds, advanced caching, and BuildKit features.

**Q7: What does `EXPOSE 3000` do?**
> It documents that the container listens on port 3000. It does NOT publish the port — you still need `-p 3000:3000` with `docker run`.

**Q8: Why run the container as a non-root user?**
> Running as root inside a container is a security risk. If the container is compromised, the attacker has root privileges. A non-root user limits damage.

**Q9: What is a `.dockerignore` file?**
> Like `.gitignore`, it excludes files from the Docker build context, making builds faster and images smaller.

**Q10: What triggers the GitHub Actions workflow?**
> A `push` event to the `main` branch, as defined in the `on:` section of `ci-cd.yml`.

---

## 17. Viva Questions & Answers

**Q1: Explain the Dockerfile line by line.**
> See detailed explanation in the submission document or ask your instructor to review the annotated Dockerfile comments.

**Q2: What happens when you run `docker build`?**
> Docker reads the Dockerfile, sends the build context to the Docker daemon, executes each instruction as a layer, caches layers, and produces a final image.

**Q3: What is a Docker layer?**
> Each Dockerfile instruction creates a layer. Layers are cached and reused, making subsequent builds faster when nothing changed.

**Q4: What is the purpose of `WORKDIR /app`?**
> Sets the current working directory inside the container. All subsequent commands (COPY, RUN, CMD) execute relative to this path.

**Q5: What is the difference between `CMD` and `ENTRYPOINT`?**
> `CMD` provides default commands that can be overridden. `ENTRYPOINT` sets a fixed command that always runs. `CMD` is used here for flexibility.

**Q6: What is Docker Hub?**
> A cloud registry for storing and sharing Docker images, similar to GitHub for code.

**Q7: What is a GitHub Actions runner?**
> A server (GitHub-hosted or self-hosted) that executes workflow jobs. `ubuntu-latest` is a fresh Ubuntu VM created for each job.

**Q8: What is the `HEALTHCHECK` instruction?**
> Tells Docker how to test if the container is healthy. Docker periodically runs the check and reports status (healthy/unhealthy).

**Q9: What is layer caching in Docker builds?**
> Docker caches the result of each build step. If a step's inputs haven't changed, Docker reuses the cached layer instead of rebuilding.

**Q10: How would you deploy this to production?**
> Pull the image from Docker Hub on a server, run it with `docker run` or orchestrate with Kubernetes/Docker Compose, configure a reverse proxy (Nginx), and set up monitoring.

---

## 18. Common Errors & Fixes

| Error | Cause | Fix |
|---|---|---|
| `Cannot connect to Docker daemon` | Docker Desktop not running | Start Docker Desktop and wait until it is ready |
| `port is already allocated` | Port 3000 in use | Use `-p 3001:3000` or stop the conflicting process |
| `denied: requested access denied` | Wrong Docker Hub credentials | Verify `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` secrets |
| `repository does not exist` | Repo name mismatch | Ensure image name matches `username/hello-world-nodejs` |
| `npm ci` fails in Docker build | No `package-lock.json` | Dockerfile falls back to `npm install` automatically |
| GitHub Actions not triggering | Push not to `main` branch | Ensure branch is named `main` and workflow `on:` matches |
| `git push` rejected | Remote has commits you don't have | Run `git pull origin main --rebase` then push again |
| Health check shows `unhealthy` | App not started yet | Wait 5–10 seconds; check logs with `docker logs hello-app` |
| `Error: Username and password required` | Secrets not configured | Add `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` in GitHub Secrets |

---

## Author

**Your Name** — DevOps Assignment Submission

## License

MIT
