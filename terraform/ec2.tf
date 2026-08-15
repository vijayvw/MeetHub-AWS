data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  key_name = var.key_name

  iam_instance_profile = aws_iam_instance_profile.ec2.name

  user_data = <<-EOF
              #!/bin/bash

              set -e

              export DEBIAN_FRONTEND=noninteractive

              apt-get update

              apt-get install -y \
                apache2 \
                php \
                php-cli \
                php-curl \
                php-mbstring \
                php-xml \
                php-zip \
                unzip \
                git \
                curl

              systemctl enable apache2
              systemctl start apache2

              # Enable Apache rewrite support
              a2enmod rewrite

              # Install Composer
              EXPECTED_CHECKSUM="$(php -r 'copy("https://composer.github.io/installer.sig", "php://stdout");')"

              php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"

              ACTUAL_CHECKSUM="$(php -r "echo hash_file('sha384', 'composer-setup.php');")"

              if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]; then
                  echo "ERROR: Invalid Composer installer checksum"
                  rm composer-setup.php
                  exit 1
              fi

              php composer-setup.php --install-dir=/usr/local/bin --filename=composer

              rm composer-setup.php

              # Remove default Apache website
              rm -rf /var/www/html/*

              # Clone application
              git clone ${var.github_repo_url} /var/www/html

              cd /var/www/html

              # Install PHP dependencies
              composer install --no-dev --optimize-autoloader

              # Create application environment file
              cat > /var/www/html/.env <<ENV
              AWS_REGION=${var.aws_region}
              AWS_ACCESS_KEY_ID=
              AWS_SECRET_ACCESS_KEY=
              S3_BUCKET=${aws_s3_bucket.meetup.bucket}
              S3_PREFIX=meetups/
              ENV

              # Apache configuration
              cat > /etc/apache2/sites-available/meethub.conf <<APACHE
              <VirtualHost *:80>
                  ServerName _default_

                  DocumentRoot /var/www/html

                  <Directory /var/www/html>
                      AllowOverride All
                      Require all granted
                  </Directory>

                  ErrorLog /var/log/apache2/meethub-error.log
                  CustomLog /var/log/apache2/meethub-access.log combined
              </VirtualHost>
              APACHE

              a2dissite 000-default.conf
              a2ensite meethub.conf

              # Application permissions
              chown -R www-data:www-data /var/www/html
              find /var/www/html -type d -exec chmod 755 {} \;
              find /var/www/html -type f -exec chmod 644 {} \;

              # Protect environment file
              chmod 640 /var/www/html/.env
              chown www-data:www-data /var/www/html/.env

              # Restart Apache
              apache2ctl configtest
              systemctl restart apache2

              echo "MeetHub AWS deployment completed."
              EOF

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name        = "${var.project_name}-server"
    Project     = var.project_name
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
