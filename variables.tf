variable "vpc_cidr"{
    type = string
}

variable "project_name"{
    type  = string
}

variable "environment"{
    type = string

}

variable "vpc_tags" {
    type = map
    default = {}
  
}

variable "gw_tags"{
    type = map
    default = {}
}

variable "public_subnet_cidr"{
    type = list
}
variable "private_subnet_cidr"{
    type = list
}
variable "database_subnet_cidr"{
    type = list
}

variable "subnet_tags" {
    type = map 
    default = {} 
}

variable "is_peering_required"{
    type = bool

}


