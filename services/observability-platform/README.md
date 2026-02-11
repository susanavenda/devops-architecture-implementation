# Observability Platform

OpenTelemetry demo applications for observability patterns - tracing, metrics, and APM.

## Applications

| App | Description |
|-----|-------------|
| **opentelemetry-java** | OpenTelemetry Java demo - Ad service, fraud-detection (gRPC, protobuf) |
| **kafka-apm-java** | Kafka APM Java integration |

## Structure

```
observability-platform/
├── opentelemetry-java/   # Gradle multi-project (ad, fraud-detection)
└── kafka-apm-java/      # Maven project
```

## Building

The OpenTelemetry demo uses Gradle. From the `opentelemetry-java` directory:

```bash
cd opentelemetry-java
./gradlew build
```

For kafka-apm-java (Maven):

```bash
cd kafka-apm-java
mvn clean package
```

## Note

This is merged from the standalone observability-platform project. Build outputs (target/, build/, .gradle/, bin/) are gitignored.
