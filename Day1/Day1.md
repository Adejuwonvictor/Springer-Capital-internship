# Day 1 — VM Setup + Exploring Nomad

Task from my manager: set up a VM, deploy Nomad on it, and get a simple nginx instance running on Nomad. Didn't get all the way there today, so this is a "getting oriented" kind of entry.

## VM Setup

Went through the onboarding training docs first — there's a section on VMs and Nomad. 

## Reading up on Nomad

Before touching the install, I wanted to actually understand what Nomad is instead of just following commands blindly. Spent most of the day going through HashiCorp's official docs. A few things that stuck with me:

- Nomad and Terraform solve different problems — Terraform provisions infrastructure, Nomad schedules and runs workloads on top of infrastructure that already exists.
- Compared to Kubernetes, Nomad is a lot lighter. Kubernetes comes with a whole ecosystem of extra services baked in or expected around it; Nomad is more of a single binary that just does scheduling, which makes it simpler to reason about and operate.
- It's not locked into containers — it can run raw binaries, VMs, Java apps, and even manage GPU workloads. Kubernetes is much more container-first.
- Compared to ECS, Nomad isn't tied to AWS, so it's more portable if you're not all-in on one cloud.
- Interestingly, Nomad and Kubernetes aren't strictly either/or — some setups actually run them side by side, using Nomad for the workload types Kubernetes isn't great at.

Honestly this comparison stuff took longer than I expected, but it made a lot more sense than just installing it blind.

## Installing Nomad

Docs alone weren't clicking for the actual install, so I ended up watching a YouTube walkthrough alongside the official docs and got Nomad installed that way.

## Where I stopped

Ran out of time before I could get to the nginx deployment. That's the first thing on the list for tomorrow — deploy a simple nginx job on Nomad and see if the setup actually works end to end.