resource "aws_route_table" "this" {
  for_each = local.route_tables
  vpc_id   = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.value.name}"
  })
}

resource "aws_route" "public" {
  route_table_id         = aws_route_table.this["public"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route" "private_app" {
  route_table_id         = aws_route_table.this["app"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this.id
}

resource "aws_route_table_association" "this" {
  for_each = var.subnets

  subnet_id = aws_subnet.this[each.key].id

  route_table_id = aws_route_table.this[each.value.tier].id
}