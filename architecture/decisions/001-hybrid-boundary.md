# ADR 001 — Keep service delivery local

Status: accepted for lab; runtime validation pending.

Azure Arc provides resource inventory, identity, extension and policy integration for externally hosted machines. The local application must not depend on Azure DNS, a cloud load balancer, a cloud identity token per request or a remote log collector. The HTTP path is therefore entirely local. Azure Monitor is asynchronous operational visibility rather than an availability dependency. Arc is not a replacement for a hypervisor or a full offline control plane.

Alternatives: Azure VMs would move the critical workload out of the stated site and introduce compute cost; Azure Local requires hardware and subscription validation. Use Arc first, evaluate Azure Local separately. No dedicated ExpressRoute, VPN, Sentinel or cloud VM is justified by the lab requirements.
