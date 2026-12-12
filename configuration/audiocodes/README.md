
# AudioCodes Mediant VE SBC Configuration

## 1. Overview

The AudioCodes Mediant VE Session Border Controller (SBC)
provides interoperability between the legacy Asterisk PBX
and Microsoft Teams Phone through Direct Routing.

The SBC enables bidirectional communication during the
migration and coexistence phases.

This document describes the configuration implemented
and tested in the migration lab on December 12, 2026.

## 2. Deployment

| Parameter | Value |
|---|---|
| Product | AudioCodes Mediant VE SBC |
| Software Version | 7.40A.604.081 |
| Operating System | Rocky Linux 8.10 |
| Deployment Platform | Microsoft Azure |
| Azure Region | Germany West Central |
| VM Size | Standard_D2ds_v5 |
| CPU | 2 vCPU |
| Memory | 8 GB |
| Resource Group | rg-sbc-migration-lab |
| Virtual Network | vnet-pbx-migration-lab |
| Subnet | snet-sbc |
| Subnet CIDR | 10.50.2.0/24 |
| Private IP | 10.50.2.4 |
| Public IP | 203.0.113.30 (sanitized) |
| FQDN | sbc.erndwein-cloud.com |
| License | Evaluation |
| Concurrent SBC Sessions | 3 |
| Evaluation Call Duration | 3 minutes |

The SBC was deployed manually using the Azure Marketplace.
The virtual network, subnet and subnet-level network
security group were provisioned using Terraform.

## 3. Communication Architecture

```mermaid
flowchart LR
    A[Asterisk PBX] <-->|SIP UDP 5060| B[AudioCodes SBC]
    B <-->|SIP TLS 5061| C[Microsoft Teams Phone]
    A <-->|RTP| B
    B <-->|SRTP| C
```

The SBC separates the legacy SIP environment from the
Microsoft Teams Direct Routing environment.

Signaling and media are mediated by the SBC.

## 4. SIP Interfaces

| Parameter | Legacy PBX | Microsoft Teams |
|---|---|---|
| Interface Name | SIP-Asterisk | SIP-Teams |
| Network Interface | eth0 | eth0 |
| Application | SBC | SBC |
| UDP Port | 5060 | Disabled |
| TCP Port | Disabled | Disabled |
| TLS Port | Disabled | 5061 |
| SRD | DefaultSRD | DefaultSRD |
| TLS Context | default | Teams-Direct-Routing |
| Mutual TLS | Disabled | Enabled |
| TCP Keepalive | Disabled | Enabled |
| Media Realm | Media-Asterisk | Media-Teams |
| Direct Media | Disabled | Disabled |

## 5. Media Realms

| Parameter | Media-Asterisk | Media-Teams |
|---|---|---|
| Network Interface | eth0 | eth0 |
| Start Port | 6000 | 7000 |
| End Port | 6099 | 7099 |
| Media Session Legs | 25 | 25 |
| Default Realm | Yes | No |

Separate media port ranges were configured for both
communication environments.

The configured media realm capacity is independent of
the evaluation license session limit.

## 6. IP Profiles

| Parameter | Profile-Asterisk | Profile-Teams |
|---|---|---|
| Media Security | Not Secured | Secured |
| Media Transport | RTP | SRTP |
| Media Mediation | RTP Mediation | RTP Mediation |
| Media DSCP | 46 | 46 |
| Signaling DSCP | 24 | 24 |
| Minimum Jitter Buffer Delay | 10 ms | 10 ms |

Global media security was enabled on the SBC.

```ini
ENABLEMEDIASECURITY = 1
```

The legacy PBX uses unencrypted RTP within the lab.
The Microsoft Teams connection uses encrypted SRTP.

## 7. Proxy Sets

| Parameter | Proxy-Asterisk | Proxy-Teams |
|---|---|---|
| SIP Interface | SIP-Asterisk | SIP-Teams |
| SIP OPTIONS Keepalive | Enabled | Enabled |
| Keepalive Interval | 60 seconds | 60 seconds |
| Transport | UDP | TLS |
| TLS Context | Not applicable | Teams-Direct-Routing |
| Peer Hostname Verification | Not applicable | Server and Client |
| Connection Reuse | - | Enabled |

### Proxy Endpoints

| Proxy Set | Destination | Port | Transport |
|---|---|---|---|
| Proxy-Asterisk | 10.50.1.10 | 5060 | UDP |
| Proxy-Teams | sip.pstnhub.microsoft.com | 5061 | TLS |
| Proxy-Teams | sip2.pstnhub.microsoft.com | 5061 | TLS |
| Proxy-Teams | sip3.pstnhub.microsoft.com | 5061 | TLS |

All three Microsoft Teams Direct Routing endpoints
were configured.

Endpoint failover was not tested.

## 8. IP Groups

| Parameter | IPG-Asterisk | IPG-Teams |
|---|---|---|
| Type | Server | Server |
| Proxy Set | Proxy-Asterisk | Proxy-Teams |
| IP Profile | Profile-Asterisk | Profile-Teams |
| Media Realm | Media-Asterisk | Media-Teams |
| Classify by Proxy Set | Enabled | Enabled |
| Validate Source IP | Enabled | Enabled |
| Teams Direct Routing Mode | Disabled | Enabled |

Additional Microsoft Teams IP Group settings:

