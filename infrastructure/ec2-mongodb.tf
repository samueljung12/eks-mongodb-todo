resource "aws_instance" "mongodb" {
  ami                    = "ami-0fb0b230890ccd1e6"  # Ubuntu 20.04
  instance_type          = "t2.micro"
  subnet_id              = "subnet-039c97a1118cc5a58"  # You can reference this from another file if defined
  key_name               = "wiz-sjung"
  vpc_security_group_ids = ["sg-0ab99c3afccdee0f7"]

  tags = {
    Name = "Ubuntu20.04MongoDB"
  }

  user_data = <<-EOF
               #!/bin/bash
              curl -LO https://launchpad.net/ubuntu/+archive/primary/+files/libssl1.1_1.1.1f-1ubuntu2.16_amd64.deb
              sudo dpkg -i libssl1.1_1.1.1f-1ubuntu2.16_amd64.deb
              sudo apt-get install -f -y
              curl -fsSL https://pgp.mongodb.com/server-5.0.asc \
              | sudo gpg --dearmor -o /usr/share/keyrings/mongodb-org-5.0.gpg
              echo "deb [arch=amd64 signed-by=/usr/share/keyrings/mongodb-org-5.0.gpg] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/5.0 multiverse" \
              | sudo tee /etc/apt/sources.list.d/mongodb-org-5.0.list
              sudo apt-get update
              sudo apt-get install -y \
              mongodb-org=5.0.14 \
              mongodb-org-server=5.0.14 \
              mongodb-org-shell=5.0.14 \
              mongodb-org-mongos=5.0.14 \
              mongodb-org-database-tools-extra \
              mongodb-database-tools
              sudo systemctl start mongod
              sudo systemctl enable mongod
              # Optionally configure mongod.conf to bind only to internal IPs, enable auth, etc.
              EOF
}

resource "aws_security_group" "allow_ssh" {
  name        = "allow-ssh-public"
  description = "Allow SSH from anywhere"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # ⚠️ public SSH
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-ssh"
  }
}
