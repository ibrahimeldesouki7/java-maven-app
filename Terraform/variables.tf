variable vpc_cidr_block {
  default = "10.0.0.0/16"
}

variable subnet_cidr_block {
  default = "10.0.10.0/24"
}

variable avail_zone {
  default = "eu-central-1a"
}

variable env_prefix {
  default = "dev"
}

variable my_ip {
  default = "0.0.0.0/0"
}

variable instance_type {
  default = "t3.micro"
}

variable region {
  default = "eu-central-1"
}

variable jenkins_ip {
  default = "3.121.237.74/32"
}

variable image_name {
  default = ["al2023-ami-*-x86_64"]
}