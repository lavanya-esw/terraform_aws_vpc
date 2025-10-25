output "vpc_id" {
    value = aws_vpc.main.id 
}

output "AZ"{
    value = data.aws_availability_zones.available
}