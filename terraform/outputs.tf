# ---------------------------------------------------------------------------
# Outputs + the Terraform -> Ansible handoff
#
# Terraform writes the Ansible inventory itself. That is the whole integration
# story: Terraform owns the facts (IP, bucket name, key path), Ansible consumes
# them. No copy-pasting IPs between tools.
# ---------------------------------------------------------------------------

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    public_ip        = aws_instance.web.public_ip
    private_key_path = abspath(local_sensitive_file.private_key.filename)
    s3_bucket        = aws_s3_bucket.assets.id
    aws_region       = var.aws_region
    instance_id      = aws_instance.web.id
  })
}

output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 of the web server."
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Public DNS name of the web server."
  value       = aws_instance.web.public_dns
}

output "website_url" {
  description = "Paste this into the challenge submission."
  value       = "http://${aws_instance.web.public_ip}"
}

output "s3_bucket_name" {
  description = "Asset bucket the instance role can read and write."
  value       = aws_s3_bucket.assets.id
}

output "iam_role_name" {
  description = "Role assumed by the instance."
  value       = aws_iam_role.web.name
}

output "ssh_command" {
  description = "Copy-paste SSH command."
  value       = "ssh -i ${local_sensitive_file.private_key.filename} ubuntu@${aws_instance.web.public_ip}"
}
