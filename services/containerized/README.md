# Containerized Applications

A collection of containerized application examples demonstrating Docker, Kubernetes, and OpenShift deployment patterns across multiple programming languages.

## Overview

This repository contains containerized application examples designed for learning and demonstrating containerization best practices. Includes REST APIs, web applications, microservices, and CI/CD integrations.

## Features

- Multi-language examples (Java, Node.js, PHP, Go)
- Docker and Docker Compose configurations
- Kubernetes and OpenShift deployment manifests
- CI/CD pipeline examples
- Production-ready patterns

## Tech Stack

- **Languages:** Java, Node.js, PHP, Go
- **Frameworks:** JAX-RS, Spring Boot, Express, WildFly
- **Containers:** Docker, Kubernetes, OpenShift
- **CI/CD:** Jenkins, GitHub Actions

## Getting Started

### Prerequisites

- Docker Desktop or Docker Engine
- Kubernetes cluster (optional)
- Java JDK 8+, Node.js 14+ (as needed)
- Maven (for Java builds)

### Running with Docker

```bash
git clone https://github.com/susanavenda/containerized-apps.git
cd containerized-apps/hello-java
docker build -t hello-java .
docker run -p 8080:8080 hello-java
```

### Kubernetes Deployment

```bash
kubectl apply -f k8s/
```

## Project Structure

```
containerized-apps/
├── hello-java/          # Java REST API
├── micro-java/          # Java microservice
├── movies/              # Spring Boot API
├── todo-api-micro/      # Todo API microservice
├── infrastructure/       # Infrastructure as Code
└── .github/workflows/   # CI/CD workflows
```

## Application Examples

- **Java:** hello-java, micro-java, movies, todo-api-micro
- **Node.js:** todo-backend, books
- **PHP:** php-hello-dockerfile
- **Go:** go-hello

## Best Practices

- Multi-stage Docker builds
- Non-root container users
- Health checks and probes
- Layer optimization
- Security hardening

## License

Private and proprietary.

## Author

**Susana Venda**
- GitHub: [@susanavenda](https://github.com/susanavenda)
