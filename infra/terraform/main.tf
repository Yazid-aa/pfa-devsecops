terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "cloud" {
  name = "cloud-net"
}

resource "docker_image" "app" {
  name = "pfa-app-cloud:1.0"
  build {
    context = "${path.module}/../../app"
  }
}

resource "docker_container" "app" {
  name       = "cloud-app"
  image      = docker_image.app.image_id
  privileged = false

  networks_advanced {
    name = docker_network.cloud.name
  }

  ports {
    internal = 5000
    external = 5002
  }
}
