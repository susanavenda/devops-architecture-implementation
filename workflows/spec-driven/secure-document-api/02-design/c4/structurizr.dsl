workspace "Secure Document Management API" "C4 model for HLD. Generate diagrams with: bash scripts/generate-c4-diagrams.sh" {

    model {
        user = person "User" "End user"
        web = softwareSystem "Web Application" "Web client"
        mobile = softwareSystem "Mobile App" "Mobile client"
        apiClient = softwareSystem "API Clients" "External API consumers"

        docApi = softwareSystem "Secure Document Management API" "Document storage, retrieval, management" {
            auth = container "Identity & Access Service" "JWT, RBAC, OAuth2" "Java/Spring"
            upload = container "Document Upload Service" "Validation, virus scan" "Node.js/Java"
            storage = container "Document Storage Service" "S3, versioning" "Node.js/Java"
            search = container "Search Service" "Metadata, full-text" "Java"
            audit = container "Audit Service" "Event logging, compliance" "Java"

            authDb = container "Auth Database" "User, role data" "PostgreSQL"
            metaDb = container "Metadata Database" "Document metadata" "PostgreSQL"
            searchIdx = container "Search Index" "Full-text search" "OpenSearch"
            objectStore = container "Object Storage" "Binary storage" "S3"
            cache = container "Cache" "Session, rate limit" "Redis"

            auth -> authDb "Reads/writes"
            auth -> cache "Caches sessions"
            upload -> objectStore "Stores files"
            upload -> audit "Logs events"
            storage -> objectStore "Manages"
            storage -> metaDb "Reads/writes"
            storage -> audit "Logs"
            search -> searchIdx "Queries"
            search -> metaDb "Reads"
            search -> audit "Logs"
        }

        user -> web "Uses"
        user -> mobile "Uses"
        web -> docApi "Uses"
        mobile -> docApi "Uses"
        apiClient -> docApi "Uses"
    }

    views {
        systemContext docApi "SystemContext" "System context diagram" {
            include *
            autoLayout
        }
        container docApi "Containers" "Container diagram" {
            include *
            autoLayout
        }
    }
}
