job "nginx" {
  type = "service"

  group "nginx" {
    count = 1

    network {
      port "http" {
        static = 8080
        to     = 80      # <-- maps host 8080 to container's port 80 (nginx's default)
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