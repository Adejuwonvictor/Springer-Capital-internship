# Datadog Evaluation for Glynac — Findings & Recommendation

**Author:** Victor, Glynac Engineering Intern
**Status:** Recommendation
**Scope:** Evaluate Datadog (free tier, 14-day Pro trial, Pro, Enterprise, Datadog for Startups) for observability across `Glynac_service`, `Correlation-Agent`, `EMoney-Advisor`, `sec-ingestion`, and the Nomad/Consul infrastructure.

---

## Task & Setup Process

This was a self-directed evaluation as part of my internship at Glynac. I pulled the task from our Jira board, signed up for Datadog, and worked through the onboarding myself to understand what the platform feels like before recommending anything to the team.

### My environment

I worked out of **GitHub Codespaces** rather than my personal machine. My laptop doesn't have the resources to comfortably run the Datadog Agent alongside the other dev tooling I need, and Codespaces gives me a clean Linux environment that I can spin up and tear down on demand. The tradeoff is that anything I run inside Codespaces only lives as long as the codespace is running — once it shuts down, the host goes with it. That's fine for evaluating a SaaS platform, but it does mean a normal install-and-leave-it-running approach doesn't work the way it would on a real server.

### What I did

1. **Created a Datadog account** on the free tier (no credit card). This is the "5 hosts, 1-day metric retention" tier — enough to validate the integration story, not enough to do real monitoring.
2. **Picked Docker as the deployment method** during the Datadog onboarding flow. Datadog gives you a choice of install paths (host, Docker, Kubernetes, etc.) and the Docker option matched both my Codespaces environment and how Glynac will deploy the agent against Nomad in production.
3. **Ran the `docker run` command Datadog generated for me.** The onboarding screen produced a one-liner with the right flags pre-filled — API key, site (`datadoghq.com`), volume mounts, and the DogStatsD/APM ports. I copied and pasted it into the Codespaces terminal as-is. No custom flags.
4. **Confirmed the agent was reporting** by checking the Datadog UI — I could see the Docker container's host metrics (CPU, memory, network) flowing into the Infrastructure list. That confirmed the integration path works end-to-end: agent → Datadog backend → UI.
5. **Disconnected** (the Codespace tore down) once I'd validated the setup. I did not try to keep the agent running long-term — that wasn't the point of this exercise, and the free tier's 1-day retention wouldn't have given me anything to look at the next day anyway.

### What this proved

- The Datadog onboarding flow is straightforward — account creation, agent install, first metric in the UI takes under 15 minutes, and the generated `docker run` command Just Works.
- Docker-based deployment is viable for our environment and matches how we'd deploy the agent in Glynac's Nomad cluster.
- I got firsthand experience with what the free tier actually feels like, which informs the recommendation below: it's fine for "is the integration working" and nothing else.

### What I couldn't test on the free tier

- APM / distributed tracing (gated — needs the Pro trial)
- Log management and indexing (gated — needs the Pro trial)
- Anything beyond basic infrastructure metrics (memory, CPU, disk, network)
- Anything beyond 24 hours of historical data

That's why the findings below are based partly on my hands-on experience and partly on the published capabilities of each tier.

---

## TL;DR

**Adopt Pro (annual) after running the 14-day Pro trial to baseline real usage.** The free tier is not viable for our stack. The trial should be used to measure actual host count, log volume, and custom-metric count, then we convert to annual Pro at day 15. If Glynac qualifies for Datadog for Startups, apply there first — it covers the same Pro tier with up to $100k in credits for a year and is strictly better than paying out of pocket.

---

## What I Evaluated

