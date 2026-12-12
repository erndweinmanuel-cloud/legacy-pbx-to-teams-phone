
# Technical Test Report

## 1. Project Information

| Parameter | Value |
|---|---|
| Project | Legacy PBX to Microsoft Teams Phone Migration |
| Author | Manuel Erndwein |
| Test Period | December 9-12, 2026 |
| Environment | Microsoft Azure Lab |
| Test Method | Manual Functional Testing |
| Source Platform | Asterisk IP-PBX |
| Target Platform | Microsoft Teams Phone |
| Integration Component | AudioCodes Mediant VE SBC |

## 2. Test Objectives

The test procedure validates the functional
implementation of a staged telephony migration.

The primary objectives were:

- Establish independent telephony baselines.
- Verify SIP trunk connectivity.
- Verify Microsoft Teams Direct Routing.
- Validate bidirectional communication.
- Validate incremental user migration.
- Validate parallel operation.
- Validate controlled rollback.
- Validate successful re-cutover.
- Verify internal cloud-only communication.
- Preserve the implemented configurations.

## 3. Test Environment

### Infrastructure

| Component | Configuration |
|---|---|
| Azure Region | Germany West Central |
| Virtual Network | 10.50.0.0/16 |
| PBX Subnet | 10.50.1.0/24 |
| SBC Subnet | 10.50.2.0/24 |
| Asterisk Private IP | 10.50.1.10 |
| SBC Private IP | 10.50.2.4 |
| Asterisk Version | 20.6.0 |
| AudioCodes Version | 7.40A.604.081 |
| SBC License | Evaluation |

### Client Devices

| Device | Applications |
|---|---|
| Windows PC | MicroSIP, Microsoft Teams Web |
| Apple iPhone | Linphone, Microsoft Teams iOS |

### Test Users

| User | Legacy Extension | Final Teams Number |
|---|---|---|
| Claudia Native | 101 | +12025550101 |
| Terry Forman | 102 | +102 |
| Ray D. Only | 103 | +103 |

All three users represent fictional lab identities.

Two physical client devices were used.
The active user accounts were switched
according to the individual test scenario.

## 4. Result Classification

| Status | Meaning |
|---|---|
| PASS | Defined test objective successfully validated |
| FAIL | Defined test objective not achieved |
| NOT RECORDED | Individual measurement not explicitly recorded |
| NOT TESTED | Scenario outside the performed validation |

A successful call establishment does not
automatically constitute independent verification
of bidirectional audio.

## 5. Test Case Overview

| Test ID | Scenario | Date | Result |
|---|---|---|---|
| TC-001 | Teams baseline communication | 2026-12-09 | PASS |
| TC-002 | Legacy PBX call 101 to 102 | 2026-12-10 | PASS |
| TC-003 | Legacy PBX call 103 to 102 | 2026-12-10 | PASS - Call setup |
| TC-004 | Asterisk-to-SBC trunk connectivity | 2026-12-11 | PASS |
| TC-005 | Teams-to-Asterisk communication | 2026-12-12 | PASS |
| TC-006 | Asterisk-to-Teams pilot call | 2026-12-12 | PASS |
| TC-007 | Asterisk-to-Teams second user | 2026-12-12 | PASS |
| TC-008 | Teams-to-Asterisk second user | 2026-12-12 | PASS |
| TC-009A | Legacy user rollback | 2026-12-12 | PASS |
| TC-009B | Remaining migrated user regression | 2026-12-12 | PASS - Call setup |
| TC-009C | User re-cutover | 2026-12-12 | PASS |
| TC-010 | Final Teams Phone communication | 2026-12-12 | PASS |
| TC-011 | Teams call without Asterisk | 2026-12-12 | PASS |
| TC-012 | Teams call without Asterisk and SBC | 2026-12-12 | PASS |

TC-009C identifies the re-cutover test originally
performed during implementation step 028.3.

## 6. TC-001 - Microsoft Teams Baseline

### Objective

Verify internal Microsoft Teams communication
before legacy PBX integration.

| Parameter | Value |
|---|---|
| Date | December 9, 2026 |
| Caller | Ray D. Only |
| Receiver | Claudia Native |
| Calling Client | Teams Web |
| Receiving Client | Teams iOS |
| Dialing Method | User name |

### Expected Result

Successful call establishment and bidirectional
audio without legacy telephony infrastructure.

### Actual Result

| Validation | Result |
|---|---|
| Incoming Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |
| Call History | PASS |

**Overall Result: PASS**

## 7. TC-002 - Legacy PBX Baseline

### Objective

