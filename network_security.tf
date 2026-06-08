locals {
  ssh_sg_name          = "${var.project_id}-ssh-sg"
  public_http_sg_name  = "${var.project_id}-public-http-sg"
  private_http_sg_name = "${var.project_id}-private-http-sg"
  common_tags = {
    Project = var.project_id
  }
}

# SSH Security Group
resource "aws_security_group" "ssh" {
  name        = local.ssh_sg_name
  description = "Allow SSH and ICMP from allowed IP ranges"
  vpc_id      = var.vpc_id

  tags = local.common_tags
}

resource "aws_security_group_rule" "ssh_ingress_ssh" {
  type              = "ingress"
  security_group_id = aws_security_group.ssh.id
  description       = "Allow SSH from allowed IP ranges"
  protocol          = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_blocks       = var.allowed_ip_range
}

resource "aws_security_group_rule" "ssh_ingress_icmp" {
  type              = "ingress"
  security_group_id = aws_security_group.ssh.id
  description       = "Allow ICMP from allowed IP ranges"
  protocol          = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_blocks       = var.allowed_ip_range
}

# Public HTTP Security Group
resource "aws_security_group" "public_http" {
  name        = local.public_http_sg_name
  description = "Allow HTTP on port 80 and ICMP from allowed IP ranges"
  vpc_id      = var.vpc_id

  tags = local.common_tags
}

resource "aws_security_group_rule" "public_http_ingress_http" {
  type              = "ingress"
  security_group_id = aws_security_group.public_http.id
  description       = "Allow HTTP from allowed IP ranges"
  protocol          = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = var.allowed_ip_range
}

resource "aws_security_group_rule" "public_http_ingress_icmp" {
  type              = "ingress"
  security_group_id = aws_security_group.public_http.id
  description       = "Allow ICMP from allowed IP ranges"
  protocol          = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_blocks       = var.allowed_ip_range
}

# Private HTTP Security Group
resource "aws_security_group" "private_http" {
  name        = local.private_http_sg_name
  description = "Allow HTTP on port 8080 and ICMP from the public HTTP security group"
  vpc_id      = var.vpc_id

  tags = local.common_tags
}

resource "aws_security_group_rule" "private_http_ingress_http" {
  type                     = "ingress"
  security_group_id        = aws_security_group.private_http.id
  description              = "Allow HTTP port 8080 from the public HTTP security group"
  protocol                 = "tcp"
  from_port                = 8080
  to_port                  = 8080
  source_security_group_id = aws_security_group.public_http.id
}

resource "aws_security_group_rule" "private_http_ingress_icmp" {
  type                     = "ingress"
  security_group_id        = aws_security_group.private_http.id
  description              = "Allow ICMP from the public HTTP security group"
  protocol                 = "icmp"
  from_port                = -1
  to_port                  = -1
  source_security_group_id = aws_security_group.public_http.id
}

# Attach security groups to the public instance
resource "aws_network_interface_sg_attachment" "public_ssh" {
  security_group_id    = aws_security_group.ssh.id
  network_interface_id = var.public_instance_eni_id
}

resource "aws_network_interface_sg_attachment" "public_http" {
  security_group_id    = aws_security_group.public_http.id
  network_interface_id = var.public_instance_eni_id
}

# Attach security groups to the private instance
resource "aws_network_interface_sg_attachment" "private_ssh" {
  security_group_id    = aws_security_group.ssh.id
  network_interface_id = var.private_instance_eni_id
}

resource "aws_network_interface_sg_attachment" "private_http" {
  security_group_id    = aws_security_group.private_http.id
  network_interface_id = var.private_instance_eni_id
}
