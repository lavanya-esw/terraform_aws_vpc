resource "aws_vpc_peering_connection" "default"{
    count = var.is_peering_required ? 1 : 0
    peer_vpc_id = data.aws_vpc.vpc_id.id ##acceptor
    vpc_id = aws_vpc.main.id ##requestor
    
    accepter {
        allow_remote_vpc_dns_resolution = true
    }

    requester {
        allow_remote_vpc_dns_resolution = true
    }

    auto_accept = true

  tags = merge(
    var.subnet_tags,
    {
        Name = "${var.project_name}-default"
    }
  )
}

resource "aws_route" "accepter_to_requestor" {  
    count = var.is_peering_required ? 1 : 0
    route_table_id = data.aws_route_table.main.id
    destination_cidr_block = var.vpc_cidr
    vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

resource "aws_route" "requestor_to_acceptor" {  
    count = var.is_peering_required ? 1 : 0
    route_table_id = aws_route_table.public.id
    destination_cidr_block = data.aws_vpc.vpc_id.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}