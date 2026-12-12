
# Rollback Runbook

## 1. Purpose

This runbook documents the controlled user rollback
performed during the migration from Asterisk
to Microsoft Teams Phone.

The rollback was implemented and validated
on December 12, 2026.

The objective was to restore legacy telephony
for an individual migrated user without
interrupting the remaining migration environment.

## 2. Rollback Scenario

Terry Forman was selected for the rollback
after successful migration to Microsoft Teams Phone.

| Parameter | Value |
|---|---|
| User | Terry Forman |
| Legacy Extension | 102 |
| Teams Number | +102 |
| Source Platform | Microsoft Teams Phone |
| Rollback Platform | Asterisk |
| Voice Routing Policy | Legacy-PBX-Policy |

The rollback was performed while Claudia remained
on Microsoft Teams Phone and Ray remained
on the legacy Asterisk PBX.

## 3. Rollback Objectives

- Restore local Asterisk telephony for Terry.
- Preserve the existing Microsoft Teams license.
- Preserve the assigned voice routing policy.
- Maintain communication for the remaining users.
- Avoid unnecessary SBC configuration changes.
- Preserve the ability to perform a re-cutover.

## 4. Initial Migration State

| User | Active Platform |
|---|---|
| Claudia Native | Microsoft Teams Phone |
| Terry Forman | Microsoft Teams Phone |
| Ray D. Only | Asterisk |

### Initial Architecture

```mermaid
flowchart LR
    R[Ray - Asterisk 103]
    A[Asterisk PBX]
    S[AudioCodes SBC]
    T[Microsoft Teams Phone]
    C[Claudia]
    F[Terry]

    R <--> A
    A <--> S
    S <--> T
    T <--> C
    T <--> F
```

Both Azure virtual machines were running.

The Asterisk and Microsoft Teams connections
through the SBC were functional.

## 5. Rollback Prerequisites

Before performing the rollback, verify:

- Asterisk service availability.
- AudioCodes SBC availability.
- Existing SIP credentials for extension 102.
- Administrative access to Microsoft Teams.
- Administrative SSH access to Asterisk.
- Functional communication between both platforms.

The original legacy SIP endpoint configuration
was retained throughout the migration.

## 6. Step 1 - Preserve the Coexistence Dial Plan

Create a backup of the active Asterisk dial plan.

```bash
sudo cp -a /etc/asterisk/extensions.conf \
    /etc/asterisk/extensions.conf.pre-rollback
```

Verify the backup.

```bash
sudo ls -l /etc/asterisk/extensions.conf.pre-rollback
```

### Recorded Result

| Parameter | Value |
|---|---|
| Backup File | extensions.conf.pre-rollback |
| Backup Size | 1011 bytes |
| Backup Verification | PASS |

This backup preserves the configuration required
for the subsequent re-cutover.

## 7. Step 2 - Remove the Teams Number

Navigate to the Microsoft Teams Admin Center.

Open the user configuration for Terry Forman.

Remove the assigned Direct Routing number +102.

### Configuration Changes

| Parameter | Before | After |
|---|---|---|
| Direct Routing Number | +102 | Unassigned |
| Enterprise Voice | On | Off |
| Teams Phone License | Assigned | Retained |
| Voice Routing Policy | Legacy-PBX-Policy | Retained |

Enterprise Voice was automatically deactivated
after the number was removed.

The Teams Phone license and voice routing policy
were not removed.

### Recorded Result

PASS

## 8. Step 3 - Restore Local Asterisk Routing

Open the active Asterisk dial plan.

```bash
sudo nano /etc/asterisk/extensions.conf
```

### Configuration Before Rollback

```ini
; Terry Forman - Migrated to Microsoft Teams
exten => 102,1,NoOp(Routing Terry to Microsoft Teams)
 same => n,Set(CALLERID(num)=+12025550103)
 same => n,Dial(PJSIP/102@sbc-trunk,30)
 same => n,Hangup()
```

### Configuration After Rollback

```ini
; Terry Forman - Legacy Asterisk routing
exten => 102,1,Dial(PJSIP/102,30)
 same => n,Hangup()
```

The migrated routing for Claudia and the local
routing for Ray remain unchanged.

The caller ID used in the migrated dial plan
was specific to the implemented lab scenario.

Reload the Asterisk dial plan.

```bash
sudo asterisk -rx "dialplan reload"
```

Verify the active internal routing.

```bash
sudo asterisk -rx "dialplan show internal"
```

### Recorded Result

PASS

Extension 102 was restored to local Asterisk routing.

## 9. Step 4 - Restore the Legacy SIP Client

Activate Terry's legacy SIP account in Linphone.

| Parameter | Value |
|---|---|
| SIP Client | Linphone iOS |
| SIP Username | 102 |
| Transport | UDP |
| SIP Port | 5060 |
| Authentication | Existing SIP credentials |

The existing PJSIP endpoint configuration
was reused without modification.

Verify SIP registration on Asterisk.

```bash
sudo asterisk -rx "pjsip show contacts"
```

## 10. Step 5 - Validate Legacy Communication

