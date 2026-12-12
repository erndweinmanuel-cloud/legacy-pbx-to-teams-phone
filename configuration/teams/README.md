
# Microsoft Teams Phone Configuration

## 1. Overview

Microsoft Teams Phone represents the target telephony
platform in the legacy PBX migration lab.

Microsoft Teams Direct Routing was implemented using an
AudioCodes Mediant VE Session Border Controller (SBC)
to establish interoperability with the Asterisk PBX.

The implementation covers:

- Microsoft 365 tenant preparation
- User provisioning and licensing
- Custom domain integration
- Direct Routing configuration
- Voice routing policies
- Pilot migration
- Legacy PBX coexistence
- User rollback and re-cutover
- Final cloud-only communication
- Network performance validation

The migration lab was completed on December 12, 2026.

## 2. Microsoft 365 Environment

| Parameter | Value |
|---|---|
| Identity Platform | Microsoft Entra ID |
| Telephony Platform | Microsoft Teams Phone |
| License | Microsoft Teams Essential with Phone Trial |
| Available Trial Licenses | 25 |
| Assigned Licenses | 3 |
| Usage Location | Germany |
| Custom Domain | erndwein-cloud.com |
| Public DNS Provider | Azure DNS |
| Administration | Microsoft 365 and Teams Admin Center |

A dedicated cloud administrator account was created
for Microsoft 365 administration.

Multi-factor authentication was configured for the
administrator account.

Three existing fictional Entra ID users were reused
from a previous Azure governance portfolio project.

## 3. Custom Domain Integration

The domain erndwein-cloud.com was registered externally
and delegated to Azure DNS.

The domain was verified in Microsoft 365 using a
public DNS TXT record.

The three lab users were assigned user principal names
using the verified custom domain.

A dedicated DNS A record was created for the SBC:

| Parameter | Value |
|---|---|
| Record Name | sbc |
| Record Type | A |
| FQDN | sbc.erndwein-cloud.com |
| Target | 203.0.113.30 (sanitized) |

The SBC FQDN was also used as the certificate identity
and Microsoft Teams Direct Routing gateway identity.

## 4. User Provisioning

The following fictional users were provisioned with
Microsoft Teams and Phone System licenses.

| User | User Principal Name | Legacy Extension |
|---|---|---|
| Claudia Native | claudia.native@erndwein-cloud.com | 101 |
| Terry Forman | terry.forman@erndwein-cloud.com | 102 |
| Ray D. Only | ray.d.only@erndwein-cloud.com | 103 |

All three users were configured with Germany as their
usage location.

### Final User Configuration

| User | Phone Number | Phone System | Enterprise Voice |
|---|---|---|---|
| Claudia Native | +12025550101 | On | On |
| Terry Forman | +102 | On | On |
| Ray D. Only | +103 | On | On |

All three users received the Legacy-PBX-Policy
through direct policy assignment.

The configured numbers were used exclusively for
internal lab communication.

No public telephone numbers were purchased or ported.

## 5. Direct Routing Architecture

```mermaid
flowchart LR
    A[Asterisk PBX]
    B[AudioCodes Mediant VE SBC]
    C[Microsoft Teams Direct Routing]
    D[Microsoft Teams Users]

    A <-->|SIP UDP 5060 / RTP| B
    B <-->|SIP TLS 5061 / SRTP| C
    C <--> D
```

The SBC provides signaling and media interoperability
between the legacy PBX and Microsoft Teams Phone.

The legacy PBX connection uses SIP over UDP and RTP.

The Microsoft Teams connection uses SIP over TLS
and encrypted SRTP.

## 6. Direct Routing Gateway

The AudioCodes Mediant VE SBC was registered in
the Microsoft Teams Admin Center.

| Parameter | Value |
|---|---|
| SBC FQDN | sbc.erndwein-cloud.com |
| Description | AudioCodes Mediant VE - PBX Migration Lab |
| SBC Enabled | On |
| SIP Signaling Port | 5061 |
| Send SIP Options | On |
| Forward Call History | Off |
| Forward P-Asserted-Identity | Off |
| Concurrent Call Capacity | 3 |
| Failover Response Codes | 408, 503, 504 |
| Failover Time | 10 seconds |
| PIDF/LO Support | Off |
| Internet Protocol Version | IPv4 |
| Media Bypass | Disabled |
| Bypass Mode | None |
| Preferred Country or Region | None |
| Location Based Routing | Off |

The configured concurrent call capacity corresponds
to the AudioCodes evaluation license session limit.

Gateway failover was configured but not tested.

## 7. PSTN Usage

A dedicated PSTN usage record was created to connect
the voice routing policy with the legacy PBX voice route.

| Parameter | Value |
|---|---|
| PSTN Usage Name | Legacy-PBX-Usage |

Despite the Microsoft Teams terminology, no external
PSTN connection was implemented in this lab.

## 8. Voice Route

A dedicated voice route was created to forward calls
from Microsoft Teams Phone to the remaining legacy
Asterisk extension during coexistence.