| Option | Cost | What you get | Verdict |
|---|---|---|---|
| **Free tier** | $0 | 5 hosts, 1-day metric retention, integrations, dashboards, alerts. **No APM, no log management, no security products.** | Not viable. |
| **14-day Pro trial** | $0 for 14 days, then auto-converts to Pay-As-You-Go | Full Pro feature set, unlimited hosts, APM, log management, 15-month metrics, all 1,000+ integrations. | Use it. Cancel or convert at day 15. |
| **Pro (annual)** | ~$15/host/mo infra + $31/host/mo APM + log/index usage | Same as trial, with annual pricing (30–55% cheaper than PAYG) and contractual data protection. | **Recommended starting tier.** |
| **Enterprise (annual)** | Custom, typically $23–$34/host/mo for infra | Adds SSO/SAML, SCIM, custom RBAC, IP allowlist, governance console, higher custom-metric allotment. | Adopt later if compliance requires it. |
| **Datadog for Startups** | Free for 1 year, up to $100k credits | Full platform, same as Pro/Enterprise, no watered-down tier. Requires Series A or earlier. | **Best deal if Glynac qualifies.** |

---

## Findings

### 1. The free tier cannot cover our stack

Mapping Datadog's free tier to Glynac's components:

- **`Glynac_service`, `Correlation-Agent`, `EMoney-Advisor`** — Need APM for distributed tracing and request correlation. The free tier has no APM at all.
- **`sec-ingestion`** — A security ingestion pipeline produces high log volume and needs log indexing, search, and alerting. The free tier has no log management.
- **Nomad/Consul infrastructure** — Integrations work on the free tier, but 1-day metric retention makes post-incident review impossible, and the 5-host cap is below our floor (Nomad servers + Consul servers + service replicas).

**Conclusion:** the free tier is suitable for a single dev box, not a production stack.

### 2. The 14-day Pro trial is the right evaluation tool

The trial gives us the full Pro feature set for two weeks, with no functional gating. What it does **not** give us:

- SSO/SAML or SCIM (Enterprise-only)
- Dedicated support with SLA (only community/email)
- Any buffer past day 15

**Important:** the trial auto-converts to Pay-As-You-Go on day 15 and charges the card on file. We must either convert intentionally to annual Pro or cancel before the trial ends.

### 3. The pricing cliff is in log indexing, not hosts

Pro pricing has three cost drivers, in order of risk for us:

| Driver | Risk for Glynac |
|---|---|
| **Log indexing** (~$1.70/M events at 15-day retention) | Highest. `sec-ingestion` plus four services will produce steady log volume. Indexing all of it for 15 days could reach 4 figures/month. |
| **APM indexed spans** (1M spans/host included, $1.70/M over) | Medium. Depends on traffic per service. |
| **Infrastructure + APM hosts** ($15 + $31/host/mo) | Lowest. Predictable. |

The mitigation is standard FinOps: keep 15-day indexing only for error/audit/critical channels, and send high-volume access logs through Flex Logs (long-tail, $0.05/M stored) or archive-only. This is the same pattern Datadog publishes as a best practice.

### 4. Nomad/Consul integration is well-supported

Datadog's Nomad integration is mature (telemetry stanza + DogStatsD, standard cluster metrics). The Consul integration covers service health, Raft leadership, Serf events, and DNS performance. NPM (Network Performance Monitoring) covers Consul service mesh via Envoy. The HashiCorp Tech Partner page confirms first-party support. No blockers on the infra side.

### 5. SSO/SAML is the Enterprise trigger

If `sec-ingestion` touches anything that needs SOC 2, HIPAA, or basic SSO enforcement, Pro won't satisfy that requirement — SAML is Enterprise-only. This is the most likely reason we'd skip past Pro.

---

## Recommendation

**Adopt Pro (annual) for Glynac, with the 14-day Pro trial as the immediate next step.**

### Why Pro, not free

- The free tier has no APM and no log management, which are the two products we need most given `Correlation-Agent` and `sec-ingestion`.
- 1-day metric retention is below the threshold for any post-incident review of Nomad or Consul behavior.

### Why Pro, not Enterprise (yet)

