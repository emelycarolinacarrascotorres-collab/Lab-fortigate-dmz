<div align="center">

<img src="images/banner.svg" width="100%" alt="Laboratorio de Seguridad Perimetral — banner animado">

<img src="https://img.shields.io/badge/GNS3-entorno-1f6feb?style=for-the-badge&logo=gns3&logoColor=white">
<img src="https://img.shields.io/badge/FortiOS-7.0.x-da291c?style=for-the-badge&logo=fortinet&logoColor=white">
<img src="https://img.shields.io/badge/Cisco_IOSvL2-switch-049fd9?style=for-the-badge&logo=cisco&logoColor=white">
<img src="https://img.shields.io/badge/Matrícula-2025--0697-34d399?style=for-the-badge">

### 🎬 [Ver video del laboratorio](https://youtu.be/SxoEf_2DUuI)

*Emely Carrasco — 2025-0697*

</div>

<img src="images/separador.svg" width="100%" height="6">

<p align="center">
🎯 <a href="#-propósito">Propósito</a> •
🗺️ <a href="#️-topología">Topología</a> •
🔢 <a href="#-direccionamiento">Direccionamiento</a> •
⚙️ <a href="#️-desarrollo-del-laboratorio">Desarrollo</a> •
📁 <a href="#-estructura-del-repositorio">Repositorio</a>
</p>

<img src="images/separador.svg" width="100%" height="6">

## 🎯 Propósito

Un servidor público en la DMZ se considera comprometido. Este laboratorio demuestra, en un entorno aislado de GNS3, cómo ese servidor puede usarse como puente hacia la red interna cuando la política de firewall es demasiado permisiva — y cómo corregirla aplicando mínimo privilegio sin apagar el servicio que la DMZ publica hacia afuera.

*Todo el ataque se ejecuta contra equipos y cuentas de prueba creados para este laboratorio, dentro de una topología aislada sin conexión a sistemas de producción. Toda la configuración y demostración del FortiGate se hizo por GUI; el archivo `.conf` incluido es el equivalente al respaldo que la propia GUI genera, no una secuencia de CLI.*

<img src="images/separador.svg" width="100%" height="6">

## 🗺️ Topología

<p align="center"><img src="images/01-topologia.png" width="620"></p>

```mermaid
graph TD
    EXT["💻 PC-Externo<br>172.16.97.2/30"] ---|wan1| FGT["🛡️ FGT-2025-0697<br>FortiOS 7.0.x"]
    FGT ---|port2 · dmz| DMZ["🔴 Servidor DMZ<br>10.6.97.10/24<br>comprometido"]
    FGT ---|port3 · internal| SW["🔀 SW-2025-0697"]
    SW --- INT["🟢 Servidor interno<br>10.60.97.10/24"]
    SW --- PC["🟢 PC usuario<br>10.60.97.20/24"]

    style DMZ fill:#fde2e1,stroke:#da291c,color:#7a1812
    style FGT fill:#dce9fb,stroke:#1f6feb,color:#12356e
    style INT fill:#d7f6e6,stroke:#34d399,color:#15563a
    style PC fill:#d7f6e6,stroke:#34d399,color:#15563a
```

<img src="images/separador.svg" width="100%" height="6">

## 🔢 Direccionamiento

| Zona | Red | Dispositivo | IP | Interfaz FGT |
|:---|:---|:---|:---|:---:|
| 🌐 WAN (simulada) | `172.16.97.0/30` | FGT-2025-0697 | `172.16.97.1` | port1 |
| 🌐 WAN (simulada) | `172.16.97.0/30` | PC-Externo | `172.16.97.2` | — |
| 🔴 DMZ | `10.6.97.0/24` | FGT-2025-0697 | `10.6.97.1` | port2 |
| 🔴 DMZ | `10.6.97.0/24` | Servidor DMZ | `10.6.97.10` | — |
| 🟢 LAN interna | `10.60.97.0/24` | FGT-2025-0697 | `10.60.97.1` | port3 |
| 🟢 LAN interna | `10.60.97.0/24` | SW-2025-0697 (VLAN1) | `10.60.97.2` | — |
| 🟢 LAN interna | `10.60.97.0/24` | Servidor interno | `10.60.97.10` | — |
| 🟢 LAN interna | `10.60.97.0/24` | PC usuario | `10.60.97.20` | — |
| ⚙️ Gestión | `192.168.213.0/24` | FGT-2025-0697 | `192.168.213.1` | port4 |