| Parameter | Value |
|---|---|
| Name | Legacy-PBX-Route |
| Description | Route from Teams Phone to legacy Asterisk PBX |
| Priority | 1 |
| Dialed Number Pattern | `^\+12025550103$` |
| SBC | sbc.erndwein-cloud.com |
| PSTN Usage | Legacy-PBX-Usage |

The regular expression matches the exact lab number
used to reach Ray's legacy Asterisk extension.

Calls matching this route were forwarded through the
AudioCodes SBC to Asterisk extension 103.

## 9. Voice Routing Policy

| Parameter | Value |
|---|---|
| Name | Legacy-PBX-Policy |
| Description | Voice routing policy for Teams Phone migration pilot users |
| PSTN Usage | Legacy-PBX-Usage |
| Assignment Type | Direct assignment |

### Final Policy Assignments

| User | Voice Routing Policy |
|---|---|
| Claudia Native | Legacy-PBX-Policy |
| Terry Forman | Legacy-PBX-Policy |
| Ray D. Only | Legacy-PBX-Policy |

The global default dial plan was retained.

No custom dial plan was implemented.

### Routing Chain

```mermaid
flowchart TD
    A[Microsoft Teams User]
    B[Legacy-PBX-Policy]
    C[Legacy-PBX-Usage]
    D[Legacy-PBX-Route]
    E[AudioCodes Mediant VE SBC]
    F[Asterisk Extension 103]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
```

This routing chain was used during the coexistence
phase to reach the remaining legacy PBX user.

## 10. Baseline Validation

Before Direct Routing was implemented, internal
Microsoft Teams communication was tested independently.

| Parameter | Value |
|---|---|
| Test Date | December 9, 2026 |
| Calling User | Ray D. Only |
| Receiving User | Claudia Native |
| Client 1 | Microsoft Teams Web |
| Client 2 | Microsoft Teams iOS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |
| Call History | PASS |

This test established a functional Microsoft Teams
baseline before legacy PBX integration.

## 11. Pilot Migration

Claudia Native was selected as the first pilot user.

The Microsoft Teams Direct Routing number
+12025550101 was assigned to her account.

The Asterisk dial plan was modified to forward
calls to extension 101 through the SBC.

| User | Active Telephony Platform |
|---|---|
| Claudia Native | Microsoft Teams Phone |
| Terry Forman | Asterisk |
| Ray D. Only | Asterisk |

Bidirectional communication between Claudia and
Ray was successfully validated.

This confirmed functional interoperability between
the legacy PBX and Microsoft Teams Phone.

## 12. Extended Coexistence

After the successful pilot migration, Terry Forman
was migrated to Microsoft Teams Phone.

The Direct Routing number +102 was assigned.

Asterisk extension 102 was redirected through
the SBC to Microsoft Teams.

| User | Active Telephony Platform |
|---|---|
| Claudia Native | Microsoft Teams Phone |
| Terry Forman | Microsoft Teams Phone |
| Ray D. Only | Asterisk |

Calls between Terry and Ray were successfully
validated in both directions.

The coexistence phase demonstrated that users could
be migrated individually without requiring an
immediate replacement of the entire legacy PBX.

## 13. Rollback Validation

A controlled rollback was performed for Terry Forman.

The following actions were completed:

1. Backed up the active Asterisk dial plan.
2. Removed Terry's Direct Routing number.
3. Verified automatic Enterprise Voice deactivation.
4. Restored local Asterisk routing for extension 102.
5. Registered Terry's legacy SIP client.
6. Validated calls between Ray and Terry.
7. Verified that Claudia remained reachable in Teams.

Terry's Microsoft Teams license and voice routing
policy were retained during the rollback.

No SBC configuration changes were required.

| User | Platform After Rollback |
|---|---|
| Claudia Native | Microsoft Teams Phone |
| Terry Forman | Asterisk |
| Ray D. Only | Asterisk |

The rollback successfully restored legacy telephony
for the selected user.

Claudia's call establishment was verified separately.
Bidirectional audio was not explicitly recorded for
that individual regression test.

## 14. Re-Cutover

After the rollback test, Terry was migrated again.

The Direct Routing number +102 was reassigned.

The previously backed-up coexistence dial plan
was restored on Asterisk.

Successful calls from Ray's legacy SIP client
to Terry's Microsoft Teams client confirmed that
the re-cutover was functional.

| Validation | Result |
|---|---|
| Direct Routing Number Reassignment | PASS |
| Dial Plan Restoration | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

## 15. Final Migration

Ray D. Only was provisioned with the Direct Routing
number +103 and the Legacy-PBX-Policy.

All three users were now provisioned for
Microsoft Teams Phone.

| User | Final Platform | Enterprise Voice |
|---|---|---|
| Claudia Native | Microsoft Teams Phone | On |
| Terry Forman | Microsoft Teams Phone | On |
| Ray D. Only | Microsoft Teams Phone | On |

