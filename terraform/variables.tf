# regiao
variable "regiao" {
  type    = string
  default = "us-east-1"
}

# nome
variable "nome" {
  type    = string
  default = "xpto-tf"
}

# maquina
variable "tipo_instancia" {
  type    = string
  default = "t3.micro"
}

# chave
variable "chave_publica" {
  type    = string
  default = "xpto.pub"
}

# meu ip
variable "meu_ip" {
  type    = string
  default = ""
}

# so vpn
variable "so_vpn" {
  type    = bool
  default = true
}

# porta 80
variable "abrir_porta_80" {
  type    = bool
  default = true
}
