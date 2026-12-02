# meu ip
data "http" "meu_ip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  meu_ip = var.meu_ip != "" ? var.meu_ip : "${chomp(data.http.meu_ip.response_body)}/32"
}

# ubuntu
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# rede
data "aws_vpc" "padrao" {
  default = true
}

# senhas
resource "random_password" "ftp" {
  length  = 16
  special = false
}

resource "random_password" "intranet" {
  length  = 16
  special = false
}

resource "random_password" "db" {
  length  = 20
  special = false
}

resource "random_password" "db_root" {
  length  = 20
  special = false
}

# chave
resource "aws_key_pair" "chave" {
  key_name   = "${var.nome}-chave"
  public_key = file(var.chave_publica)
}

# firewall
resource "aws_security_group" "firewall" {
  name        = "${var.nome}-sg"
  description = "Firewall do servidor XPTO"
  vpc_id      = data.aws_vpc.padrao.id

  dynamic "ingress" {
    for_each = var.so_vpn ? [] : [
      { nome = "SSH e SFTP", de = 22, ate = 22 },
      { nome = "FTP comandos", de = 21, ate = 21 },
      { nome = "FTP passivo", de = 40000, ate = 40100 },
    ]
    content {
      description = ingress.value.nome
      from_port   = ingress.value.de
      to_port     = ingress.value.ate
      protocol    = "tcp"
      cidr_blocks = [local.meu_ip]
    }
  }

  ingress {
    description = "VPN WireGuard"
    from_port   = 51820
    to_port     = 51820
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  dynamic "ingress" {
    for_each = var.abrir_porta_80 && !var.so_vpn ? [1] : []
    content {
      description = "Intranet HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [local.meu_ip]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.nome}-sg" }
}

# ip
resource "aws_eip" "ip" {
  domain = "vpc"
  tags   = { Name = "${var.nome}-ip" }
}

# servidor
resource "aws_instance" "servidor" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.tipo_instancia
  key_name               = aws_key_pair.chave.key_name
  vpc_security_group_ids = [aws_security_group.firewall.id]

  root_block_device {
    volume_size = 12
    volume_type = "gp3"
  }

  user_data_base64 = base64gzip(templatefile("${path.module}/scripts/setup.sh.tftpl", {
    ip_publico     = aws_eip.ip.public_ip
    senha_ftp      = random_password.ftp.result
    senha_intranet = random_password.intranet.result
    senha_db       = random_password.db.result
    senha_db_root  = random_password.db_root.result
  }))

  user_data_replace_on_change = true

  lifecycle {
    ignore_changes = [user_data_base64, ami]
  }

  tags = { Name = "${var.nome}-servidor" }
}

# ip no servidor
resource "aws_eip_association" "ip" {
  instance_id   = aws_instance.servidor.id
  allocation_id = aws_eip.ip.id
}