*Publicación del servicio: un VIP mapea `172.16.97.1:80` (externo, port1) → `10.6.97.10:80` (servidor DMZ).*

<p align="center"><img src="images/02-direccionamiento-interfaces.png" width="560"></p>

<img src="images/separador.svg" width="100%" height="6">

## ⚙️ Desarrollo del laboratorio

### 1️⃣ Direccionamiento y conectividad base

*Conectividad verificada antes del ataque, con la política inicial (demasiado permisiva) ya visible en el firewall.*

<p align="center">
<img src="images/03-politica-inicial-dmz-to-lan-all.png" width="48%">
<img src="images/06-vip-publicacion-http.png" width="48%">
</p>
<p align="center">
<img src="images/04-conectividad-dmz-gateway.png" width="48%">
<img src="images/05-conectividad-pc-externo-wan.png" width="48%">
</p>

### 2️⃣ Ataque

*Desde el servidor de la DMZ (`10.6.97.10`, comprometido) se descubre y accede a un servicio del servidor interno.*

<details open>
<summary><b>🧪 Comandos ejecutados</b></summary>

```bash
# Reconocimiento
nmap -sV -Pn 10.60.97.10

# Acceso
ssh testuser@10.60.97.10
whoami
hostname
id
touch /tmp/pwned_desde_dmz.txt
ls -la /tmp/
```

</details>

<p align="center"><img src="images/07-ataque-nmap-reconocimiento.png" width="80%"></p>
<p align="center"><img src="images/08-ataque-acceso-ssh.png" width="80%"></p>

### 3️⃣ Evidencia y explicación

*El log de Forward Traffic confirma que todo el tráfico `10.6.97.10 → 10.60.97.10` fue aceptado por la política `DMZ_to_LAN_ALL`.*

<p align="center"><img src="images/09-log-trafico-permitido-dmz-to-lan-all.png" width="80%"></p>
<p align="center"><img src="images/10-log-detalle-ssh-accept-policy1.png" width="48%"></p>

### 4️⃣ Mitigación

*Como no existe necesidad legítima de que la DMZ hable con la red interna, se desactivó `DMZ_to_LAN_ALL` y se creó `DMZ_to_LAN_Deny_Log`, que bloquea y registra todo intento.*

| 🔧 Control | ✅ / ⛔ | 💡 Qué hace |
|:---|:---:|:---|
| `DMZ_to_LAN_ALL` | ⛔ Deshabilitada | Era la regla sin restricción de host ni puerto que permitió el ataque |
| Subred completa + servicio `ALL` | ⛔ | Cubre cualquier puerto o protocolo, no solo el usado en el ataque |
| Acción `DENY` | ⛔ | Bloquea el tráfico en vez de solo observarlo |
| `Log Violation Traffic` | ✅ Activado | Las políticas Deny no registran por defecto; esto deja evidencia de cada intento |
| `WAN_to_DMZ_VIP` | ✅ Sin modificar | El servicio publicado hacia afuera no se ve afectado |

<p align="center"><img src="images/11-mitigacion-politicas-finales.png" width="80%"></p>

### 5️⃣ Comprobación

*Se repite el ataque desde la DMZ: queda bloqueado y registrado, mientras el servicio publicado sigue funcionando.*

<p align="center">
<img src="images/12-comprobacion-log-deny-ssh.png" width="48%">
<img src="images/13-comprobacion-servicio-publico-activo.png" width="48%">
</p>
<p align="center"><img src="images/14-comprobacion-log-vip-y-deny-combinados.png" width="80%"></p>

<img src="images/separador.svg" width="100%" height="6">

## 📁 Estructura del repositorio

```text
.
├── README.md
├── configs/
│   ├── fortigate-fgt-2025-0697.conf   ← equivalente al backup de la GUI
│   ├── switch-sw-2025-0697.txt
│   ├── servidor-dmz.sh
│   ├── servidor-interno.sh
│   └── pc-externo-vpcs.txt
├── sitio-web/
│   └── index.html
└── images/
    └── 01 … 14 (antes · ataque · después)
```

<img src="images/separador.svg" width="100%" height="6">

<div align="center">

**Laboratorio académico** · GNS3 + FortiGate 7.0.x · Matrícula 2025-0697

</div>