### Test Case TC-009A

| Parameter | Value |
|---|---|
| Calling User | Ray D. Only |
| Calling Extension | 103 |
| Receiving User | Terry Forman |
| Receiving Extension | 102 |
| Calling Client | MicroSIP Windows |
| Receiving Client | Linphone iOS |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |
| Overall Result | PASS |

The call was handled locally by Asterisk.

The legacy connection used unencrypted SIP
and RTP within the lab environment.

Successful communication confirmed that
Terry's legacy telephony had been restored.

## 11. Step 6 - Regression Validation

### Test Case TC-009B

Verify that Claudia remains reachable through
Microsoft Teams Phone after Terry's rollback.

| Parameter | Value |
|---|---|
| Calling User | Ray D. Only |
| Receiving User | Claudia Native |
| Dialed Extension | 101 |
| Routing Path | Asterisk - SBC - Teams |
| Call Establishment | PASS |
| Bidirectional Audio | Not explicitly recorded |

Successful call establishment confirmed that
the remaining migrated user's routing was
still functional.

Bidirectional audio was not explicitly recorded
for this individual regression test.

## 12. Rollback State

| User | Active Platform |
|---|---|
| Claudia Native | Microsoft Teams Phone |
| Terry Forman | Asterisk |
| Ray D. Only | Asterisk |

### Architecture After Rollback

```mermaid
flowchart LR
    R[Ray - Extension 103]
    F[Terry - Extension 102]
    A[Asterisk PBX]
    S[AudioCodes SBC]
    T[Microsoft Teams Phone]
    C[Claudia]

    R <--> A
    F <--> A
    A <--> S
    S <--> T
    T <--> C
```

No AudioCodes SBC configuration changes
were required during the rollback.

## 13. Re-Cutover Procedure

After successful rollback validation, Terry
was migrated again to Microsoft Teams Phone.

### Step 1 - Restore Teams Provisioning

Reassign Direct Routing number +102
to Terry Forman.

Retain the existing Legacy-PBX-Policy
and Microsoft Teams Phone license.

### Step 2 - Restore Coexistence Routing

Restore the previously backed-up Asterisk
dial plan.

```bash
sudo cp -a /etc/asterisk/extensions.conf.pre-rollback \
    /etc/asterisk/extensions.conf
```

Reload the dial plan.

```bash
sudo asterisk -rx "dialplan reload"
```

Verify the restored routing.

```bash
sudo asterisk -rx "dialplan show internal"
```

Extension 102 is again routed through
the AudioCodes SBC to Microsoft Teams.

### Step 3 - Validate Communication

| Parameter | Value |
|---|---|
| Calling User | Ray D. Only |
| Receiving User | Terry Forman |
| Dialed Extension | 102 |
| Routing Path | Asterisk - SBC - Teams |
| Call Establishment | PASS |
| Bidirectional Audio | PASS |
| Overall Result | PASS |

The re-cutover successfully restored
cross-platform communication.

## 14. Rollback and Re-Cutover Sequence

```mermaid
flowchart TD
    A[Extended Coexistence]
    B[Back Up Active Dial Plan]
    C[Remove Teams Number]
    D[Restore Local Extension 102]
    E[Reload Asterisk Dial Plan]
    F[Restore Legacy SIP Client]
    G[Validate Legacy Communication]
    H[Verify Claudia Reachability]
    I[Rollback Validated]
    J[Reassign Teams Number]
    K[Restore Coexistence Dial Plan]
    L[Validate Cross-Platform Call]
    M[Re-Cutover Validated]

    A --> B --> C --> D --> E --> F
    F --> G --> H --> I
    I --> J --> K --> L --> M
```

## 15. Validation Summary

| Validation | Result |
|---|---|
| Dial Plan Backup | PASS |
| Teams Number Removal | PASS |
| Enterprise Voice Deactivation | PASS |
| Local Extension Restoration | PASS |
| Legacy SIP Client Communication | PASS |
| Legacy Bidirectional Audio | PASS |
| Claudia Call Establishment | PASS |
| Claudia Regression Audio | Not explicitly recorded |
| Teams Number Reassignment | PASS |
| Coexistence Dial Plan Restoration | PASS |
| Re-Cutover Call Establishment | PASS |
| Re-Cutover Bidirectional Audio | PASS |

## 16. Rollback Boundaries

The rollback was validated for an individual
user within the implemented lab environment.

The following scenarios were not tested:

- Full tenant rollback.
- Simultaneous rollback of multiple users.
- External PSTN number rollback.
- Rollback during active production calls.
- SBC configuration restoration.
- Automated rollback execution.

The exact rollback duration and production
recovery time were not formally measured.

The implemented rollback was performed manually
using Microsoft Teams Admin Center and Asterisk
administration commands.

## 17. Final Result

The controlled user rollback was successful.

Legacy telephony was restored for Terry
without requiring changes to the AudioCodes SBC.

The remaining migrated user remained reachable.

The subsequent re-cutover was successful,
including bidirectional audio validation.

The project demonstrated a reversible,
incremental migration approach within
the validated internal telephony scenario.
