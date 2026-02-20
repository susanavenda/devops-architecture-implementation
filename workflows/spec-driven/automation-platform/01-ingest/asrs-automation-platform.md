# Architecturally Significant Requirements (ASRs)
## Extracted from: Comprehensive Technical Requirements — Automation Platform 2025

**Source:** [Notion — Comprehensive Technical Requirements](https://sprinkle-stinger-24d.notion.site/Comprehensive-Technical-Requirements-Automation-Platform-2025-33cf9d0d0e754051a0fdba28ccfa2d34)  
**Date:** 2026-02-11  
**Status:** Ready for Design Phase

---

## 1. Core Functional ASRs (The Grid)

### F-ASR-001: Scheduler (SCHED-01)
- **Requirement:** Advanced scheduling; maintenance windows; cron-based tasks; priority queuing
- **Architectural Impact:** Scheduler component in Cursus layer; AAP Controller or dedicated
- **Priority:** Critical

### F-ASR-002: Workflow Engine (SCHED-02)
- **Requirement:** Multi-step workflow orchestration; state machine; compliance gates
- **Architectural Impact:** Workflow engine; workflow templates; gate validation
- **Priority:** Critical

### F-ASR-003: Compliance Gate
- **Requirement:** Validation before/after execution; DORA, security checks
- **Architectural Impact:** Gate step in workflows; approval/reject logic
- **Priority:** High

### F-ASR-004: Automation Runners
- **Requirement:** Ansible (ad-hoc, patching), Puppet (desired state, drift), Terraform (provisioning), WSUS (Windows patching)
- **Architectural Impact:** Execution layer; adapters per runner; Silo for Puppet/Ansible coexistence
- **Priority:** Critical

### F-ASR-005: Silo Protocol (RHEL/Puppet)
- **Requirement:** Quiesce → Auth → Execute → Validate → Resume; no concurrent Puppet/Ansible
- **Architectural Impact:** Mandatory workflow sequence; Puppet disable/enable; CyberArk JIT; Ansible execution
- **Priority:** Critical

### F-ASR-006: RHEL Lifecycle (BASE-006)
- **Requirement:** End-to-end RHEL lifecycle workflow; snapshots, patches, validation
- **Architectural Impact:** Workflow template; vSphere/cloud snapshot integration
- **Priority:** Critical

### F-ASR-007: Windows Lifecycle
- **Requirement:** Windows patching via WSUS; WinRM
- **Architectural Impact:** WSUS integration; Windows inventory
- **Priority:** High

---

## 2. Integration ASRs

### I-ASR-001: ServiceNow
- **Requirement:** CMDB; Change/Incident; asset inventory; change linkage
- **Architectural Impact:** Northbound API; inventory source; workflow approval
- **Priority:** Critical

### I-ASR-002: SharePoint (SPEX)
- **Requirement:** Config data; bulk Excel/CSV ingestion
- **Architectural Impact:** Northbound; data ingestion pipeline
- **Priority:** High

### I-ASR-003: CyberArk / HashiCorp Vault
- **Requirement:** Secret management; JIT credential retrieval; no stored secrets
- **Architectural Impact:** Credential lookup; per-execution credentials
- **Priority:** Critical

### I-ASR-004: Active Directory / LDAP
- **Requirement:** Identity; RBAC
- **Architectural Impact:** Auth provider; user/group sync
- **Priority:** High

### I-ASR-005: Qualys
- **Requirement:** Vulnerability scanning; scan-triggered remediation workflows
- **Architectural Impact:** Southbound; workflow trigger; validation step
- **Priority:** Critical

### I-ASR-006: ELK Stack
- **Requirement:** Log streaming; centralized logging
- **Architectural Impact:** Telemetry; log export
- **Priority:** High

### I-ASR-007: Dynatrace
- **Requirement:** Telemetry; APM; metrics
- **Architectural Impact:** Metrics export; monitoring
- **Priority:** High

### I-ASR-008: Evertrust Horizon
- **Requirement:** Certificate lifecycle management
- **Architectural Impact:** Southbound; cert operations in workflows
- **Priority:** Medium

### I-ASR-009: VMware vSphere
- **Requirement:** VM inventory; snapshots; compute
- **Architectural Impact:** Inventory plugin; snapshot API; provisioning
- **Priority:** Critical

### I-ASR-010: Azure / AWS / GCP
- **Requirement:** Cloud inventory; modules; multi-cloud
- **Architectural Impact:** Inventory plugins; Terraform providers; Ansible modules
- **Priority:** Critical

### I-ASR-011: JFrog Artifactory
- **Requirement:** Artifact storage; execution environments; collections
- **Architectural Impact:** Content source; private Automation Hub or Artifactory
- **Priority:** Medium

---

## 3. Infrastructure & Scalability ASRs

### NF-ASR-001: OpenShift Deployment
- **Requirement:** AAP on Red Hat OpenShift; Operator-based
- **Architectural Impact:** AAP Operator; CR; pods
- **Priority:** Critical

### NF-ASR-002: Automation Mesh
- **Requirement:** Distributed execution; 20K targets; multi-continent
- **Architectural Impact:** Control, hop, execution nodes per region
- **Priority:** Critical

### NF-ASR-003: Scale & Performance
- **Requirement:** 5,000+ forks; 99.9% uptime; UI/API < 200ms
- **Architectural Impact:** Mesh scaling; HA; caching
- **Priority:** Critical

---

## 4. Compliance ASRs (DORA 2025)

### C-ASR-001: Exit Strategy
- **Requirement:** Logic in YAML/JSON; exportable; no vendor lock-in
- **Priority:** Critical

### C-ASR-002: Audit Trail
- **Requirement:** Execution UUID traceable to ServiceNow Change ID
- **Priority:** Critical

### C-ASR-003: Operational Resilience
- **Requirement:** HA; DR; multi-region
- **Priority:** Critical

---

## 5. Cursus Bridge — Architecture Summary

| Layer | Components |
|-------|------------|
| **Cursus (Brain)** | Scheduler, Workflow Engine, Compliance Gate |
| **Execution (Muscle)** | Puppet, Ansible, Terraform, WSUS |
| **Northbound** | ServiceNow, SharePoint |
| **Southbound** | SSH (RHEL), WinRM (Windows) |
| **Secrets** | CyberArk |
| **Telemetry** | Qualys, ELK, Dynatrace |

---

**Next Steps:** Proceed to Design Phase (HLD — Cursus Bridge on AAP/OpenShift)
