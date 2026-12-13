# TODO (Part 1): the module inputs, each with a description and a type.
#
#   name        string. Validation: only lowercase letters, digits and "-", 2 to 20 characters.
#   cidr        string. Validation: a valid CIDR with a prefix length between /16 and /20.
#   az_count    number, default 2. Validation: 1 to 3.
#   enable_nat  bool, default false.
#
# Validation example:
#   validation {
#     condition     = can(cidrhost(var.cidr, 0))
#     error_message = "cidr must be a valid CIDR block."
#   }

variable "name" {
  description = "The name of environment, used in every resource name"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]{2,20}$", var.name))
    error_message = "The name must only contain lowercase letters, digits, and '-', anden 2 and 20 characters long."
  }
}

variable "cidr" {
  description = "Address range CIDR block of the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.cidr, 0)) && can(regex("/(1[6-9]|20)$", var.cidr))
    error_message = "cidr must be a valid CIDR block with a prefix between /16 and /20."
  }

}

variable "az_count" {
  description = "Number of availability zones to use"
  type        = number
  default     = 2
  validation {
    condition     = var.az_count >= 1 && var.az_count <= 3
    error_message = "az_count must be between 1 and 3."

  }
}

variable "enable_nat" {
  description = "Whether to create a NAT Gateway for private subnets"
  type        = bool
  default     = false
}

