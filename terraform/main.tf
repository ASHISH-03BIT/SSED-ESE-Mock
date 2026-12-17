terraform {
  required_version = ">= 1.5.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app" {
  name = "taskflow-terraform-net"
  labels {
    label = "managed-by"
    value = "terraform-demo-v2"
  }
}

resource "docker_image" "frontend" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_container" "frontend" {
  name  = "taskflow-terraform-demo"
  image = docker_image.frontend.image_id
  ports {
    internal = 80
    external = 8088
  }
  networks_advanced {
    name = docker_network.app.name
  }
  labels {
    label = "managed-by"
    value = "terraform-demo-v2"
  }
}

output "app_url" {
  value       = "http://localhost:8088"
  description = "Local endpoint for the Terraform-managed demo container"
}
