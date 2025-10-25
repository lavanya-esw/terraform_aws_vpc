# vpc creation
resource "aws_vpc" "main"{
    cidr_block = ""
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
    vpc_id = aws_vpc.maim.vpc_id

    tags = merge(
        var.gw_tags,
        {
            Name = local.common_name
        }
    )
}