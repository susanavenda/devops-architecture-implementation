workspace "Automation Platform 2025" "C4 model for Cursus Bridge. Matches hld-automation-platform.md" {

    model {
        operator = person "Operations Engineer" "Runs jobs, manages workflows"
        admin = person "Platform Admin" "Configures platform, integrations"

        automationPlatform = softwareSystem "Automation Platform 2025" "Cursus Bridge: scheduler, workflow engine, compliance gate; AAP on OpenShift" {
            cursus = container "Cursus Layer" "Scheduler, Workflow Engine, Compliance Gate" "AAP Controller"
            hub = container "Automation Hub" "Collections, execution environments" "Private Automation Hub"
            mesh = container "Automation Mesh" "Control, hop, execution nodes per region" "Receptor"
            postgres = container "PostgreSQL" "Controller database" "PostgreSQL"

            cursus -> hub "Uses"
            cursus -> mesh "Delegates jobs"
            cursus -> postgres "Reads/writes"
        }

        serviceNow = softwareSystem "ServiceNow" "ITSM, CMDB, Change/Incident"
        sharepoint = softwareSystem "SharePoint" "SPEX, config data"
        cyberArk = softwareSystem "CyberArk" "Secret management, JIT"
        qualys = softwareSystem "Qualys" "Vulnerability scanning"
        elk = softwareSystem "ELK Stack" "Log streaming"
        dynatrace = softwareSystem "Dynatrace" "Telemetry, APM"
        puppet = softwareSystem "Puppet" "Desired state, drift"
        vsphere = softwareSystem "VMware vSphere" "VM inventory, snapshots"
        cloud = softwareSystem "AWS/Azure/GCP" "Cloud inventory, provisioning"
        targets = softwareSystem "Target Hosts (20K)" "RHEL, Windows"

        operator -> automationPlatform "Uses"
        admin -> automationPlatform "Manages"

        automationPlatform -> serviceNow "Northbound; inventory, change"
        automationPlatform -> sharepoint "Northbound; SPEX config"
        automationPlatform -> cyberArk "Credential lookup"
        automationPlatform -> qualys "Southbound; vuln scan"
        automationPlatform -> elk "Telemetry"
        automationPlatform -> dynatrace "Telemetry"
        automationPlatform -> puppet "Southbound; quiesce, resume"
        automationPlatform -> vsphere "Inventory, provisioning"
        automationPlatform -> cloud "Inventory, provisioning"
        automationPlatform -> targets "Executes playbooks"
    }

    views {
        systemContext automationPlatform "SystemContext" "Automation Platform 2025 — system context" {
            include *
            autoLayout
        }
        container automationPlatform "Containers" "Automation Platform 2025 — containers" {
            include *
            autoLayout
        }
    }
}
