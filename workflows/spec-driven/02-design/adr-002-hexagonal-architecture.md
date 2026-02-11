# ADR-002: Hexagonal Architecture (Ports & Adapters)

**Status:** Accepted  
**Date:** 2026-02-09  
**Owner:** —  
**Supersedes:** —  
**Superseded by:** —

---

## Decision

Each microservice will follow the **Hexagonal Architecture** (Ports & Adapters) pattern.

## Context

Services need to:
- Be testable in isolation
- Support multiple adapters (REST API, message queue, gRPC)
- Integrate with various external systems (S3, databases, virus scanners)
- Maintain clear separation between business logic and infrastructure
- Be easily replaceable/upgradeable

## Considered Options

### Option 1: Layered Architecture
- **Pros:** Simple, well-understood
- **Cons:** Tight coupling to infrastructure, difficult to test, violates dependency rule
- **Verdict:** Rejected

### Option 2: Hexagonal Architecture
- **Pros:** Testability, flexibility, clear boundaries, dependency inversion
- **Cons:** More initial structure, requires discipline
- **Verdict:** Accepted

### Option 3: Clean Architecture
- **Pros:** Similar benefits to Hexagonal, more layers
- **Cons:** More complex, may be overkill for some services
- **Verdict:** Considered but Hexagonal is sufficient

## Architecture Structure

```
Service/
├── domain/           # Core business logic (no dependencies)
│   ├── entities/
│   ├── value-objects/
│   └── domain-services/
├── application/      # Use cases / application services
│   └── ports/        # Interfaces (inbound/outbound)
├── adapters/
│   ├── inbound/      # REST, gRPC, message listeners
│   └── outbound/     # Database, S3, external APIs
└── infrastructure/   # Configuration, dependency injection
```

## Consequences

### Positive
- ✅ Business logic isolated from infrastructure
- ✅ Easy to test (mock adapters)
- ✅ Can swap adapters (e.g., PostgreSQL → DynamoDB)
- ✅ Clear boundaries and responsibilities
- ✅ Supports multiple interfaces (REST, gRPC, events)

### Negative
- ⚠️ More boilerplate code initially
- ⚠️ Requires team discipline to maintain boundaries
- ⚠️ May be overkill for very simple services

### Implementation Guidelines
- Domain layer has NO external dependencies
- Adapters depend on ports (interfaces), not domain
- Use dependency injection for adapters
- Write tests for domain logic without mocks
- Use mocks for adapter tests

---

**Related ADRs:**
- ADR-001: Microservices Architecture Pattern

---

## Change History

| Date | Change | Owner |
|------|--------|-------|
| 2026-02-09 | Initial | — |
