# Export the VPC ID from the networking module
output "vpc_id" {
  description = "ID of the main VPC"
  value       = module.networking.vpc_id
}

# Export public subnet IDs
output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.networking.public_subnet_ids
}

# Export private application subnet IDs
output "private_app_subnet_ids" {
  description = "IDs of private application subnets"
  value       = module.networking.private_app_subnet_ids
}

# Export private database subnet IDs
output "private_db_subnet_ids" {
  description = "IDs of private database subnets"
  value       = module.networking.private_db_subnet_ids
}

# Export Internet Gateway ID
output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.networking.internet_gateway_id
}

# Export NAT Gateway ID
output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = module.networking.nat_gateway_id
}

# Export S3 Gateway Endpoint ID
output "s3_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint"
  value       = module.networking.s3_endpoint_id
}


# Export the ALB Security Group ID
output "alb_security_group_id" {
  description = "ID of the ALB Security Group"
  value       = module.security.alb_security_group_id
}

# Export the EC2 Security Group ID
output "ec2_security_group_id" {
  description = "ID of the EC2 Security Group"
  value       = module.security.ec2_security_group_id
}

# Export the RDS Security Group ID
output "rds_security_group_id" {
  description = "ID of the RDS Security Group"
  value       = module.security.rds_security_group_id
}
