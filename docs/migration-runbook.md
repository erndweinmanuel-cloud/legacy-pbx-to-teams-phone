
# Migration Runbook

## 1. Purpose

This runbook documents the staged migration from
a legacy Asterisk IP-PBX to Microsoft Teams Phone
using an AudioCodes Mediant VE SBC.

It reflects the implementation performed between
December 9 and December 12, 2026.

The migration was conducted in an independent
Microsoft Azure lab environment.

## 2. Migration Principles

- Establish a functional baseline before integration.
- Validate interoperability before migrating users.
- Migrate users individually.
- Maintain communication during coexistence.
- Preserve configuration backups before changes.
- Validate rollback before final migration.
- Verify infrastructure independence before retirement.

## 3. Prerequisites

### Microsoft 365

- Microsoft Entra ID tenant
- Dedicated administrator account
- Administrator MFA
- Microsoft Teams Phone trial licenses
- Three fictional lab users
- Germany configured as user usage location
- Verified custom domain

### Microsoft Azure

- Active Azure subscription
- Azure CLI authentication
- Terraform installed
- AzureRM provider initialized
- Required regional VM quota
- SSH key pair
- Trusted administrator public IP address

### Telephony Components

- Asterisk IP-PBX
- AudioCodes Mediant VE SBC
- AudioCodes evaluation license
- Microsoft Teams Web client
- Microsoft Teams iOS client
- MicroSIP Windows client
- Linphone iOS client

## 4. Phase 1 - Microsoft Teams Baseline

### Implementation

1. Create a dedicated cloud administrator account.
2. Configure administrator MFA.
3. Activate the Microsoft Teams Phone trial.
4. Configure user usage locations.
5. Assign licenses to all three lab users.
6. Enable Enterprise Voice.
7. Sign in to Teams using separate user accounts.
8. Establish an internal Teams call.

### Validation Gate

- Teams authentication successful.
- Incoming and outgoing calls functional.
- Bidirectional audio confirmed.
- Call history available.

### Recorded Result

PASS

Internal Teams communication between Ray and
Claudia was successfully validated before
legacy PBX integration.

## 5. Phase 2 - Azure Infrastructure Deployment

### Terraform Deployment

Navigate to the infrastructure directory.

```powershell
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)

terraform init
terraform fmt
terraform validate
terraform plan -out="deployment.tfplan"
terraform apply "deployment.tfplan"
```

The required variable values are provided
through a local terraform.tfvars file.

### Infrastructure Components

| Component | Configuration |
|---|---|
| Region | Germany West Central |
| Resource Group | rg-pbx-migration-lab |
| Virtual Network | 10.50.0.0/16 |
| PBX Subnet | 10.50.1.0/24 |
| PBX Private IP | 10.50.1.10 |
| PBX VM | Standard_B2s |
| Operating System | Ubuntu 24.04 LTS |

### Validation Gate

- Terraform validation successful.
- Terraform deployment successful.
- Azure resources provisioned.
- SSH authentication successful.

### Recorded Result

PASS

## 6. Phase 3 - Legacy PBX Deployment

### Asterisk Installation

```bash
sudo apt update
sudo apt install asterisk -y
sudo systemctl enable --now asterisk
```

### Service Verification

```bash
sudo systemctl status asterisk
sudo asterisk -rx "core show version"
```

### Legacy Extension Plan

| Extension | User |
|---|---|
| 101 | Claudia Native |
| 102 | Terry Forman |
| 103 | Ray D. Only |

Configure PJSIP endpoints, authentication,
address-of-record objects and the internal
Asterisk dial plan.

The implemented configuration examples are
available in:

[Legacy Asterisk Configuration](../configuration/asterisk/)

### Validation Commands

```bash
sudo asterisk -rx "pjsip show transports"
sudo asterisk -rx "pjsip show endpoints"
sudo asterisk -rx "pjsip show contacts"
sudo asterisk -rx "dialplan show internal"
sudo asterisk -rx "core show channels"
```

### Validation Gate

