# Unidad 5 — Tarea 5.3: Proyecto Integrador de Virtualización de Servicios y Migración de Infraestructura

**Alumno:** Carlos Jesús Martínez Villarreal  
**Carrera:** Ingeniería en Informática  
**Institución:** Instituto Tecnológico Superior de Monclova  

## Descripción
Proyecto integrador que consolida en un entorno virtualizado (`ubunuserv` sobre VMware Workstation) la totalidad de servicios de red y aplicaciones configurados durante el curso, incorporando pruebas de continuidad operativa mediante **snapshots en caliente**, **exportación a plantilla OVF/OVA** y **scripts de infraestructura como código (IaC)** para su reconstrucción automatizada.

## Inventario de Servicios Integrados

| Servicio | Demonio / Paquete | Puertos | Segmento / Acceso |
| :--- | :--- | :--- | :--- |
| **DHCP** | `isc-dhcp-server` | UDP 67 / 68 | Host-Only `VMnet1` (`192.168.50.0/24`) |
| **DNS** | `named` (BIND9) | UDP/TCP 53 | Zona `empresa.local` (`192.168.50.10`) |
| **Web HTTPS** | `apache2` + PHP + TLS | TCP 80 / 443 | `https://www.empresa.local` y `https://192.168.1.190` |
| **Base de Datos** | `mariadb` | TCP 3306 (localhost) | Backend relacional conectado a PHP |
| **Almacenamiento** | `vsftpd` / SFTP (`sshd`) + `/mnt/hgfs` | TCP 21 / 22 / 990 | Usuarios *chroot* + volumen compartido host |
| **Correo** | `postfix` + `dovecot` | TCP 25 / 587 / 993 | `mail.empresa.local` con STARTTLS / IMAPS |

## Estructura del Repositorio
```text
Unidad_5/Tarea_5.3/
├── README.md                           # Manual de reconstruccion paso a paso
├── Vagrantfile                         # Replica IaC automatizada del servidor integrado
├── configs/
│   └── netplan_ubunuserv.yaml          # Configuracion consolidada de las 3 interfaces
└── scripts/
    ├── despliegue_integrado.sh         # Instalacion y configuracion base de todos los servicios
    ├── validar_infraestructura.sh      # Auditoria integral de demonios, trafico y recursos
    └── simular_fallo_snapshot.sh       # Prueba controlada de fallo en Apache antes de restaurar
```

---

## Manual de Reconstrucción Paso a Paso

### 1. Replicación mediante Plantilla OVF/OVA
1. Apagar `ubunuserv` (`sudo poweroff`).
2. En VMware Workstation seleccionar **File -> Export to OVF...** hacia `C:\Export_OVF\ubunuserv_U5\`.
3. *(Opcional)* Empaquetar en un solo `.ova`:
   ```cmd
   "C:\Program Files (x86)\VMware\VMware Workstation\OVFTool\ovftool.exe" "C:\Export_OVF\ubunuserv_U5\ubunuserv.ovf" "C:\Export_OVF\ubunuserv_U5.ova"
   ```
4. Para restaurar en otro hipervisor (ESXi, Workstation o VirtualBox), importar el archivo `.ovf`/`.ova` y mapear los 3 adaptadores de red (NAT, Host-Only y Bridged).

### 2. Replicación mediante Infraestructura como Código (IaC)
1. Clonar el repositorio y entrar a `Unidad_5/Tarea_5.3/`.
2. Ejecutar `vagrant up` para levantar la instancia réplica y correr automáticamente `scripts/despliegue_integrado.sh`.
3. Verificar todos los servicios con:
   ```bash
   sudo bash scripts/validar_infraestructura.sh
   ```

### 3. Protocolo de Contingencia y Restauración con Snapshot en Caliente
1. Con la VM encendida y todos los servicios en estado `active`, crear el snapshot **`Produccion_Estable_U5`** (*VM -> Snapshot -> Take Snapshot*).
2. Ejecutar la simulación controlada de fallo:
   ```bash
   sudo bash scripts/simular_fallo_snapshot.sh
   ```
3. Confirmar la caída de `apache2` (`failed`) y el rechazo en `https://www.empresa.local`.
4. Abrir **VM -> Snapshot -> Snapshot Manager**, seleccionar **`Produccion_Estable_U5`** y hacer clic en **Go To** -> **Yes**.
5. Validar la recuperación en caliente ejecutando `systemctl is-active apache2` y `curl -kI https://www.empresa.local`.

## Enlaces de entrega
- **Video en YouTube:** *(Insertar enlace público de YouTube)*
- **Memoria Técnica Final PDF:** `memoria_tecnica_tarea_5_3.pdf` (entregada en Teams)
