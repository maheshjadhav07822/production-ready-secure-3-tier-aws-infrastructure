# Deploy the networking module for the development environment
module "networking" {
  source = "../../modules/networking"

  # Use the default VPC, subnet and Availability Zone configurations
  project_name = "secure-3-tier-dev"
}


# Deploy the security module
module "security" {
  source = "../../modules/security"

  project_name = "secure-3-tier-dev"
  vpc_id       = module.networking.vpc_id
}
