variable "image" {
  description = "The web server image every container uses."
  type        = string
  default     = "nginx:1.29-alpine"
}

variable "dev_web_count" {
  description = "How many web servers dev gets."
  type        = number
  default     = 2
}

variable "dev_port" {
  description = "The port on dockerlab where dev's front door listens."
  type        = number
  default     = 8090
}

variable "staging_web_count" {
  description = "How many web servers staging gets."
  type        = number
  default     = 1
}

variable "staging_port" {
  description = "The port on dockerlab where staging's front door listens."
  type        = number
  default     = 8091
}
