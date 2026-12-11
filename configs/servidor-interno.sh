#!/bin/sh
# Servidor interno - 10.60.97.10/24, gateway 10.60.97.1
# Interfaz: eth0

ip addr flush dev eth0
ip route flush dev eth0
ip addr add 10.60.97.10/24 dev eth0
ip route add default via 10.60.97.1

apt update
apt install -y openssh-server apache2

service ssh start
service apache2 start

adduser testuser
