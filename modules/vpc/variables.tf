variable "name" {}
variable "vpc_cidr" { default = "10.0.0.0/16" }
variable "public_subnets" { type = map(string) }
variable "private_subnets" { type = map(string) }
