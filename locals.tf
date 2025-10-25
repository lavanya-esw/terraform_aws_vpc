locals{
    common_name = "${var.project_name}-${var.environment}"
    availability_zone_name =  slice(data.aws_availability_zones.available.names, 0, 2)

}