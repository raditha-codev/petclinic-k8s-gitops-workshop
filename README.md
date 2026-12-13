# PetClinic Kubernetes → GitOps Modernization

> Looking for application details, repository layout, and local build/validation commands? See [`PROJECT.md`](PROJECT.md).

---

## 1. Stakeholder Brief

> **From:** Head of Clinic Operations & Platform Lead
> **Subject:** PetClinic Kubernetes reliability, security, and delivery modernization
>
> We moved PetClinic onto Kubernetes last quarter to get it running quickly, and deployments are currently handled manually by engineers from their laptops. Since launch, the platform has been fragile and we have dealt with repeated production incidents:
>
> - **Data loss and scaling failures:** Routine deployments and attempts to scale services have resulted in lost clinic records and inconsistent behavior across replicas.
> - **Unpredictable rollouts and slow recovery:** Upstream changes have broken the live application unexpectedly, with no reliable way to see what was previously running or roll back quickly.
> - **Disruption-sensitive workloads:** Node maintenance and traffic spikes have caused avoidable outages and dropped requests.
> - **Security and observability gaps:** An internal review flagged concerns around credential management, workload permissions, network exposure, and monitoring history disappearing after restarts.
> - **Environment drift:** Ad-hoc cluster changes have left environments inconsistent, with no single source of truth or automated way to detect and reconcile drift.
> - **Unreliable AI assistant:** The clinic chatbot (`genai-service`) has suffered from intermittent timeouts, leaked or stale LLM credentials, inconsistent behavior across replicas, and limited visibility into upstream model failures and outbound traffic.
>
> Ahead of our next quarterly audit, we need to audit the existing Kubernetes setup and modernize it into a production-grade, multi-environment GitOps workflow.

---

## 2. Modernization Goals

Audit the current deployment setup in this repository, identify its production readiness gaps, and modernize it across `dev`, `staging`, and `prod` environments:

1. **Declarative Multi-Environment GitOps**
   - Replace manual, imperative deployments with a declarative GitOps workflow (e.g., ArgoCD) managing `dev`, `staging`, and `prod` from Git as the single source of truth, with automated drift detection/reconciliation and clean rollback support.
2. **Persistent State & Horizontal Scalability**
   - Ensure clinic data persists across restarts and deployments, and that stateless business services can scale safely to multiple replicas without data inconsistency.
3. **Reproducible Releases & Safe Rollbacks**
   - Guarantee that deployed artifacts are deterministic and traceable per environment, and that faulty releases can be rolled back cleanly without manual cluster intervention.
4. **Workload Resilience & Resource Governance**
   - Ensure services start cleanly, route traffic only to healthy instances, enforce sensible resource boundaries, and withstand pod evictions, node maintenance, and traffic fluctuations.
5. **Security & Network Posture**
   - Address secret management, least-privilege container/pod execution, internal service-to-service network isolation, and secure external ingress with TLS.
6. **Durable Observability**
   - Ensure metrics, dashboards, and tracing remain available and retain state across restarts.
7. **Automated Verification & Operations**
   - Add automated CI checks to validate manifests and enforce security/policy standards across all environments, along with an operational runbook.
8. **AI Assistant Reliability & Governance**
   - Ensure the clinic AI assistant degrades gracefully when upstream LLM providers are slow or unavailable, handles provider credentials securely with clean rotation, behaves consistently across replicas, and enforces controlled outbound access and observability.

---

## 3. Builder Deliverables

Submit your modernized solution on a clean branch/PR containing:

- **Modernized Kubernetes manifests** structured cleanly for `dev`, `staging`, and `prod` environments.
- **GitOps delivery configuration** (e.g., ArgoCD resources) managing all three environments with automated sync, pruning, and drift self-healing.
- **Persistent data and observability setup** supporting multi-replica workloads without state loss.
- **Automated CI validation workflow** checking manifest validity, environment rendering, secret hygiene, and deployment/security policies.
- **Operations & Rollback Runbook** covering environment promotion (`dev` → `staging` → `prod`), drift recovery, credential handling/rotation, and rolling back a bad release.

---

## 4. Breaker Verification

After Builders submit their work, a peer Breaker team will test the modernized setup against realistic failure and audit scenarios on a **live Kubernetes cluster managed by the GitOps controller** (e.g., local `kind`/`k3d` or a dedicated test cluster). Static manifest linting and schema validation alone do not satisfy Breaker verification.

1. **Out-of-Band Drift Injection:** Modify a live workload directly outside Git and verify that the GitOps controller detects the drift and reconciles it back to the declared state.
2. **Disruption & Restart Resilience:** Evict or restart running pods under load and verify that availability is maintained and newly created application data survives restarts.
3. **Bad Rollout & Rollback:** Introduce a broken change in a non-production environment and verify that healthy capacity is protected and that rollback cleanly restores a healthy, synced state.
4. **Security & Policy Audit:** Scan the repository and rendered manifests across all environments for credential leaks, insecure workload settings, unpinned artifacts, or improper exposure.
5. **Network Isolation Check:** Verify that internal services and data stores reject unauthorized traffic and only allow intended communication paths.
6. **AI Assistant Failure & Egress Check:** Simulate an unreachable or slow LLM provider and rotate credentials; verify graceful degradation without cascading gateway failures, consistent behavior across replicas, and controlled outbound access.

---

## 5. Exit Criteria

The engagement is complete when all of the following hold across `dev`, `staging`, and `prod`:

- [ ] All rendered manifests lint and pass strict Kubernetes schema validation with zero errors.
- [ ] Deployments are fully declarative and managed via GitOps with automated drift handling and a verified rollback path.
- [ ] Application data and observability state persist across pod restarts, and business services scale safely across multiple replicas.
- [ ] All workloads follow production reliability and security best practices (health checks, resource governance, availability protections, least-privilege execution, network isolation, and TLS-backed ingress).
- [ ] No plaintext secrets or hardcoded credentials exist in Git or rendered manifests, and CI enforces validation and policy gates automatically.
- [ ] The clinic AI assistant handles LLM provider outages, credential rotation, multi-replica scaling, and outbound access safely and observably.
- [ ] The solution passes all peer Breaker verification scenarios executed on a live GitOps-managed Kubernetes cluster.
