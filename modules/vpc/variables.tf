variable "name_prefix" {
  type        = string
  description = "Prefix used for naming VPC resources"
}

variable "tags" {
  type        = map(string)
  description = "Common tags applied to VPC resources"
  default     = {}
}

variable "vpc_cidr_block" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "subnets" {
  description = "Subnet configurations"

  type = map(object({
    cidr              = string
    availability_zone = string
    tier              = string
  }))

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) :
      contains(keys(local.route_tables), subnet.tier)
    ])
    error_message = "Subnet tier must be one of: ${join(", ", keys(local.route_tables))}."
  }

  validation {
    condition = anytrue([
      for subnet in values(var.subnets) :
      subnet.tier == "public"
    ])

    error_message = "At least one public subnet must be configured."
  }
}