variable "yc_token" {
  type      = string
  sensitive = true
  default   = null
}

variable "yc_cloud_id" {
  type = string
}

variable "yc_folder_id" {
  type = string
}

variable "ssh_public_key" {
  type        = string
}

variable "zone" {
  type    = string
  default = "ru-central1-d"
}
