
# Legacy PBX to Microsoft Teams Phone Migration

![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4)
![Terraform](https://img.shields.io/badge/Infrastructure-Terraform-844FBA)
![Teams](https://img.shields.io/badge/Microsoft-Teams_Phone-6264A7)
![Asterisk](https://img.shields.io/badge/Legacy_PBX-Asterisk-F68B1F)
![AudioCodes](https://img.shields.io/badge/SBC-AudioCodes-005A9C)
![Status](https://img.shields.io/badge/Implementation-Validated-success)

## Executive Summary

This hands-on infrastructure project demonstrates
a staged migration from a legacy Asterisk IP-PBX
to Microsoft Teams Phone using Direct Routing
and an AudioCodes Mediant VE Session Border Controller.

The entire migration environment was implemented
in Microsoft Azure without physical telephony hardware.

The project validates bidirectional communication,
incremental user migration, parallel operation,
controlled rollback, re-cutover and final internal
cloud-only communication.

Rather than replacing the legacy infrastructure
in a single cutover, the migration was performed
incrementally to validate interoperability and
reduce migration risk.

**Project period:** December 9-12, 2026

**Author:** Manuel Erndwein

**Project type:** Independent hands-on infrastructure lab

## 1. Business Scenario

Organizations operating traditional IP-PBX systems
may need to migrate their telephony infrastructure
to Microsoft Teams Phone while maintaining
communication between existing and migrated users.

An immediate replacement introduces operational
risks, particularly when legacy systems and cloud
services must coexist during the transition.

This project addresses the following challenges:

- Maintaining communication during migration
- Integrating legacy SIP infrastructure with Teams
- Migrating users individually
- Securing signaling and media communication
- Establishing a controlled rollback procedure
- Validating the retirement of legacy infrastructure

## 2. Project Objectives

| Objective | Result |
|---|---|
| Deploy Azure infrastructure using Terraform | Completed |
| Implement a functional legacy IP-PBX | Completed |
| Deploy a Microsoft-certified SBC | Completed |
| Integrate Microsoft Teams Direct Routing | Completed |
| Establish bidirectional communication | Validated |
| Perform a staged pilot migration | Validated |
| Maintain legacy and cloud coexistence | Validated |
| Execute a controlled user rollback | Validated |
| Perform a successful re-cutover | Validated |
| Provision all users for Teams Phone | Completed |
| Validate internal cloud-only communication | Validated |

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Azure Virtual Network | Network segmentation |
| Azure Network Security Groups | Traffic filtering |
| Azure Virtual Machines | PBX and SBC hosting |
| Azure DNS | Public DNS management |
| Microsoft Entra ID | Identity management |
| Microsoft 365 | User licensing and administration |
| Microsoft Teams Phone | Target telephony platform |
| Microsoft Teams Direct Routing | SIP integration |
| AudioCodes Mediant VE | Session Border Controller |
| Asterisk 20 | Legacy IP-PBX |
| Ubuntu 24.04 LTS | PBX operating system |
| Rocky Linux 8.10 | SBC operating system |
| PJSIP | SIP endpoints and trunk configuration |
| MicroSIP | Windows SIP client |
| Linphone | iOS SIP client |
| PowerShell | Administration and automation |
| Azure CLI | Azure resource management |
| TLS and SRTP | Secure signaling and media |
| DNS-01 | Certificate domain validation |

## 4. Architecture

### Coexistence Architecture

```mermaid
flowchart LR
    subgraph LegacyClients["Legacy SIP Clients"]
        MS[MicroSIP]
        LP[Linphone]
    end

    subgraph Azure["Microsoft Azure - Germany West Central"]
        subgraph VNET["VNet - 10.50.0.0/16"]
            subgraph PBXNET["PBX Subnet - 10.50.1.0/24"]
                PBX["Asterisk PBX<br/>10.50.1.10"]
            end

            subgraph SBCNET["SBC Subnet - 10.50.2.0/24"]
                SBC["AudioCodes Mediant VE<br/>10.50.2.4"]
            end
        end

        DNS[Azure DNS]
    end

    subgraph Microsoft["Microsoft 365"]
        DR[Teams Direct Routing]
        TP[Teams Phone]
        ID[Microsoft Entra ID]
    end

    subgraph CloudClients["Migrated Users"]
        WEB[Teams Web]
        IOS[Teams iOS]
    end

    MS <-->|SIP / RTP| PBX
    LP <-->|SIP / RTP| PBX
    PBX <-->|SIP UDP 5060 / RTP| SBC
    SBC <-->|SIP TLS 5061 / SRTP| DR
    DNS -.-> SBC
    DR <--> TP
    ID -.-> TP
    TP <--> WEB
    TP <--> IOS
```

The SBC mediates signaling and media between
the legacy SIP environment and Microsoft Teams.

The architecture uses dedicated Azure subnets
and network security groups to separate
the PBX and SBC workloads.

### Infrastructure Components

| Component | Configuration |
|---|---|
| Azure Region | Germany West Central |
| Virtual Network | 10.50.0.0/16 |
| PBX Subnet | 10.50.1.0/24 |
| SBC Subnet | 10.50.2.0/24 |
| Asterisk Private IP | 10.50.1.10 |
| SBC Private IP | 10.50.2.4 |
| Asterisk VM | Standard_B2s |
| SBC VM | Standard_D2ds_v5 |
| Custom Domain | erndwein-cloud.com |
| SBC FQDN | sbc.erndwein-cloud.com |

## 5. Infrastructure as Code

Terraform was used to provision and manage:

- Azure resource group
- Virtual network
- Dedicated PBX and SBC subnets
- Network security groups
- Subnet-level NSG associations
- Asterisk public IP address
- Asterisk network interface
- Asterisk Linux virtual machine

The AudioCodes SBC was deployed manually using
the Azure Marketplace solution template.

Its subnet and subnet-level network security
group were managed using Terraform.

This separates Marketplace-managed resources
from Terraform-managed infrastructure.

The repository includes the Terraform configuration,
provider lock file and an example variable file.

Actual credentials, private SSH keys and Terraform
state files are excluded from version control.

## 6. Network Security

The implemented network security model uses
dedicated subnets, source-based traffic filtering
and explicit inbound deny rules.

| Communication | Protocol | Destination Port |
|---|---|---|
| Administrator to PBX | SSH / TCP | 22 |
| Administrator to SBC | SSH / TCP | 22 |
| Administrator to SBC | HTTPS / TCP | 443 |
| SIP Clients to PBX | SIP / UDP | 5060 |
| SIP Clients to PBX | RTP / UDP | 10000-20000 |
| PBX to SBC | SIP / UDP | 5060 |
| PBX to SBC | RTP / UDP | 6000-6099 |
| SBC to PBX | SIP / UDP | 5060 |
| SBC to PBX | RTP / UDP | 10000-20000 |
| Teams to SBC | SIP / TLS | 5061 |
| Teams to SBC | SRTP / UDP | 7000-7099 |

Management access and legacy SIP client access
were restricted to a trusted administrator
public IP address.

Microsoft Teams inbound traffic was restricted
to the configured Microsoft network ranges.

The legacy SIP and RTP connection remains
unencrypted within the implemented lab scope.

The Microsoft Teams Direct Routing connection
uses mutual TLS and SRTP.

## 7. Identity and User Model

Three fictional Entra ID users were reused
from an existing Azure governance project.

| User | Legacy Extension | Final Teams Number |
|---|---|---|
| Claudia Native | 101 | +12025550101 |
| Terry Forman | 102 | +102 |
| Ray D. Only | 103 | +103 |

All three users were provisioned with Microsoft
Teams Phone licenses and Enterprise Voice.

A verified custom domain was integrated into
Microsoft 365.

The numbers were used for internal lab
communication only.

No external telephone numbers were purchased
or ported.

## 8. Migration Strategy

The migration followed a staged approach.

```mermaid
flowchart TD
    A[Microsoft Teams Baseline]
    B[Legacy PBX Deployment]
    C[SBC and Direct Routing Integration]
    D[Pilot Migration - Claudia]
    E[Extended Coexistence - Terry]
    F[Controlled Rollback - Terry]
    G[Re-Cutover - Terry]
    H[Final Migration - Ray]
    I[Deallocate Asterisk]
    J[Deallocate SBC]
    K[Cloud-Only Validation]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I --> J --> K
```

### Migration States

| Phase | Claudia | Terry | Ray |
|---|---|---|---|
| Legacy baseline | Asterisk | Asterisk | Asterisk |
| Pilot migration | Teams | Asterisk | Asterisk |
| Extended coexistence | Teams | Teams | Asterisk |
| Rollback | Teams | Asterisk | Asterisk |
| Re-cutover | Teams | Teams | Asterisk |
| Final provisioning | Teams | Teams | Teams |

During coexistence, the Asterisk dial plan
was modified to redirect migrated extensions
through the SBC to Microsoft Teams Phone.

Calls from Microsoft Teams to the remaining
legacy extension were routed using a dedicated
voice routing policy and voice route.

## 9. Rollback Strategy

A controlled rollback was performed for Terry Forman
after his initial migration to Microsoft Teams.

The rollback included:

1. Backing up the active Asterisk dial plan.
2. Removing the assigned Teams Direct Routing number.
3. Restoring local Asterisk extension routing.
4. Registering the legacy SIP client.
5. Validating legacy call establishment and audio.
6. Checking continued reachability of the pilot user.

The Microsoft Teams license and voice routing
policy were retained.

No SBC configuration changes were required.

After successful rollback validation, Terry
was migrated again and communication through
Direct Routing was successfully re-established.

## 10. Final Architecture

```mermaid
flowchart LR
    subgraph Microsoft["Microsoft 365"]
        ID[Microsoft Entra ID]
        TP[Microsoft Teams Phone]
        ID -.-> TP
    end

    subgraph Users["Cloud Users"]
        C[Claudia Native]
        T[Terry Forman]
        R[Ray D. Only]
    end

    TP <--> C
    TP <--> T
    TP <--> R

    subgraph Legacy["Deallocated Infrastructure"]
        A[Asterisk PBX]
        S[AudioCodes SBC]
    end

    style A fill:#eeeeee,stroke:#999999,color:#555555
    style S fill:#eeeeee,stroke:#999999,color:#555555
```

After final user provisioning, the Asterisk
and AudioCodes virtual machines were
deallocated in separate controlled stages.

Internal Teams Phone calls between Terry and
Ray remained functional after both virtual
machines were deallocated.

This confirmed infrastructure independence
for the tested internal communication scenario.

Claudia was provisioned but was not included
in the final cloud-only call test.

## 11. Validation Results

| Validation Scenario | Result |
|---|---|
| Teams-to-Teams baseline communication | PASS |
| Legacy SIP endpoint registration | PASS |
| Legacy PBX call establishment | PASS |
| Legacy PBX bidirectional audio | PASS |
| Asterisk-to-SBC trunk connectivity | PASS |
| Teams Direct Routing TLS connectivity | PASS |
| SIP OPTIONS connectivity | PASS |
| Teams-to-Asterisk communication | PASS |
| Asterisk-to-Teams communication | PASS |
| Bidirectional audio across both platforms | PASS |
| Pilot migration | PASS |
| Extended coexistence | PASS |
| User rollback | PASS |
| User re-cutover | PASS |
| Final user provisioning | PASS |
| Internal Teams call without Asterisk | PASS |
| Internal Teams call without Asterisk and SBC | PASS |

Detailed test cases and individual validation
boundaries are documented in the test report.

## 12. Recorded Network Performance

The following metrics were recorded from the
Microsoft Teams Admin Center Direct Routing
dashboard on December 12, 2026.

| Metric | Recorded Value |
|---|---|
| Observation Window | 1 day |
| Latency | 17.5 ms |
| Jitter | 32.533 ms |
| Packet Loss | 0% |
| Network Effectiveness Ratio | 70% |
| Reported Call Count | 10 |
| Average Call Duration | 31.8 seconds |
| Reported Concurrent Call Capacity | 1/3 |
| TLS Connectivity | Active |
| SIP OPTIONS | Active |

The observation period included troubleshooting
and unsuccessful call attempts.

The exact contribution of individual failed calls
to the reported Network Effectiveness Ratio
was not verified.

The reported latency is not an independently
measured end-to-end voice latency.

The dashboard was captured after VM deallocation.
The displayed connectivity status represents
the reported dashboard state rather than
verified live SBC availability.

## 13. Technical Troubleshooting

The implementation encountered several
real-world infrastructure and integration issues.

| Issue | Resolution |
|---|---|
| Microsoft 365 administrative access | Dedicated Entra administrator account |
| Invalid user usage location | Configured Germany before licensing |
| Azure VM family quota restriction | Requested additional regional quota |
| Changing administrator public IP | Updated Terraform NSG source rules |
| Initial Direct Routing connectivity issues | NSG, NAT and SIP OPTIONS configuration |
| Initial cross-platform call failures | Enabled global SBC media security |
| Direct Routing number assignment conflicts | Assigned alternative internal lab numbers |

The troubleshooting process was part of the
implementation and validation workflow.

Successful call tests were performed after
the required configuration changes.

## 14. Repository Structure

```text
legacy-pbx-to-teams-phone/
|
|-- README.md
|-- .gitignore
|
|-- infrastructure/
|   |-- providers.tf
|   |-- main.tf
|   |-- variables.tf
|   |-- outputs.tf
|   |-- terraform.tfvars.example
|   `-- .terraform.lock.hcl
|
|-- configuration/
|   |-- asterisk/
|   |-- audiocodes/
|   |   `-- README.md
|   `-- teams/
|       `-- README.md
|
`-- docs/
    |-- architecture/
    |-- evidence/
    |-- migration-runbook.md
    |-- rollback-runbook.md
    `-- test-report.md
```

## 15. Technical Documentation

- [Terraform Infrastructure](infrastructure/)
- [Asterisk Configuration](configuration/asterisk/)
- [AudioCodes SBC Configuration](configuration/audiocodes/README.md)
- [Microsoft Teams Phone Configuration](configuration/teams/README.md)
- [Migration Runbook](docs/migration-runbook.md)
- [Rollback Runbook](docs/rollback-runbook.md)
- [Test Report](docs/test-report.md)
- [Architecture Documentation](docs/architecture/)
- [Implementation Evidence](docs/evidence/)

## 16. Configuration Backup and Data Protection

Original Asterisk and AudioCodes configurations
were exported and stored privately.

The AudioCodes backup includes an encrypted
configuration package containing device
certificates and private keys.

Archive integrity and password verification
were successfully completed.

A full configuration restore was not tested.

The public repository contains sanitized
configuration examples and technical documentation.

The following information is excluded:

- Private SSH keys
- SIP account passwords
- Administrative credentials
- Terraform state files
- Original configuration exports
- Private certificate keys
- Encrypted configuration backups

Selected public IP addresses were replaced with
RFC 5737 documentation addresses.

## 17. Validation Scope

This project represents an internal telephony
migration lab rather than a production deployment.

The implemented scope does not include:

- External PSTN connectivity
- Public telephone number porting
- Emergency calling
- SBC high availability
- Gateway failover validation
- Production-scale load testing
- Auto attendants and call queues

The AudioCodes evaluation license was limited
to three concurrent SBC sessions and a maximum
call duration of three minutes per call.

Internal Teams communication without the legacy
infrastructure was validated for Terry and Ray.

## 18. Skills Demonstrated

- Azure infrastructure engineering
- Infrastructure as Code with Terraform
- Network segmentation and security
- Microsoft Entra ID administration
- Microsoft 365 administration
- Microsoft Teams Phone administration
- Microsoft Teams Direct Routing
- SIP and RTP fundamentals
- Session Border Controller configuration
- TLS certificate management
- Public DNS management
- Hybrid infrastructure integration
- Structured technical troubleshooting
- Staged infrastructure migration
- Controlled rollback and re-cutover
- Technical validation and documentation

## 19. Project Outcome

The project successfully demonstrated a staged
migration from a legacy Asterisk IP-PBX to
Microsoft Teams Phone.

Bidirectional communication between both
environments was established and validated.

Individual user migration, coexistence,
rollback and re-cutover were successfully tested.

All three users were provisioned for Teams Phone.

The final internal call tests between Terry and
Ray remained functional after both legacy
virtual machines were deallocated.

The project demonstrates the practical integration
of cloud infrastructure, identity management,
network security and enterprise telephony.

## Author

**Manuel Erndwein**

IT Systems Administrator | Azure Infrastructure |
Cloud Engineering | Infrastructure as Code

GitHub:
https://github.com/erndweinmanuel-cloud
