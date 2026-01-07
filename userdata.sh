#!/bin/bash
# Update and install Apache2
apt-get update
apt-get install -y apache2

# Enable and start Apache2
systemctl enable apache2
systemctl start apache2

# Get hostname and IP address
HOSTNAME=$(hostname)
IPADDR=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)

# Create the HTML file with evaluated variables
cat <<EOF > /var/www/html/index.html
<html>
  <head>
    <title>Welcome to Azure Cloud</title>
  </head>
  <body>
    <h1>Hello from your Azure instance!</h1>
    <p><strong>Hostname:</strong> $HOSTNAME</p>
    <p><strong>IP Address:</strong> $IPADDR</p>
  </body>
</html>
EOF
