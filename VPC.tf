provider "aws" {
	region = "us-east1"
}

resource "aws_vpc" "vpc" {
	cidr_block = "10.0.0.0/16"
	enable_dns_hostnames = true
}

resource "aws_subnet" "public" {
	vpc_id = aws_vpc.vpc.id
	cidr_block = "10.0.0.0/24"
	availability_Zone = "us-east1"
}

resource "aws_subnet" "private" {
	vpc_id = aws_vpc.vpc.id
	cidr_block = "10.0.0.0/24"
	availability_Zone = "us-east1"
}

resource "aws_internet_gateway" "igw" {
	vpc_id = aws_vpc.vpc.id
}

resource "aws_route_table" "rt_public" {
	vpc_id = aws_vpc.vpc.id
	
	route {
		cidr_block = "0.0.0.0/0"
		gateway_id = aws_internet_gateway.igw.id
	}
}


resource "aws_Security_group" "sg" {
	name = "sg"
	vpc_id = aws_vpc.vpc.id
	
	ingress {
		description = "SSH"
		from_port = 22
		to_port = 22
		protocol = "tcp"
		cidr_block = ["0.0.0.0/0"]
	}
}
