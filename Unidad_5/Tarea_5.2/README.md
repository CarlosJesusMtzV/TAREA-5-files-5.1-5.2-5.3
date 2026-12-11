# Unidad 5 — Tarea 5.2: Despliegue de Entorno Virtualizado y Gestión de Redes Virtuales

**Alumno:** Carlos Jesús Martínez Villarreal  
**Carrera:** Ingeniería en Informática  
**Institución:** Instituto Tecnológico Superior de Monclova  

## Descripción
Despliegue y gestión de un laboratorio con **dos hipervisores** (**VMware Workstation** y **Oracle VirtualBox**), implementando adaptadores virtuales en modos **Bridged**, **NAT** y **Host-Only**, aprovisionamiento fino (*thin provisioning*) de discos virtuales y carpetas compartidas anfitrión-huésped.

## Topología de Red Implementada

| Hipervisor | Máquina Virtual | Interfaz | Modo de Red | Dirección IP | Función |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **VMware Workstation** | `ubunuserv` | `ens33` | NAT (`VMnet8`) | `192.168.111.132/24` | Salida a Internet con enmascaramiento |
| **VMware Workstation** | `ubunuserv` | `ens37` | Host-Only (`VMnet1`) | `192.168.50.10/24` | Red corporativa aislada (`empresa.local`) |
| **VMware Workstation** | `ubunuserv` | `ens38` | Bridged (`VMnet0`) | `192.168.1.190/24` | Integración directa a la red física Wi-Fi |
| **Oracle VirtualBox** | `srv-backend-vb` | `enp0s3` | Bridged (Wi-Fi) | `192.168.1.191/24` | Interconexión directa con `ubunuserv` |
| **Oracle VirtualBox** | `srv-backend-vb` | `enp0s8` | Host-Only (`vboxnet0`) | `192.168.56.20/24` | Segmento backend aislado de `VMnet1` |
| **Anfitrión** | Windows 11 | Wi-Fi / VMnet1 | Físico / Host-Only | `192.168.1.20` / `192.168.50.200` | Estación de administración y cliente |

## Estructura del Repositorio
```text
Unidad_5/Tarea_5.2/
├── README.md
├── Vagrantfile                     # Despliegue automatizado en VirtualBox (Bridged + Host-Only)
├── configs/
│   ├── 00-installer-config.yaml    # Configuración Netplan (ens33 NAT + ens38 Bridged)
│   └── 99-lan-corporativa.yaml     # Configuración Netplan (ens37 Host-Only)
└── scripts/
    ├── aprovisionar_red.sh         # Aprovisionamiento de herramientas de red y pruebas
    └── crear_vm_vbox.ps1           # Script PowerShell (VBoxManage) con Thin Provisioning y redes
```

## Uso rápido

### Opción A: Automatización con Vagrant (VirtualBox)
```bash
vagrant up
vagrant ssh
```

### Opción B: Creación directa con PowerShell + VBoxManage (Windows)
```powershell
.\scripts\crear_vm_vbox.ps1 -IsoPath "C:\ISOs\ubuntu-24.04-live-server-amd64.iso" -WifiAdapter "Realtek / Intel Wi-Fi"
```

## Pruebas de Verificación
1. **Interconexión Bridged (VirtualBox -> VMware):** `ping -c 3 192.168.1.190`, `traceroute -n 192.168.1.190`, `curl -kI https://192.168.1.190`.
2. **Aislamiento Host-Only:** `ping -c 3 192.168.50.10` desde `srv-backend-vb` -> 100% packet loss.
3. **Enmascaramiento NAT:** `traceroute -n -m 5 8.8.8.8` desde `ubunuserv` -> primer salto `192.168.111.2`.
4. **Carpetas compartidas:** `/mnt/hgfs/Compartida_VMware` y `/mnt/compartida_vb`.

## Enlaces de entrega
- **Video en YouTube:** *(Insertar enlace público de YouTube)*
- **Reporte Técnico PDF:** `reporte_tarea_5_2.pdf` (entregado en Teams)
