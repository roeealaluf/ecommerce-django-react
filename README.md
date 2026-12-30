# E-Commerce DevOps Project

[![CI](https://github.com/roeealaluf/ecommerce-django-react/actions/workflows/ci.yml/badge.svg)](https://github.com/roeealaluf/ecommerce-django-react/actions/workflows/ci.yml)

A production-style DevOps pipeline and AWS infrastructure built around a Django + React e-commerce application.

> **About this project:** The application code is based on an existing open-source Django/React e-commerce app. My work in this repository is the DevOps layer: containerization, CI/CD, infrastructure as code, automated tests, and deployment automation. The project was originally built in 2024 as my DevOps course final project and is being modernized in 2026 (see the roadmap below).

## What I built

- **Docker** — containerized the Django application (`Dockerfile`) for consistent builds and deployment.
- **GitHub Actions CI** — pytest gates the Docker build on every push and pull request; images from `main` are published to GHCR tagged with the commit SHA.
- **Jenkins CI/CD** — the original declarative pipeline (`Jenkinsfile`) from the course, kept and fixed: tests now run before the Docker Hub push and container deploy, with Slack notifications on success/failure.
- **Terraform on AWS** (`main.tf`, region `il-central-1`) — provisions EC2 instances (Jenkins controller, Ubuntu Docker agent, MySQL, Windows), an S3 bucket, an IAM role/policy with an instance profile, and a security group. Instances are bootstrapped with `user_data` scripts.
- **Database backups** — a scheduled MySQL dump on the database instance, uploaded to S3 by a cron job.
- **Automated tests** — pytest + pytest-django tests for user and product APIs (`tests/`).

## Architecture (2024 version)

```mermaid
flowchart LR
    GH[GitHub repo] --> J[Jenkins controller<br/>EC2]
    J -->|build & push image| DH[Docker Hub]
    J -->|run container| AG[Ubuntu Docker agent<br/>EC2]
    J -->|pytest| T[Tests]
    J -->|notify| SL[Slack]
    TF[Terraform] --> AWS[AWS: EC2 / S3 / IAM / SG]
    DB[(MySQL<br/>EC2)] -->|cron backup| S3[(S3 bucket)]
```

## Run it locally

The full stack (Django + PostgreSQL) runs with Docker Compose:

```bash
cp .env.example .env   # then edit .env: set a real DJANGO_SECRET_KEY
docker compose up --build
```

Then open http://localhost:8000

Migrations run automatically on container start. To load the demo
product catalogue into the empty database:

```bash
docker compose exec web python manage.py seed_demo
```

Configuration comes from environment variables (see `.env.example`):
`DJANGO_SECRET_KEY`, `DJANGO_DEBUG`, `DJANGO_ALLOWED_HOSTS` and the
`POSTGRES_*` database settings. Without `POSTGRES_HOST` set, Django
falls back to a local SQLite database for plain (non-Docker) runs.

## Continuous integration

GitHub Actions (`.github/workflows/ci.yml`) runs on every push to
`main` and on pull requests. The pytest suite runs first; the Docker
image is built only if the tests pass. On pushes to `main` the image
is pushed to GitHub Container Registry as
`ghcr.io/roeealaluf/ecommerce-django-react`, tagged with the full
commit SHA (`sha-<commit>`) and `latest`, so any running container
can be traced back to the exact code that produced it. Pull requests
build the image but never publish it.

## Repository layout

| Path | Purpose |
| --- | --- |
| `backend/`, `base/` | Django project and application code |
| `frontend/` | React frontend (prebuilt bundle in `frontend/build`) |
| `tests/` | pytest-django API tests |
| `Dockerfile` | Application container image |
| `Jenkinsfile` | CI/CD pipeline |
| `main.tf` | AWS infrastructure as code |

## 2026 modernization roadmap

- [x] Rewrite README with architecture and project scope
- [x] Move secrets and settings to environment variables; remove committed database/secrets from git
- [x] Production Dockerfile: gunicorn, non-root user, healthcheck, `.dockerignore`
- [x] `docker-compose` stack with PostgreSQL for local development
- [x] GitHub Actions CI: tests before image build, push to GHCR
- [ ] Kubernetes deployment with Helm chart on a local cluster (k3s/kind)
- [ ] GitOps with Argo CD
- [ ] Terraform refactor: variables, least-privilege security groups, remote state
- [ ] Monitoring: Prometheus + Grafana dashboard and alert, plus a runbook
- [ ] Incident drill: broken deployment and rollback, documented

## Application features (upstream app)

Shopping cart, product reviews and ratings, product search and pagination, user profiles and orders, admin product/user/order management, and checkout with PayPal/credit-card integration.