- Asterisk service running.
- SIP transport available.
- All three extensions configured.
- Individual SIP registrations verified.
- Legacy call establishment successful.
- Bidirectional audio confirmed.

### Recorded Result

PASS

All three SIP accounts were tested using
two physical client devices.

Simultaneous registration of all three
clients was not required for the lab.

## 7. Phase 4 - DNS and Custom Domain

### Implementation

1. Register the custom domain externally.
2. Create the public Azure DNS zone.
3. Delegate authoritative name servers to Azure DNS.
4. Create the Microsoft 365 verification TXT record.
5. Verify the domain in Microsoft 365.
6. Update the three user principal names.
7. Create the SBC public DNS A record.

### DNS Validation

```powershell
Resolve-DnsName -Name erndwein-cloud.com -Type NS -Server 1.1.1.1

Resolve-DnsName -Name sbc.erndwein-cloud.com -Type A -Server 1.1.1.1
```

### Validation Gate

- Azure DNS delegation functional.
- Microsoft 365 domain verification successful.
- SBC FQDN publicly resolvable.

### Recorded Result

PASS

## 8. Phase 5 - SBC Deployment

Deploy AudioCodes Mediant VE using the
Azure Marketplace solution template.

### Deployment Parameters

| Component | Configuration |
|---|---|
| Resource Group | rg-sbc-migration-lab |
| Virtual Network | vnet-pbx-migration-lab |
| Subnet | snet-sbc |
| Subnet CIDR | 10.50.2.0/24 |
| SBC Private IP | 10.50.2.4 |
| VM Size | Standard_D2ds_v5 |
| License | Evaluation |

The SBC subnet and subnet-level NSG were
managed using Terraform.

The SBC virtual machine and its associated
Marketplace resources were deployed manually.

### Validation Gate

- SBC deployment successful.
- Administrative access functional.
- Evaluation license verified.
- SBC software version verified.
- Network security rules applied.

### Recorded Result

PASS

An initial regional VM family quota restriction
was resolved before successful deployment.

## 9. Phase 6 - SBC Configuration

Configure the following SBC components:

1. Dedicated TLS context.
2. Certificate and private key.
3. Legacy and Teams SIP interfaces.
4. Separate media realms.
5. IP profiles.
6. Proxy sets and proxy endpoints.
7. IP groups.
8. Bidirectional SIP routing.
9. Public NAT translation.
10. SIP OPTIONS termination.
11. Global media security.

### Communication Parameters

| Connection | Signaling | Media |
|---|---|---|
| Asterisk to SBC | SIP UDP 5060 | RTP |
| SBC to Teams | SIP TLS 5061 | SRTP |

The complete implemented SBC configuration
is documented separately.

[AudioCodes SBC Configuration](../configuration/audiocodes/README.md)

### Validation Gate

- Certificate identity matches SBC FQDN.
- Asterisk proxy connectivity established.
- Microsoft Teams proxy connectivity established.
- Required network paths available.

### Recorded Result

PASS

## 10. Phase 7 - Asterisk Trunk Integration

Configure a dedicated PJSIP trunk between
Asterisk and the AudioCodes SBC.

### Trunk Parameters

| Parameter | Value |
|---|---|
| Trunk Name | sbc-trunk |
| SBC Address | 10.50.2.4 |
| SIP Port | 5060 |
| Transport | UDP |
| Incoming Context | from-sbc |

The incoming dial plan routes calls received
from the SBC to legacy extension 103.

### Validation

```bash
sudo asterisk -rx "pjsip show contacts"
sudo asterisk -rx "pjsip show endpoint sbc-trunk"
sudo asterisk -rx "dialplan show from-sbc"
```

### Validation Gate

- SBC trunk available.
- SIP OPTIONS responses received.
- Incoming routing context configured.

### Recorded Result

PASS

## 11. Phase 8 - Teams Direct Routing

Register the SBC in the Microsoft Teams
Admin Center.

### Gateway Configuration

| Parameter | Value |
|---|---|
| FQDN | sbc.erndwein-cloud.com |
| SIP Signaling Port | 5061 |
| Send SIP Options | Enabled |
| Concurrent Call Capacity | 3 |
| Media Bypass | Disabled |

