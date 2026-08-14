# Day 2 — Deploying Nginx on Nomad

Continuing from yesterday — today's goal was to actually get nginx running as a job on Nomad.

## Starting Nomad

Started Nomad in dev mode with `nomad agent -dev`. Good enough for testing locally, don't need a full cluster setup just to get something running.

## The job file

Wrote `nginx.hcl` to define the job — service type, one task group, one task running the `nginx:latest` Docker image via the docker driver. Also added a health check on the service block (`nginx-hc`) that just hits `/` every 5 seconds to confirm it's alive.

```hcl
job "nginx" {
  type = "service"
  group "nginx" {
    count = 1
    network {
      port "http" {
        static = 8080
        to     = 80
      }
    }
    service {
      name     = "nginx"
      port     = "http"
      provider = "nomad"
      check {
        name     = "nginx-hc"
        type     = "http"
        path     = "/"
        interval = "5s"
        timeout  = "2s"
      }
    }
    task "nginx" {
      driver = "docker"
      config {
        image = "nginx:latest"
        ports = ["http"]
      }
      resources {
        cpu    = 200
        memory = 128
      }
    }
  }
}
```

## Where I got stuck

First run, I only set `static = 8080` and didn't map it to the container's actual port. Nginx inside the container listens on port 80 by default, but Nomad had it exposed on 8080 with nothing pointing to 80 — so hitting the port just didn't work, nothing loaded.

Took me a bit to realize the fix wasn't on the nginx side at all, it was the port mapping in the `network` block. Added `to = 80` under the `http` port so Nomad knows to forward host port 8080 to the container's port 80. Once that was in place, the job ran and nginx was reachable on 8080.

Small thing, but a good reminder that `static` alone just claims a port — it doesn't map it to anything inside the container unless you tell it to.

## Result

Nginx is up and running as a Nomad job, reachable on port 8080. Health check passing too.