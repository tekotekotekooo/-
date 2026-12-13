resource "yandex_compute_instance" "vm" {
  name        = "hw4-vm"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = "fd8ras32om01f74mlkhd"
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.security.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(var.public_key_path))}"
  }
}

output "vm_public_ip" {
  value = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}

output "vm_private_ip" {
  value = yandex_compute_instance.vm.network_interface[0].ip_address
}
