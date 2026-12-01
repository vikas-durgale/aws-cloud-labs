locals {
  route_tables = {
    public = {
      name = "public-rt"
    }

    app = {
      name = "private-app-rt"
    }

    db = {
      name = "private-db-rt"
    }
  }

  public_subnet_keys = sort([
    for key, subnet in var.subnets :
    key if subnet.tier == "public"
  ])

  nat_subnet_key = local.public_subnet_keys[0]
}