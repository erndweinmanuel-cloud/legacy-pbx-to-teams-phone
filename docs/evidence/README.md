# Implementation Evidence

Selected original screenshots from December 12, 2026. Earlier deployment and baseline tests are described in the [migration runbook](../migration-runbook.md) and [test report](../test-report.md). This is a curated milestone record, not a complete screenshot archive.

Screenshots show configuration or call state; audio was validated manually, not by the images themselves. Local workstation identifiers and client LAN addresses are masked where visible.

## 02 — First Teams To Pbx

First incoming Teams-to-Asterisk call after enabling global SBC media security.

![First incoming Teams-to-Asterisk call after enabling global SBC media security.](02-first-teams-to-pbx.png)

TC-005; audio confirmed manually.

## 03 — Pbx To Teams

Asterisk CLI shows extension 101 routed through the SBC, answered and bridged.

![Asterisk CLI shows extension 101 routed through the SBC, answered and bridged.](03-pbx-to-teams.png)

TC-006; audio confirmed manually.

## 04 — Coexistence

Terry, assigned +102 in Teams, calls the remaining legacy extension 103.

![Terry, assigned +102 in Teams, calls the remaining legacy extension 103.](04-coexistence.png)

TC-008; audio confirmed manually.

## 05 — Rollback

Active Linphone call from Ray after restoring Terry to Asterisk.

![Active Linphone call from Ray after restoring Terry to Asterisk.](05-rollback.png)

TC-009A; audio confirmed manually.

## 06 — Recutover

Restored coexistence dial plan routes 101 and 102 through the SBC while 103 remains local.

![Restored coexistence dial plan routes 101 and 102 through the SBC while 103 remains local.](06-recutover.png)

TC-009C configuration evidence; call validated separately.

## 07 — Vms Deallocated

Azure CLI confirms both virtual machines are deallocated.

![Azure CLI confirms both virtual machines are deallocated.](07-vms-deallocated.png)

TC-012 infrastructure state.

## 08 — Cloud Only Call

Active Teams call between Terry and Ray following deallocation.

![Active Teams call between Terry and Ray following deallocation.](08-cloud-only-call.png)

TC-012; audio confirmed manually.

## 09 — Sbc Topology

SBC topology during configuration export: Teams side connected, Asterisk side unavailable because its VM was deallocated.

![SBC topology during configuration export: Teams side connected, Asterisk side unavailable because its VM was deallocated.](09-sbc-topology.png)

Post-test configuration evidence.

## 10 — Final Users

All three fictional users have Phone System and Enterprise Voice enabled.

![All three fictional users have Phone System and Enterprise Voice enabled.](10-final-users.png)

Final provisioning evidence.

## 11 — Voice Route

Dedicated legacy voice route, exact number pattern, SBC and PSTN usage.

![Dedicated legacy voice route, exact number pattern, SBC and PSTN usage.](11-voice-route.png)

Final configuration evidence.

## 12 — Network Metrics

Direct Routing dashboard reports 17.5 ms latency, 32.533 ms jitter, 0% packet loss and 70% network effectiveness (10 calls).

![Direct Routing dashboard reports 17.5 ms latency, 32.533 ms jitter, 0% packet loss and 70% network effectiveness (10 calls).](12-network-metrics.png)

Historical dashboard state, not live availability after shutdown.
