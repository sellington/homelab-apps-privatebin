job "privatebin" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 3

    network {
      port "http" {
        to = 8080
      }
    }

    task "server" {
      driver = "docker"

      config {
        image = "privatebin/nginx-fpm-alpine:latest"
        ports = ["http"]
        volumes = [
          "/mnt/storage/privatebin:/srv/data"
        ]
      }

      env {
        TZ     = "America/New_York"
        PHP_TZ = "America/New_York"
      }
      
      # Run as user 1000:1000 to match volume permissions
      user = "1000:1000"

      service {
        name = "privatebin"
        port = "http"
        tags = [
          # Enable Traefik
          "traefik.enable=true",
          
          # Internal Domain
          "traefik.http.routers.privatebin-internal.rule=Host(`bin.lab.sellingtron.com`)",
          "traefik.http.routers.privatebin-internal.entrypoints=websecure",
          "traefik.http.routers.privatebin-internal.tls.certresolver=letsencrypt",
          
          # External Domain
          "traefik.http.routers.privatebin-external.rule=Host(`bin.sellingtron.com`)",
          "traefik.http.routers.privatebin-external.entrypoints=websecure",
          "traefik.http.routers.privatebin-external.tls.certresolver=letsencrypt"
        ]
      }

      resources {
        cpu    = 200
        memory = 512
      }
    }
  }
}