### Voice Routing Configuration

| Component | Name |
|---|---|
| PSTN Usage | Legacy-PBX-Usage |
| Voice Route | Legacy-PBX-Route |
| Voice Routing Policy | Legacy-PBX-Policy |

Configure the voice route to match:

```text
^\+12025550103$
```

Associate the voice route with the SBC and
the dedicated PSTN usage record.

Assign the voice routing policy to the
migration users as required.

### Validation Gate

- TLS connectivity active.
- SIP OPTIONS active.
- Voice route configured.
- Voice routing policy assigned.

### Recorded Result

PASS

Initial connectivity issues were resolved
through network security verification,
NAT translation and SIP OPTIONS configuration.

## 12. Phase 9 - Pilot Migration

### Pilot User

Claudia Native, legacy extension 101.

### Pre-Migration Actions

- Verify legacy PBX availability.
- Verify SBC connectivity.
- Verify Teams Phone provisioning.
- Back up the current Asterisk dial plan.

### Implementation

1. Assign Direct Routing number +12025550101.
2. Assign Legacy-PBX-Policy.
3. Redirect Asterisk extension 101 through the SBC.
4. Reload the Asterisk dial plan.
5. Test Teams-to-Asterisk communication.
6. Test Asterisk-to-Teams communication.
7. Verify bidirectional audio.

### Migration State

| User | Active Platform |
|---|---|
| Claudia Native | Teams Phone |
| Terry Forman | Asterisk |
| Ray D. Only | Asterisk |

### Validation Gate

- Pilot user reachable from legacy PBX.
- Legacy user reachable from Teams.
- Bidirectional audio functional.

### Recorded Result

PASS

Initial cross-platform call failures were
resolved after enabling global SBC media
security.

## 13. Phase 10 - Extended Coexistence

### Second Migration User

Terry Forman, legacy extension 102.

### Implementation

1. Assign Direct Routing number +102.
2. Assign Legacy-PBX-Policy.
3. Redirect Asterisk extension 102 through the SBC.
4. Reload the Asterisk dial plan.
5. Test calls from Ray to Terry.
6. Test calls from Terry to Ray.
7. Verify bidirectional audio.

### Migration State

| User | Active Platform |
|---|---|
| Claudia Native | Teams Phone |
| Terry Forman | Teams Phone |
| Ray D. Only | Asterisk |

### Validation Gate

- Second migrated user reachable.
- Remaining legacy user reachable.
- Communication functional in both directions.

### Recorded Result

PASS

## 14. Phase 11 - Controlled Rollback

A controlled rollback was performed for Terry
before proceeding with the final migration.

### Implementation

1. Back up the coexistence dial plan.
2. Remove Terry's Direct Routing number.
3. Verify Enterprise Voice deactivation.
4. Restore local routing for extension 102.
5. Reload the Asterisk dial plan.
6. Register Terry's legacy SIP client.
7. Validate calls between Ray and Terry.
8. Verify continued call establishment to Claudia.

The Teams license and voice routing policy
were retained.

No SBC configuration changes were required.

### Migration State

| User | Active Platform |
|---|---|
| Claudia Native | Teams Phone |
| Terry Forman | Asterisk |
| Ray D. Only | Asterisk |

### Recorded Result

PASS

Legacy communication was successfully restored.

Claudia remained reachable in Teams.
Bidirectional audio was not explicitly recorded
for that individual regression call.

Detailed rollback instructions are documented
in the separate rollback runbook.

## 15. Phase 12 - Re-Cutover

### Implementation

1. Reassign Terry's Direct Routing number +102.
2. Restore the backed-up coexistence dial plan.
3. Reload the Asterisk dial plan.
4. Validate communication from Ray to Terry.
5. Verify bidirectional audio.

### Recorded Result

PASS

The second migration of Terry was successfully
completed without SBC configuration changes.

## 16. Phase 13 - Final User Migration

### Final Migration User

Ray D. Only, legacy extension 103.

