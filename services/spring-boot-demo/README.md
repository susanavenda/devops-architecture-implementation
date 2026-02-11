# Spring Boot Demo

A lightweight Spring Boot demonstration application showcasing RESTful API development, dependency injection, and modern Java application patterns.

## Overview

This project provides a clean, minimal Spring Boot application example demonstrating core Spring Boot features and development patterns. It serves as a foundation for building production-ready Java microservices and REST APIs.

## Features

- Spring Boot 3.4.1 framework
- RESTful API endpoints
- Dependency injection with Spring IoC
- Configuration management
- Production-ready actuator endpoints
- Standard Maven project structure

## Tech Stack

- **Framework:** Spring Boot 3.4.1
- **Language:** Java 21
- **Build Tool:** Maven 3.9+
- **Dependencies:** Spring Web, Actuator, Validation

## Getting Started

### Prerequisites

- Java JDK 21+
- Maven 3.9+

### Installation

```bash
git clone https://github.com/susanavenda/spring-boot-demo.git
cd spring-boot-demo
mvn clean install
mvn spring-boot:run
```

The application starts on `http://localhost:8080`

### Run JAR

```bash
mvn clean package
java -jar target/spring-boot-demo-*.jar
```

## Project Structure

```
spring-boot-demo/
├── src/
│   ├── main/java/com/susanavenda/demo/
│   │   ├── DemoApplication.java
│   │   └── controller/
│   └── resources/
│       └── application.properties
├── infrastructure/     # Infrastructure as Code
├── .github/workflows/  # CI/CD workflows
└── pom.xml
```

## API Endpoints

- `GET /api/hello` - Hello endpoint
- `GET /actuator/health` - Health check

## Configuration

Configuration is managed through `src/main/resources/application.properties`:
- Server port
- Application name
- Logging levels
- Actuator endpoints

## Testing

```bash
mvn test
```

## License

Private and proprietary.

## Author

**Susana Venda**
- GitHub: [@susanavenda](https://github.com/susanavenda)
