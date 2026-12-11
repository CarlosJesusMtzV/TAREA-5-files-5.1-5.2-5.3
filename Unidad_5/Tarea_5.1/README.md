# Unidad 5 — Tarea 5.1: Estudio Analítico de Arquitecturas de Virtualización e Hipervisores

**Alumno:** Carlos Jesús Martínez Villarreal  
**Carrera:** Ingeniería en Informática  
**Institución:** Instituto Tecnológico Superior de Monclova  

## Descripción
Análisis técnico comparativo de las arquitecturas de virtualización modernas: **Hipervisores Tipo 1 (Bare-Metal)**, **Hipervisores Tipo 2 (Hosted)** y **Contenedores de Sistema Operativo**, evaluando sobrecarga de hardware (*overhead*), administración de memoria, almacenamiento compartido, rendimiento de red y criterios de selección por escala organizacional.

## Contenido del directorio
- `README.md`: Descripción general y estructura de la entrega.
- `analisis_hipervisores.md`: Documento analítico en Markdown con diagramas de arquitectura en texto/Mermaid, tablas comparativas técnicas y matriz de recomendación por escala empresarial.

## Criterios evaluados
1. **Sobrecarga de hardware (*Overhead*):** 1–5% en Tipo 1, 10–20% en Tipo 2, <2% en Contenedores.
2. **Administración de memoria:** *Memory ballooning*, *overcommit* y deduplicación frente a *cgroups*.
3. **Almacenamiento compartido:** SAN (iSCSI/FC), NFS, Ceph, vSAN vs. discos locales `.vmdk`/`.vdi` y volúmenes CSI.
4. **Rendimiento de red:** vSwitches dedicados, VLANs y SR-IOV vs. pila de red del anfitrión y pares *veth*.

## Enlaces de entrega
- **Video en YouTube:** *(Insertar enlace público de YouTube)*
- **Reporte Técnico PDF:** `reporte_tarea_5_1.pdf` (entregado en Teams)
