terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "= 0.260.0"
    }
  }
}

provider "yandex" {
  zone = "ru-central1-a"
}

variable "ssh_ip" {
  type = string
  validation {
    condition     = can(cidrnetmask("${var.ssh_ip}/32"))
    error_message = "Укажите IPv4 без маски."
  }
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/cloud-hw4.pub"
}
