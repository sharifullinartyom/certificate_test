output "builder_ip" {
  value = yandex_compute_instance.vms["builder"].network_interface.0.nat_ip_address
}

output "deployer_ip" {
  value = yandex_compute_instance.vms["deployer"].network_interface.0.nat_ip_address
}