Verify communication between two Asterisk
PJSIP endpoints.

| Parameter | Value |
|---|---|
| Date | December 10, 2026 |
| Caller | Claudia Native |
| Calling Extension | 101 |
| Receiver | Terry Forman |
| Receiving Extension | 102 |
| Calling Client | MicroSIP |
| Receiving Client | Linphone |

### Actual Result

| Validation | Result |
|---|---|
| Extension 101 Registration | PASS |
| Extension 102 Registration | PASS |
| Call Establishment | PASS |
| Active Asterisk Channels | 2 |
| Active Calls | 1 |
| Bidirectional Audio | PASS |
| Perceptible Audio Delay | None reported |

### Recorded SIP Contact RTT

| Extension | RTT |
|---|---|
| 101 | 15.543 ms |
| 102 | 64.230 ms |

These values represent SIP contact qualification
round-trip times, not end-to-end voice latency.

**Overall Result: PASS**

## 8. TC-003 - Third Legacy SIP Account

### Objective

Verify registration and call establishment
for the third legacy SIP account.

| Parameter | Value |
|---|---|
| Date | December 10, 2026 |
| Caller | Ray D. Only |
| Calling Extension | 103 |
| Receiver | Terry Forman |
| Receiving Extension | 102 |
| Calling Client | MicroSIP |
| Receiving Client | Linphone |

### Actual Result

| Validation | Result |
|---|---|
| Extension 103 Registration | PASS |
| Extension 102 Registration | PASS |
| Call Establishment | PASS |
| Active Asterisk Channels | 2 |
| Active Calls | 1 |
| Bidirectional Audio | NOT RECORDED |

### Recorded SIP Contact RTT

| Extension | RTT |
|---|---|
| 102 | 54.909 ms |
| 103 | 15.276 ms |

**Overall Result: PASS - Call establishment**

Bidirectional audio was not explicitly recorded
for this individual call.

## 9. TC-004 - SBC Trunk Connectivity

### Objective

Verify SIP connectivity between Asterisk
and the AudioCodes SBC.

| Parameter | Value |
|---|---|
| Date | December 11, 2026 |
| Asterisk Address | 10.50.1.10 |
| SBC Address | 10.50.2.4 |
| Trunk | sbc-trunk |
| Transport | SIP over UDP |
| Port | 5060 |

### Actual Result

| Validation | Result |
|---|---|
| Asterisk Trunk Availability | PASS |
| SIP OPTIONS Response | PASS |
| SBC Asterisk Proxy Connectivity | Connected |
| SBC Teams Proxy Connectivity | Connected |
| Recorded Trunk RTT | 15.884 ms |

This test validates signaling connectivity.
Media interoperability was tested separately.

**Overall Result: PASS**

## 10. Direct Routing Connectivity Validation

Before cross-platform call testing, the Microsoft
Teams Direct Routing connection was validated.

| Validation | Final Result |
|---|---|
| Public SBC DNS Resolution | PASS |
| TLS Connectivity | Active |
| SIP OPTIONS | Active |

Initial connectivity problems were encountered.

The troubleshooting process included:

- Azure NSG verification.
- Public NAT translation.
- Local SIP OPTIONS termination.

TLS connectivity and SIP OPTIONS were
subsequently reported as active.

Successful signaling connectivity did not
initially result in successful call establishment.

Global SBC media security was subsequently enabled.

## 11. TC-005 - Teams-to-Asterisk Communication

### Objective

Verify that a Microsoft Teams Phone user can
reach a legacy Asterisk extension.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Claudia Native |
| Caller Platform | Microsoft Teams Phone |
| Receiver | Ray D. Only |
| Receiver Platform | Asterisk |
| Dialed Number | +12025550103 |
| Destination Extension | 103 |

### Call Path

```mermaid
flowchart LR
    A[Claudia - Teams]
    B[Teams Direct Routing]
    C[AudioCodes SBC]
    D[Asterisk PBX]
    E[Ray - MicroSIP]

    A --> B --> C --> D --> E
```

### Actual Result

| Validation | Result |
|---|---|
| Teams Voice Route | PASS |
| SBC Call Routing | PASS |
| Asterisk Incoming Routing | PASS |
| Incoming Legacy SIP Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

Successful communication was established
after global SBC media security was enabled.

**Overall Result: PASS**

## 12. TC-006 - Asterisk-to-Teams Pilot Call

### Objective

Verify that a legacy Asterisk user can reach
the first migrated Microsoft Teams user.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Ray D. Only |
| Calling Extension | 103 |
| Receiver | Claudia Native |
| Dialed Extension | 101 |
| Teams Destination | +12025550101 |

