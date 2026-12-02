module "vpc" {
  source = "../../modules/vpc"

  name_prefix    = local.name_prefix
  tags           = local.common_tags
  vpc_cidr_block = var.vpc_cidr_block
  subnets        = var.subnets
}