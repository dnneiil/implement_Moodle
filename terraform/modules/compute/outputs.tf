# TODO: outputs do módulo compute

output "public_ip" {
  description = "IP público da instância EC2"
  value       = aws_instance.moodle.public_ip
}

output "public_dns" {
  description = "DNS público da instância EC2"
  value       = aws_instance.moodle.public_dns
}