### Call Path

```mermaid
flowchart LR
    A[Ray - MicroSIP]
    B[Asterisk PBX]
    C[AudioCodes SBC]
    D[Teams Direct Routing]
    E[Claudia - Teams iOS]

    A --> B --> C --> D --> E
```

### Actual Result

| Validation | Result |
|---|---|
| Asterisk Dial Plan Routing | PASS |
| SBC Call Routing | PASS |
| Incoming Teams Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 13. TC-007 - Second Migrated User

### Objective

Verify communication from the legacy PBX
to the second migrated Teams Phone user.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Ray D. Only |
| Calling Extension | 103 |
| Receiver | Terry Forman |
| Dialed Extension | 102 |
| Receiver Platform | Microsoft Teams Phone |

### Actual Result

| Validation | Result |
|---|---|
| Asterisk Routing | PASS |
| SBC Routing | PASS |
| Incoming Teams Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 14. TC-008 - Extended Coexistence

### Objective

Verify communication from the second migrated
Teams Phone user to the remaining legacy user.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Terry Forman |
| Caller Number | +102 |
| Receiver | Ray D. Only |
| Dialed Number | +12025550103 |
| Receiver Extension | 103 |

### Actual Result

| Validation | Result |
|---|---|
| Teams Voice Routing | PASS |
| SBC Routing | PASS |
| Incoming Legacy SIP Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 15. TC-009A - Controlled User Rollback

### Objective

Restore legacy Asterisk communication for
Terry after his migration to Teams Phone.

### Rollback Actions

1. Preserve the active coexistence dial plan.
2. Remove Terry's Teams Direct Routing number.
3. Restore local routing for extension 102.
4. Reload the Asterisk dial plan.
5. Register Terry's legacy SIP client.

### Test Scenario

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Ray D. Only |
| Calling Extension | 103 |
| Receiver | Terry Forman |
| Receiving Extension | 102 |
| Calling Client | MicroSIP |
| Receiving Client | Linphone |

### Actual Result

| Validation | Result |
|---|---|
| Dial Plan Backup | PASS |
| Teams Number Removal | PASS |
| Enterprise Voice Deactivation | PASS |
| Local Extension Routing | PASS |
| Legacy Call Establishment | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 16. TC-009B - Regression Validation

### Objective

Verify that the first migrated user remains
reachable after the second user's rollback.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Ray D. Only |
| Receiver | Claudia Native |
| Dialed Extension | 101 |
| Receiver Platform | Microsoft Teams Phone |

### Actual Result

| Validation | Result |
|---|---|
| Asterisk-to-SBC Routing | PASS |
| Incoming Teams Call | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | NOT RECORDED |

**Overall Result: PASS - Call establishment**

## 17. TC-009C - Re-Cutover

### Objective

Verify that the rolled-back user can be
successfully migrated again.

### Implementation

- Reassign Direct Routing number +102.
- Restore the backed-up coexistence dial plan.
- Reload the Asterisk dial plan.
- Validate communication from Ray to Terry.

### Actual Result

| Validation | Result |
|---|---|
| Number Reassignment | PASS |
| Dial Plan Restoration | PASS |
| Asterisk-to-Teams Call | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 18. TC-010 - Final Teams Phone Communication

### Objective

Verify internal Teams Phone communication
after final user provisioning.

| Parameter | Value |
|---|---|
| Date | December 12, 2026 |
| Caller | Terry Forman |
| Receiver | Ray D. Only |
| Dialed Number | +103 |
| Caller Platform | Microsoft Teams Phone |
| Receiver Platform | Microsoft Teams Phone |

### Actual Result

| Validation | Result |
|---|---|
| Final User Provisioning | PASS |
| Number Assignment | PASS |
| Dialing +103 | PASS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |

Dialing 103 without the leading plus sign
was unsuccessful.

No custom normalization rule was implemented.

**Overall Result: PASS**

## 19. TC-011 - Asterisk Independence

### Objective

Verify that internal Teams communication
remains functional after Asterisk deallocation.

### Infrastructure State

| Component | State |
|---|---|
| Asterisk VM | Deallocated |
| AudioCodes SBC VM | Running |
| Microsoft Teams Phone | Available |

### Actual Result

| Validation | Result |
|---|---|
| Asterisk Deallocation | PASS |
| Terry-to-Ray Call | PASS |
| Bidirectional Audio | PASS |

**Overall Result: PASS**

## 20. TC-012 - Complete Legacy Infrastructure Independence

### Objective

Verify that internal Teams communication
remains functional without either legacy VM.

