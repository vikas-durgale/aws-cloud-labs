output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if var.subnets[key].tier == "public"
  ]
}

output "app_subnet_ids" {
  description = "IDs of app subnets"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if var.subnets[key].tier == "app"
  ]
}

output "db_subnet_ids" {
  description = "IDs of db subnets"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if var.subnets[key].tier == "db"
  ]
}