- Pro covers all five of our observability products (Infrastructure, APM, Logs, Nomad/Consul integrations, basic security).
- Enterprise adds SSO/SAML, custom RBAC, and higher custom-metric allotments. We should adopt these only when there's a concrete compliance or scale trigger, not preemptively.

### Why the trial first

- It validates the Nomad/Consul integrations on our actual cluster before we commit budget.
- It gives us real numbers (host count, log GB/day, indexed span count, custom metric count) so we can project the first invoice with confidence instead of guessing.
- It is the only way to discover the FinOps optimizations (which log channels deserve 15-day indexing vs archive-only) before we are paying for the wrong indexing tier.

### Why annual, not Pay-As-You-Go

- Annual pricing is 30–55% lower than PAYG across the board.
- PAYG exists to bill you for overages you didn't anticipate. Going straight to PAYG after a trial means we pay the trial tax for the first month and learn nothing.
- Annual contracts include contractual data handling terms, which matter for `sec-ingestion`.

### If Glynac qualifies for Datadog for Startups

Apply before signing anything. The program covers the full platform (same as Pro/Enterprise) with up to $100k in credits for the first year, requires Series A or earlier, and is strictly better than paying Pro rates. There is no reason not to apply if we're eligible.

---

## Proposed Rollout

| Step | Owner | When |
|---|---|---|
| 1. Sign up for the 14-day Pro trial; deploy Datadog Agent to one Nomad client and one Consul server first | Platform/Infra | Day 1 |
| 2. Instrument `Glynac_service`, `Correlation-Agent`, `EMoney-Advisor`, `sec-ingestion` for APM + log forwarding | Service owners | Days 2–5 |
| 3. Apply to Datadog for Startups in parallel (no downside) | Whoever owns the budget | Days 1–3 |
| 4. Track four numbers daily: total hosts, log ingest GB/day, indexed log events/day, custom metric count | Whoever owns the trial | Days 1–14 |
| 5. Build dashboards for Nomad allocations, Consul Raft leadership, and the four service SLOs | Whoever owns the trial | Days 7–14 |
| 6. Day 13 — decide: convert to annual Pro, export + cancel, or pivot to a different platform | Decision-maker | Day 13 |
| 7. If converting, choose log retention strategy (15-day index for critical, 3-day for access, Flex for the rest) and document it | Whoever owns the trial | Day 14 |
| 8. Day 30 — review first real invoice, adjust sampling and indexing rules | Whoever owns the trial | Day 30 |

---

## Risks & Open Questions

- **Trial auto-conversion**: someone must own the cancel/convert decision on day 13. If we forget, the card on file gets charged at PAYG rates.
- **SSO/SAML gap**: if `sec-ingestion` is in scope for SOC 2 or any customer-facing security review, Pro won't satisfy that. Flag this with security before adopting.
- **Volume estimation**: the log-indexing line item is the only one that can move an order of magnitude based on application behavior. The 14-day trial exists specifically to remove this uncertainty — do not skip it.
- **HashiCorp stack version**: Nomad 1.6+ has the best telemetry support. Confirm our cluster version before assuming the integration will work without configuration.

---

## What I am not recommending

- **Adopting the free tier** — it does not cover our stack.
- **Skipping the trial and going straight to annual** — we'd be signing a contract without real usage data, which is how teams get surprised by $20k log bills.
- **Adopting Enterprise on day one** — no compliance requirement justifies the premium yet.

---

## Appendix: Reference Pricing (Sep 2025)

| Product | Annual | On-Demand |
|---|---|---|
| Infrastructure Pro (per host/mo) | $15 | $18 |
| APM (per host/mo, with infra) | $31 | $36 |
| Log ingestion (per GB) | $0.10 | $0.10 |
| Log indexing, 15-day (per 1M events) | $1.70 | $2.55 |
| Indexed APM spans overage (per 1M) | $1.70 | $2.55 |
| Custom metrics overage (per metric/mo) | $0.05 | — |

Pro trial auto-converts to on-demand rates unless converted to annual.