Internal Teams Phone communication was tested
between Terry and Ray using the number +103.

Dialing 103 without the leading plus sign did not
work in the tested configuration.

No additional normalization rule was implemented.

## 16. Infrastructure Independence Test

The legacy infrastructure was deallocated in two
controlled stages.

### Stage 1

- Asterisk VM: Deallocated
- AudioCodes SBC VM: Running
- Teams Phone call between Terry and Ray: PASS

### Stage 2

- Asterisk VM: Deallocated
- AudioCodes SBC VM: Deallocated
- Teams Phone call between Terry and Ray: PASS

```mermaid
flowchart LR
    A[Microsoft Teams - Terry]
    B[Microsoft Teams Phone]
    C[Microsoft Teams - Ray]

    A <--> B
    B <--> C
```

The final test confirmed that internal Teams Phone
communication between the tested users no longer
required the legacy Asterisk PBX or the AudioCodes SBC.

Claudia was provisioned but was not included in
the final cloud-only call test.

The last active Asterisk dial plan retained Ray's
local extension because the legacy PBX was retired
rather than reconfigured after his migration.

## 17. Network Performance

Microsoft Teams Admin Center provided Direct Routing
network performance metrics after the call tests.

### Recorded Metrics

| Metric | Recorded Value |
|---|---|
| Date | December 12, 2026 |
| Observation Window | 1 day |
| SBC Status | Active |
| TLS Connectivity | Active |
| SIP OPTIONS Status | Active |
| Network Effectiveness Ratio | 70% |
| Reported Call Count | 10 |
| Average Call Duration | 31.8 seconds |
| Latency | 17.5 ms |
| Jitter | 32.533 ms |
| Packet Loss | 0% |
| Reported Concurrent Call Capacity | 33.33% (1/3) |

These values were recorded from the Microsoft Teams
Admin Center Direct Routing dashboard.

The reported latency is not an independently measured
end-to-end mouth-to-ear latency.

The Network Effectiveness Ratio includes the recorded
lab observation period, which also contained
troubleshooting and unsuccessful call attempts.

The exact contribution of individual failed calls
to the reported ratio was not verified.

The measured jitter and Network Effectiveness Ratio
are preserved without adjustment.

The dashboard was captured after VM deallocation.
The displayed Active status represents the reported
dashboard state, not verified live SBC availability.

## 18. Troubleshooting

The initial Direct Routing implementation encountered
connectivity and call establishment issues.

### TLS and SIP OPTIONS

The Teams Admin Center initially reported inactive
TLS connectivity and a SIP OPTIONS warning.

The troubleshooting process included:

- Azure Network Security Group verification
- Public NAT translation configuration
- SIP OPTIONS termination on the SBC
- TLS connectivity verification

Both TLS connectivity and SIP OPTIONS were
subsequently reported as active.

### Media Security

Initial call attempts between Microsoft Teams and
Asterisk were unsuccessful.

Global media security was enabled on the SBC.

Subsequent bidirectional call tests were successful.

### Number Assignment

Some attempted Direct Routing number assignments
were rejected because the numbers were already
associated with another tenant.

The final lab configuration used:

- Claudia: +12025550101
- Terry: +102
- Ray: +103

The final assignments were verified in the
Microsoft Teams Admin Center.

## 19. Validation Summary

| Validation | Result |
|---|---|
| Custom Domain Verification | PASS |
| User Provisioning | PASS |
| Phone System Licensing | PASS |
| Enterprise Voice Activation | PASS |
| Voice Routing Policy Assignment | PASS |
| Direct Routing Gateway Registration | PASS |
| TLS Connectivity | PASS |
| SIP OPTIONS Connectivity | PASS |
| Teams-to-Asterisk Communication | PASS |
| Asterisk-to-Teams Communication | PASS |
| Bidirectional Audio | PASS |
| Pilot Migration | PASS |
| Extended Coexistence | PASS |
| User Rollback | PASS |
| User Re-Cutover | PASS |
| Final User Provisioning | PASS |
| Teams Call Without Asterisk | PASS |
| Teams Call Without Asterisk and SBC | PASS |

## 20. Validation Scope

The project was implemented as an internal
telephony migration lab.

The following scenarios were outside the
implemented validation scope:

- External PSTN connectivity
- Public telephone number porting
- Emergency calling
- SBC high availability and failover testing
- Production-scale concurrent call testing
- Auto attendants and call queues
- Final cloud-only call testing for Claudia

The successful cloud-only tests demonstrate
internal Microsoft Teams communication without
the legacy infrastructure.

External telephone connectivity was not validated.

## 21. Final State

As of December 12, 2026:

- All three users were provisioned for Teams Phone.
- Phone System and Enterprise Voice were enabled.
- All three users had the intended voice routing policy.
- Pilot migration and coexistence were validated.
- User rollback and re-cutover were validated.
- Internal cloud-only communication was validated.
- Both Azure virtual machines were deallocated.

This document preserves the implemented Microsoft
Teams Phone configuration and recorded test results.
