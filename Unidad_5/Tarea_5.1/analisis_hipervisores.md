# Estudio Analítico de Arquitecturas de Virtualización e Hipervisores

## 1. Principios de la Virtualización
La virtualización introduce una capa de abstracción de software sobre el hardware físico (CPU, RAM, almacenamiento y red) que permite ejecutar múltiples entornos aislados e independientes sobre un único servidor físico, apoyándose en extensiones de hardware como **Intel VT-x** y **AMD-V**.

---

## 2. Arquitecturas de Virtualización

### 2.1 Hipervisor Tipo 1 (Bare-Metal)
```text
+---------------------------------------------------+
|   [App A]           [App B]           [App C]     |
|  [SO Guest]        [SO Guest]        [SO Guest]   |
+---------------------------------------------------+
|       Hipervisor Tipo 1 (Proxmox / ESXi / HV)     |
+---------------------------------------------------+
|       Hardware Físico (CPU / RAM / Disco / NIC)   |
+---------------------------------------------------+
```

### 2.2 Hipervisor Tipo 2 (Hosted)
```text
+---------------------------------------------------+
|   [App A]           [App B]                       |
|  [SO Guest]        [SO Guest]                     |
+---------------------------------------------------+
|   Hipervisor Tipo 2 (VMware Workstation / VBox)   |
+---------------------------------------------------+
|       Sistema Operativo Anfitrión (Windows/Linux) |
+---------------------------------------------------+
|       Hardware Físico (CPU / RAM / Disco / NIC)   |
+---------------------------------------------------+
```

### 2.3 Contenedores de Sistema Operativo
```text
+---------------------------------------------------+
|  [App A + Libs]   [App B + Libs]   [App C + Libs] |
+---------------------------------------------------+
|      Motor de Contenedores (Docker / containerd)  |
+---------------------------------------------------+
|     Kernel del Sistema Operativo Anfitrión        |
+---------------------------------------------------+
|       Hardware Físico (CPU / RAM / Disco / NIC)   |
+---------------------------------------------------+
```

---

## 3. Tabla Comparativa Técnica

| Criterio | Hipervisor Tipo 1 (Bare-Metal) | Hipervisor Tipo 2 (Hosted) | Contenedores (Docker / LXC) |
| :--- | :--- | :--- | :--- |
| **Ejemplos** | Proxmox VE, VMware ESXi, Hyper-V Server | VMware Workstation, Oracle VirtualBox | Docker, Podman, LXC |
| **Overhead de hardware** | Muy bajo (1% – 5%) | Moderado a alto (10% – 20%) | Mínimo (< 2%) |
| **Gestión de memoria** | *Ballooning*, deduplicación, *overcommit* | Estática / limitada por el SO anfitrión | Dinámica mediante *cgroups* |
| **Almacenamiento compartido** | Nativo (SAN iSCSI/FC, NFS, Ceph, vSAN) | Discos virtuales locales (`.vmdk`, `.vdi`) | Volúmenes persistentes y drivers CSI |
| **Rendimiento de red** | Casi nativo (vSwitch, VLAN, SR-IOV) | Dependiente de la pila de red del host | Latencia mínima (*veth*, *bridge*, *host*) |
| **Aislamiento** | Alto (kernel independiente por VM) | Alto (kernel independiente por VM) | Medio (kernel compartido, *namespaces*) |
| **Tiempo de arranque** | Segundos a minutos | Segundos a minutos | Milisegundos a pocos segundos |

---

## 4. Recomendación por Escala Organizacional

| Escala | Arquitectura Recomendada | Justificación |
| :--- | :--- | :--- |
| **Personal / Académico / Dev** | Tipo 2 (VMware Workstation / VirtualBox) + Docker | No requiere servidor dedicado; permite laboratorios rápidos, *snapshots* y pruebas multi-SO. |
| **PyME** | Tipo 1 ligero (Proxmox VE / Hyper-V Server) | Consolida servicios críticos (DNS, Web, BD, respaldos) con alta disponibilidad y bajo costo de licenciamiento. |
| **Gran Empresa / Datacenter** | Tipo 1 empresarial (ESXi / Proxmox Cluster) + Kubernetes | Máximo aislamiento por cliente/área combinado con escalabilidad elástica de microservicios. |
