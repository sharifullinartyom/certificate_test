data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

locals {
  vms = {
    builder = {
      cores  = 2
      memory = 2
      disk   = 15
    }
    deployer = {
      cores  = 2
      memory = 2
      disk   = 15
    }
  }

  sg_ids = {
    builder  = [yandex_vpc_security_group.vms.id]
    deployer = [yandex_vpc_security_group.vms.id, yandex_vpc_security_group.deployer_web.id]
  }

}

resource "yandex_vpc_network" "main" {
  name = "jenkins-net"
}

resource "yandex_vpc_subnet" "main" {
  name           = "jenkins-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_security_group" "vms" {
  name       = "jenkins-vms-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "deployer_web" {
  name       = "deployer-web-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    description    = "Tomcat"
    port           = 8080
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance" "vms" {
  for_each    = local.vms
  name        = each.key
  hostname    = each.key
  zone        = var.zone
  platform_id = "standard-v3"

  resources {
    cores  = each.value.cores
    memory = each.value.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = each.value.disk
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    nat                = true
    security_group_ids = local.sg_ids[each.key]
  }

  metadata = {
    user-data = <<-CLOUD_INIT
      #cloud-config
      datasource:
        Ec2:
          strict_id: false
      users:
        - name: user1
          groups: sudo
          shell: /bin/bash
          sudo: 'ALL=(ALL) NOPASSWD:ALL'
          ssh_authorized_keys:
            - ${var.ssh_public_key}
    CLOUD_INIT
  }
}

output "vms" {
  value = {
    for name, vm in yandex_compute_instance.vms : name => {
      internal_ip = vm.network_interface[0].ip_address
      external_ip = vm.network_interface[0].nat_ip_address
    }
  }
}
