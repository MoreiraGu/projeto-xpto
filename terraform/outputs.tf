# ip
output "ip_publico" {
  value = aws_eip.ip.public_ip
}

# servidor
output "id_instancia" {
  value = aws_instance.servidor.id
}

# meu ip
output "seu_ip_liberado" {
  value = local.meu_ip
}

# ssh
output "ssh_admxpto" {
  value = "ssh -i ..\\xpto.pem admxpto@${aws_eip.ip.public_ip}"
}

# intranet
output "url_intranet" {
  value = "http://${aws_eip.ip.public_ip}  (usuario: funcionario)"
}

# senhas
output "senha_intranet" {
  value     = random_password.intranet.result
  sensitive = true
}

output "senha_ftp" {
  value     = random_password.ftp.result
  sensitive = true
}

output "senha_db" {
  value     = random_password.db.result
  sensitive = true
}
