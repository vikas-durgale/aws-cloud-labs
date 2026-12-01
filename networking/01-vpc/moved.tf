moved {
  from = aws_vpc.lab
  to   = module.vpc.aws_vpc.this
}

moved {
  from = aws_internet_gateway.lab
  to   = module.vpc.aws_internet_gateway.this
}

moved {
  from = aws_subnet.subnets
  to   = module.vpc.aws_subnet.this
}

moved {
  from = aws_eip.lab
  to   = module.vpc.aws_eip.this
}

moved {
  from = aws_nat_gateway.lab
  to   = module.vpc.aws_nat_gateway.this
}

moved {
  from = aws_route_table.lab
  to   = module.vpc.aws_route_table.this
}

moved {
  from = aws_route.public
  to   = module.vpc.aws_route.public
}

moved {
  from = aws_route.private_app
  to   = module.vpc.aws_route.private_app
}

moved {
  from = aws_route_table_association.lab
  to   = module.vpc.aws_route_table_association.this
}