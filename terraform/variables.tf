variable "yc_sa_key_file" {
  type      = string
  sensitive = true
}

variable "yc_cloud_id" {
  type      = string
  sensitive = true
}

variable "yc_folder_id" {
  type      = string
  sensitive = true
}

variable "zone" {
  type    = string
  default = "ru-central1-d"
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