### Infrastructure State

| Component | State |
|---|---|
| Asterisk VM | Deallocated |
| AudioCodes SBC VM | Deallocated |
| Microsoft Teams Phone | Available |

### Actual Result

| Validation | Result |
|---|---|
| Asterisk Deallocated | PASS |
| AudioCodes SBC Deallocated | PASS |
| Terry-to-Ray Call | PASS |
| Bidirectional Audio | PASS |

### Validated Communication Path

```mermaid
flowchart LR
    A[Terry - Teams]
    B[Microsoft Teams Phone]
    C[Ray - Teams]

    A <--> B <--> C
```

The tested internal communication scenario
remained functional without the Asterisk PBX
and AudioCodes SBC.

Claudia was not included in this final test.

**Overall Result: PASS**

## 21. Final User Provisioning Verification

The final user configuration was verified
in the Microsoft Teams Admin Center.

| User | Phone System | Enterprise Voice | Voice Routing Policy |
|---|---|---|---|
| Claudia Native | On | On | Legacy-PBX-Policy |
| Terry Forman | On | On | Legacy-PBX-Policy |
| Ray D. Only | On | On | Legacy-PBX-Policy |

All three voice routing policy assignments
were verified as direct assignments.

The configured voice route and PSTN usage
were also verified.

## 22. Recorded Network Performance

### Microsoft Teams Direct Routing Dashboard

| Metric | Recorded Value |
|---|---|
| Date | December 12, 2026 |
| Observation Window | 1 day |
| Latency | 17.5 ms |
| Jitter | 32.533 ms |
| Packet Loss | 0% |
| Network Effectiveness Ratio | 70% |
| Reported Call Count | 10 |
| Average Call Duration | 31.8 seconds |
| Reported Concurrent Call Capacity | 1/3 |
| SBC Status | Active |
| TLS Connectivity | Active |
| SIP OPTIONS | Active |

### Interpretation

The reported packet loss was zero within
the displayed dashboard observation.

The reported latency is not an independently
measured end-to-end mouth-to-ear latency.

The jitter value is preserved as reported.

The observation period included troubleshooting
and unsuccessful call attempts.

The exact contribution of individual failed calls
to the Network Effectiveness Ratio was not verified.

The dashboard call count is not equivalent to
the number of documented manual test cases.

The dashboard was captured after VM deallocation.
The displayed Active status represents the
reported dashboard state and does not establish
live SBC availability after shutdown.

No production voice quality acceptance threshold
was defined for this lab.

## 23. Configuration Backup Validation

### Asterisk

| Validation | Result |
|---|---|
| Original Configuration Export | PASS |
| Archive Transfer | PASS |
| Archive Contents Verification | PASS |
| Sanitized Configuration Creation | PASS |

Eight configuration files were preserved.

### AudioCodes

| Validation | Result |
|---|---|
| INI Export | PASS |
| CLI Export | PASS |
| Encrypted Configuration Package | PASS |
| Archive Password Verification | PASS |
| Archive Integrity Test | PASS |
| Full Configuration Restore | NOT TESTED |

The encrypted AudioCodes archive contained
six files and used 7zAES encryption.

Original configuration exports and private
keys were excluded from public repository content.

## 24. Known Test Boundaries

The following scenarios were not tested:

| Scenario | Status |
|---|---|
| External PSTN calls | NOT TESTED |
| Public number porting | NOT TESTED |
| Emergency calling | NOT TESTED |
| SBC high availability | NOT TESTED |
| Microsoft gateway failover | NOT TESTED |
| Production-scale load testing | NOT TESTED |
| Auto attendants | NOT TESTED |
| Call queues | NOT TESTED |
| Full configuration restoration | NOT TESTED |
| Final cloud-only call involving Claudia | NOT TESTED |

The AudioCodes evaluation license limited
the SBC to three concurrent sessions and
a maximum call duration of three minutes.

The lab does not constitute a production
telephony acceptance test.

## 25. Final Test Conclusion

The implemented migration lab successfully
validated the following core capabilities:

- Functional legacy Asterisk telephony.
- Functional Microsoft Teams communication.
- SBC-based interoperability.
- Bidirectional cross-platform communication.
- Incremental user migration.
- Legacy and cloud coexistence.
- Controlled user rollback.
- Successful user re-cutover.
- Final Teams Phone user provisioning.
- Internal communication without legacy VMs.

The final cloud-only validation was performed
between Terry Forman and Ray D. Only.

The documented test objectives were achieved
within their defined validation boundaries.

**Final Result: PASS - Internal Telephony Migration Lab**