### Implementation

1. Assign Direct Routing number +103.
2. Assign Legacy-PBX-Policy.
3. Sign in to Microsoft Teams as Ray.
4. Establish an internal Teams call from Terry.
5. Validate call establishment and audio.

### Final User State

| User | Teams Number | Enterprise Voice |
|---|---|---|
| Claudia Native | +12025550101 | On |
| Terry Forman | +102 | On |
| Ray D. Only | +103 | On |

### Recorded Result

PASS

Dialing +103 was successful.

Dialing 103 without the leading plus sign
was unsuccessful in the tested configuration.

No custom normalization rule was implemented.

The last active Asterisk dial plan retained
Ray's local extension because the legacy
PBX was subsequently retired.

## 17. Phase 14 - Infrastructure Independence

### Stage 1 - Deallocate Asterisk

```powershell
az vm deallocate `
    -g rg-pbx-migration-lab `
    -n vm-pbx-migration-lab
```

Validate internal Teams communication between
Terry and Ray while the SBC remains running.

Result: PASS

### Stage 2 - Deallocate AudioCodes SBC

```powershell
az vm deallocate `
    -g rg-sbc-migration-lab `
    -n vm-sbc-migration-lab
```

Repeat the internal Teams call between
Terry and Ray.

Result: PASS

### Final Validation Gate

- Asterisk VM deallocated.
- AudioCodes SBC VM deallocated.
- Internal Teams call establishment successful.
- Bidirectional audio functional.

### Recorded Result

PASS

The tested internal Teams communication
scenario no longer required either legacy VM.

Claudia was not included in the final
cloud-only call test.

## 18. Phase 15 - Configuration Preservation

Both virtual machines were temporarily restarted
individually after the migration tests to export
their configurations.

### Asterisk

- Exported original configuration files.
- Preserved intermediate dial plan backups.
- Verified archive contents.
- Created sanitized configuration examples.

### AudioCodes

- Exported original INI configuration.
- Exported original CLI configuration.
- Created encrypted configuration package.
- Included device certificates and private keys.
- Verified encrypted archive integrity.

Original exports and sensitive information
were stored outside version-controlled content.

A full configuration restore was not tested.

Both virtual machines were deallocated again
after configuration preservation.

## 19. Post-Migration Verification

Verify the final Microsoft Teams configuration:

- All three users provisioned.
- Phone System enabled.
- Enterprise Voice enabled.
- Voice routing policy directly assigned.
- Voice route and PSTN usage documented.
- Direct Routing gateway settings documented.
- Recorded network performance preserved.

### Recorded Network Metrics

| Metric | Value |
|---|---|
| Latency | 17.5 ms |
| Jitter | 32.533 ms |
| Packet Loss | 0% |
| Network Effectiveness Ratio | 70% |
| Reported Call Count | 10 |

These values were captured from the Teams
Admin Center Direct Routing dashboard.

The dashboard included the troubleshooting
and call testing observation period.

The displayed connectivity status was not
a live availability verification after
VM deallocation.

## 20. Migration Completion Criteria

| Criterion | Result |
|---|---|
| Functional legacy PBX baseline | PASS |
| Functional Teams baseline | PASS |
| Direct Routing integration | PASS |
| Bidirectional interoperability | PASS |
| Pilot migration | PASS |
| Extended coexistence | PASS |
| Controlled rollback | PASS |
| Successful re-cutover | PASS |
| Final user provisioning | PASS |
| Internal infrastructure independence | PASS |
| Configuration preservation | PASS |

## 21. Validation Boundaries

This runbook documents the actual lab migration.

External PSTN connectivity, emergency calling,
number porting, production-scale load testing
and SBC high availability were not validated.

The migration completion criteria apply to
the implemented internal telephony scenario.

The AudioCodes evaluation license imposed
a three-session concurrency limit and a
three-minute maximum call duration.

## 22. Final Status

Migration implementation: Completed

Internal telephony validation: Passed

Legacy infrastructure: Deallocated

Configuration backups: Preserved

Technical documentation: Preserved
