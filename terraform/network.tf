# ---------------------------------------------------------------------------
# Networking
#
# The challenge does not require a custom VPC, and a custom VPC with private
# subnets would drag in a NAT Gateway (~$32/month). We use the account's
# default VPC and its first default subnet: zero extra cost, and the instance
# still gets a public IP so Ansible can reach it over SSH.
# ---------------------------------------------------------------------------

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "HTTP from the internet, SSH from the operator only"
  vpc_id      = data.aws_vpc.default.id

  tags = { Name = "${var.project_name}-web-sg" }
}

# Rules are standalone resources, not inline blocks. Inline blocks force the
# whole security group to be replaced on every edit; standalone rules do not.
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP from the public internet"
  cidr_ipv4         = var.http_ingress_cidr
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id
  description       = "SSH for Ansible, operator IP only"
  cidr_ipv4         = var.ssh_ingress_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.web.id
  description       = "All outbound: apt, S3, SSM"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