| Parameter | Value |
|---|---|
| SIP Group Name | sip.pstnhub.microsoft.com |
| SIP Source Host Name | sbc.erndwein-cloud.com |
| Contact Name | sbc.erndwein-cloud.com |

## 9. IP-to-IP Routing

| Index | Rule | Source | SIP Method | Destination |
|---|---|---|---|---|
| 0 | Asterisk-to-Teams | IPG-Asterisk | INVITE | IPG-Teams |
| 1 | Teams-to-Asterisk | IPG-Teams | INVITE | IPG-Asterisk |
| 2 | Terminate-OPTIONS | Any | OPTIONS | Internal |

All three rules use the Default_SBCRoutingPolicy.

The first two rules enable bidirectional call routing
between Asterisk and Microsoft Teams.

The third rule terminates incoming SIP OPTIONS requests
locally using the following internal action:

```text
reply(response='200')
```

## 10. NAT Translation

The SBC uses a private Azure network interface and an
associated public IP address.

NAT translation was configured for the Microsoft Teams
signaling and media interfaces.

| Interface | Public IP | Source Ports | Target Ports |
|---|---|---|---|
| eth0 | 203.0.113.30 | 5061 | 5061 |
| eth0 | 203.0.113.30 | 7000-7099 | 7000-7099 |

The original public IP address has been replaced with
an RFC 5737 documentation address.

## 11. TLS and Certificates

A dedicated TLS context was configured for Microsoft
Teams Direct Routing.

| Parameter | Value |
|---|---|
| TLS Context | Teams-Direct-Routing |
| TLS Version | TLS 1.2 |
| Server Cipher String | DEFAULT |
| Client Cipher String | DEFAULT |
| Strict Certificate Validation | Enabled |
| TLS Renegotiation | Enabled |
| Default CA Bundle | Enabled |
| DH Key Size | 2048 |
| Security Level | 1 |
| OCSP | Disabled |
| Mutual TLS | Enabled on SIP-Teams |

The SBC certificate uses the following identity:

- Common Name: sbc.erndwein-cloud.com
- Subject Alternative Name: sbc.erndwein-cloud.com
- Key Algorithm: RSA 2048
- Signature Algorithm requested in CSR: SHA-256

The private key was generated directly on the SBC.
Certificate issuance used DNS-based domain validation.

The public DNS zone was hosted in Azure DNS.

Private keys, certificate backups and credentials
are not included in this repository.

## 12. Azure Network Security

The SBC subnet was protected by a Terraform-managed
Azure Network Security Group.

| Source | Protocol | Destination Port | Purpose |
|---|---|---|---|
| Trusted administrator IP | TCP | 22, 443 | Management |
| Asterisk 10.50.1.10/32 | UDP | 5060 | SIP signaling |
| Asterisk 10.50.1.10/32 | UDP | 6000-6099 | RTP media |
| Microsoft 52.112.0.0/14 | TCP | 5061 | SIP over TLS |
| Microsoft 52.120.0.0/14 | TCP | 5061 | SIP over TLS |
| Microsoft 52.112.0.0/14 | UDP | 7000-7099 | SRTP media |
| Microsoft 52.120.0.0/14 | UDP | 7000-7099 | SRTP media |

An explicit deny-all inbound rule was configured
after the required allow rules.

The Marketplace-generated NIC-level NSG was retained.
Inbound traffic was subject to both NSGs.

## 13. Troubleshooting

During implementation, the Microsoft Teams Admin Center
initially reported inactive TLS connectivity and a SIP
OPTIONS warning.

The troubleshooting process included:

1. Verification of Azure NSG rules.
2. Configuration of public NAT translation.
3. Configuration of local SIP OPTIONS termination.
4. Verification of TLS and SIP OPTIONS status.
5. Activation of global SBC media security.
6. Bidirectional call testing.

After these configuration changes, TLS connectivity
and SIP OPTIONS were reported as active.

Successful bidirectional calls confirmed functional
interoperability between both telephony environments.

## 14. Validation Results

| Test | Result |
|---|---|
| Asterisk SIP trunk connectivity | PASS |
| Microsoft Teams TLS connectivity | PASS |
| Microsoft Teams SIP OPTIONS | PASS |
| Teams-to-Asterisk call | PASS |
| Asterisk-to-Teams call | PASS |
| Bidirectional audio | PASS |
| Pilot migration | PASS |
| Parallel operation | PASS |
| User rollback | PASS |
| User re-cutover | PASS |
| Teams call with SBC deallocated | PASS |

The lab validated internal telephony migration and
coexistence without an external PSTN connection.

The final cloud-only test was performed between
Terry Forman and Ray D. Only.

## 15. Configuration Backup

The following original configuration files were
exported and stored privately:

| Backup | Size |
|---|---|
| Original INI configuration | 22,861 bytes |
| Original CLI configuration | 17,792 bytes |
| Encrypted configuration package | 14,415 bytes |

The encrypted configuration package includes private
keys and device certificates.

Archive validation:

- Encryption: 7zAES
- Included files: 6
- Uncompressed size: 32,929 bytes
- Integrity test: PASS
- Password verification: PASS
- Restore test: Not performed

The original exports are excluded from version control.

## 16. Final State

After successful migration and cloud-only call testing,
the Asterisk PBX and AudioCodes SBC virtual machines
were deallocated.

This document preserves the implemented and tested
SBC configuration for technical reference.
