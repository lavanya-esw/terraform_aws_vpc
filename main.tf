# vpc creation
resource "aws_vpc" "main"{
    cidr_block = var.vpc_cidr
     instance_tenancy = "default"
     enable_dns_hostnames = true

     tags = merge(
        var.vpc_tags,
        {
            Name = local.common_name
        }
     )
}

#create Internet gateway
resource "aws_internet_gateway" "main"{
    vpc_id = aws_vpc.main.id

    tags = merge(
        var.gw_tags,
        {
            Name = local.common_name
        }
     )
}

# public subnet

resource "aws_subnet" "public"{
    count = length(var.public_subnet_cidr)
    vpc_id = aws_vpc.main.id
    cidr_block = var.public_subnet_cidr[count.index]
    availability_zone = local.availability_zone_name[count.index]
    map_public_ip_on_launch = true

    tags= merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-public-${local.availability_zone_name[count.index]}"
        }

    )
}

resource "aws_subnet" "private" {
    count = length(var.private_subnet_cidr)
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_subnet_cidr[count.index]
    availability_zone = local.availability_zone_name[count.index]
    tags= merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-private-${local.availability_zone_name[count.index]}"
        }

    )
}

resource "aws_subnet" "database" {
    count = length(var.database_subnet_cidr)
    vpc_id = aws_vpc.main.id
    cidr_block = var.database_subnet_cidr[count.index]
    availability_zone = local.availability_zone_name[count.index]
    tags= merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-database-${local.availability_zone_name[count.index]}"
        }

    )
}

# route table ccreation

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.main.id
    tags = merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-public"
        }
    )
  
}
resource "aws_route_table" "private" {
    vpc_id = aws_vpc.main.id
    tags = merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-private"
        }
    )
  
}
resource "aws_route_table" "database" {
    vpc_id = aws_vpc.main.id
    tags = merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-database"
        }
    )
}

# adding routes to public route table

resource "aws_route" "public" {
    route_table_id = aws_route_table.public.id
    destination_cidr_block    = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  
}

# create elastic ip

resource "aws_eip" "eip"{
    domain = "vpc"
    tags = merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-elatsticIP"
        }
    )
}

# create NAT gateway
resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.eip.id
    subnet_id = aws_subnet.public[0].id
    tags = merge(
        var.subnet_tags,
        {
            Name = "${local.common_name}-nat"
        }
    )
    depends_on = [ aws_internet_gateway.main ]
}

# adding routes to privtae and database ruote tables

resource "aws_route" "private" {
    route_table_id = aws_route_table.private.id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  
}

resource "aws_route" "database" {
    route_table_id = aws_route_table.database.id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
}

# route table subnet association

resource "aws_route_table_association" "public" {
    count = length(var.public_subnet_cidr)
    subnet_id      = aws_subnet.public[count.index].id
    route_table_id = aws_route_table.public.id
}

# resource "aws_route_table_association" "public" {
#   count = length(var.public_subnet_cidrs)
#   subnet_id      = aws_subnet.public[count.index].id
#   route_table_id = aws_route_table.public.id
# }
resource "aws_route_table_association" "database" {
    count = length(var.database_subnet_cidr)
    subnet_id      = aws_subnet.database[count.index].id
    route_table_id = aws_route_table.database.id
}
resource "aws_route_table_association" "private" {
    count = length(var.private_subnet_cidr)
    subnet_id      = aws_subnet.private[count.index].id
    route_table_id = aws_route_table.private.id
}