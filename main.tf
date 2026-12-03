resource "aws_vpc" "thisnet" {
    cidr_block = var.cidr
}
resource "aws_subnet" "thisnet_sub_1" {
    vpc_id = aws_vpc.thisnet.id
    cidr_block = "10.0.0.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
}
resource "aws_subnet" "thisnet_sub_2" {
    vpc_id = aws_vpc.thisnet.id
    cidr_block = "10.0.1.0/24"
    availability_zone = "us-east-1b"
    map_public_ip_on_launch = true
}
resource "aws_internet_gateway" "thisnet_igw" {
    vpc_id = aws_vpc.thisnet.id
}
resource "aws_route_table" "thisnet_RT" {
    vpc_id = aws_vpc.thisnet.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.thisnet_igw.id
    }
}
resource "aws_route_table_association" "thisnet_rta1" {
    subnet_id = aws_subnet.thisnet_sub_1.id
    route_table_id = aws_route_table.thisnet_RT.id
  
}
resource "aws_route_table_association" "thisnet_rta2" {
    subnet_id = aws_subnet.thisnet_sub_2.id
    route_table_id = aws_route_table.thisnet_RT.id
  
}

resource "aws_security_group" "thisnet_SG" {
  name        = "thisnet_SG"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.thisnet.id

  tags = {
    Name = "allow_tls"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4_http" {
  security_group_id = aws_security_group.thisnet_SG.id
  cidr_ipv4         = var.ip_range
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4_ssh" {
  security_group_id = aws_security_group.thisnet_SG.id
  cidr_ipv4         = var.ip_range
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.thisnet_SG.id
  cidr_ipv4         = var.ip_range
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_s3_bucket" "example" {
  bucket = "my-tf-example-105-bucket"
}


resource "aws_instance" "example_server_1" {
  ami           = "ami-0b6d9d3d33ba97d99"
  instance_type = "t2.micro"

  tags = {
    Name = "terrafrm_ec2"
  }
  vpc_security_group_ids = [aws_security_group.thisnet_SG.id]
  subnet_id = aws_subnet.thisnet_sub_1.id
  user_data = base64encode(file("mydata.sh"))
}

resource "aws_instance" "example_server_2" {
  ami           = "ami-0b6d9d3d33ba97d99"
  instance_type = "t2.micro"

  tags = {
    Name = "terrafrm_ec21"
  }
  vpc_security_group_ids = [aws_security_group.thisnet_SG.id]
  subnet_id = aws_subnet.thisnet_sub_2.id
  user_data = base64encode(file("mydata1.sh"))
}