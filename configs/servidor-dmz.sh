#!/bin/sh
# Servidor DMZ - 10.6.97.10/24, gateway 10.6.97.1
# Interfaz: eth0

ip addr flush dev eth0
ip route flush dev eth0
ip addr add 10.6.97.10/24 dev eth0
ip route add default via 10.6.97.1

# Herramientas de reconocimiento y acceso usadas en el ataque
apt update
apt install -y nmap openssh-client openssh-server apache2

service apache2 start
service ssh start
