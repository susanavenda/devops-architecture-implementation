# Build Phase — Automation Platform 2025 (Cursus Bridge)

**Based on:** [Comprehensive Technical Requirements (Notion)](https://sprinkle-stinger-24d.notion.site/Comprehensive-Technical-Requirements-Automation-Platform-2025-33cf9d0d0e754051a0fdba28ccfa2d34)  
**Architecture:** Cursus Bridge — AAP on OpenShift; Automation Mesh; Runners (Ansible, Puppet, Terraform, WSUS)

---

## Structure

```
05-build/
├── openshift/           # AAP Operator; CR; mesh config
├── playbooks/           # Silo (RHEL), Windows, Terraform
│   ├── rhel-dnf-patch.yml
│   ├── puppet-quiesce.yml
│   ├── puppet-resume.yml
│   ├── qualys-validate.yml
│   └── windows-wsus-patch.yml
├── installer/           # Standalone installer reference
├── terraform/           # Optional: PostgreSQL, Redis
└── dora-export/
```

---

## Cursus Bridge Implementation

| Cursus Component | AAP Implementation |
|------------------|-------------------|
| Scheduler (SCHED-01) | AAP job schedules |
| Workflow Engine (SCHED-02) | AAP workflow templates |
| Compliance Gate | AAP approval nodes |
| Runners | Ansible, Puppet API, Terraform, WSUS |

---

## Installation Steps

1. **Install AAP Operator** on OpenShift
2. **Create AAP CR** (Controller, Hub)
3. **Deploy mesh nodes** per region (Americas, EMEA, APAC)
4. **Configure integrations:** ServiceNow, CyberArk, Qualys, ELK, Dynatrace
5. **Create workflows:** BASE-006 (RHEL Silo), Windows lifecycle
6. **Create job templates** from playbooks/

---

## Integration Map

- **Northbound:** ServiceNow (inventory, change), SharePoint (SPEX)
- **Secrets:** CyberArk credential lookup
- **Southbound:** Qualys, vSphere, AWS/Azure/GCP
- **Telemetry:** ELK, Dynatrace
- **Artifacts:** Private Automation Hub; JFrog Artifactory (optional)

---

**Related:** [01-ingest](../../01-ingest/) | [02-design](../../02-design/) | [04-license](../../04-license/)
