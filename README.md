# Projeto XPTO - Redes de Computadores

Servidor Ubuntu 24.04 na AWS criado com Terraform. No primeiro boot o servidor se configura sozinho com:

- SSH com chave, sem login de root e com fail2ban
- SFTP com chroot e FTP com TLS (vsftpd)
- Intranet em Docker: nginx balanceando dois servidores PHP (web1 e web2) com banco MariaDB
- VPN WireGuard com dois perfis (interno com acesso total, externo so com a intranet)
- Firewall UFW e Security Group liberando apenas a porta da VPN

## Estrutura

```
terraform/
  versions.tf          providers e regiao
  variables.tf         valores ajustaveis
  main.tf              senhas, chave, security group, ip fixo e instancia
  outputs.tf           ip e senhas
  scripts/setup.sh.tftpl   script do primeiro boot
intranet/
  docker-compose.yml   proxy, web1, web2 e db
  imagem/Dockerfile    imagem php + apache + pdo_mysql
  app/                 paginas da intranet
```

## Como usar

1. Configurar a credencial da AWS em `~/.aws/credentials`
2. Gerar a chave publica a partir da sua chave privada:

```
ssh-keygen -y -f minha-chave.pem > terraform/xpto.pub
```

3. Criar a infraestrutura:

```
cd terraform
terraform init
terraform plan
terraform apply
```

4. Ver o ip e as senhas:

```
terraform output
terraform output -raw senha_intranet
```

Com `so_vpn = true` (padrao) o acesso ao servidor e feito somente pela VPN, em `10.8.0.1`. Os perfis ficam em `/home/admxpto/vpn/` no servidor.

Para liberar o acesso direto pelo seu IP:

```
terraform apply -var so_vpn=false
```

## Comandos da intranet

```
cd /opt/intranet
docker compose ps
docker compose up -d
docker compose down
docker compose logs -f web1 web2
```
