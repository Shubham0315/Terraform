variable "ami_value" {
  description = "The AMI to use for the instance"
  type        = string
}

variable "instance_type_value" {
  description = "The instance type to use"
  type        = string
}

variable "subnet_id_value" {
  description = "The subnet ID to launch the instance in"
  type        = string
  default     = ""
}
