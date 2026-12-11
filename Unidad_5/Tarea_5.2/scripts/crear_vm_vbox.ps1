<#
.SYNOPSIS
    Automatiza la creacion de la VM srv-backend-vb en Oracle VirtualBox
    con Thin Provisioning (VDI dinamico), Bridged, Host-Only y carpeta compartida.
.AUTHOR
    Carlos Jesus Martinez Villarreal
#>

param(
    [string]$VmName = "srv-backend-vb",
    [string]$IsoPath = "C:\ISOs\ubuntu-24.04-live-server-amd64.iso",
    [string]$WifiAdapter = "Wi-Fi",
    [string]$SharedHostPath = "C:\Compartida_VBox"
)

$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
if (-not (Test-Path $VBoxManage)) {
    Write-Error "No se encontro VBoxManage.exe en $VBoxManage"
    exit 1
}

# Crear carpeta compartida en Windows si no existe
if (-not (Test-Path $SharedHostPath)) {
    New-Item -ItemType Directory -Path $SharedHostPath | Out-Null
    "Archivo de prueba compartido Windows -> VirtualBox" | Out-File -FilePath "$SharedHostPath\prueba_vb.txt" -Encoding UTF8
}

$DiskPath = "$env:USERPROFILE\VirtualBox VMs\$VmName\$VmName.vdi"

Write-Host "[1/6] Creando y registrando VM $VmName..." -ForegroundColor Cyan
& $VBoxManage createvm --name $VmName --ostype "Ubuntu_64" --register

Write-Host "[2/6] Asignando recursos fisicos (2 vCPU, 2048 MB RAM)..." -ForegroundColor Cyan
& $VBoxManage modifyvm $VmName --memory 2048 --cpus 2 --vram 16 --acpi on --ioapic on

Write-Host "[3/6] Configurando adaptadores de red (Bridged + Host-Only)..." -ForegroundColor Cyan
& $VBoxManage modifyvm $VmName --nic1 bridged --bridgeadapter1 $WifiAdapter
& $VBoxManage modifyvm $VmName --nic2 hostonly --hostonlyadapter2 "VirtualBox Host-Only Ethernet Adapter"

Write-Host "[4/6] Creando disco virtual VDI con Thin Provisioning (20 GB dinamicos)..." -ForegroundColor Cyan
& $VBoxManage createmedium disk --filename $DiskPath --size 20480 --format VDI --variant Standard
& $VBoxManage storagectl $VmName --name "SATA Controller" --add sata --controller IntelAhci
& $VBoxManage storageattach $VmName --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium $DiskPath

if (Test-Path $IsoPath) {
    & $VBoxManage storagectl $VmName --name "IDE Controller" --add ide
    & $VBoxManage storageattach $VmName --storagectl "IDE Controller" --port 0 --device 0 --type dvddrive --medium $IsoPath
}

Write-Host "[5/6] Configurando carpeta compartida permanente..." -ForegroundColor Cyan
& $VBoxManage sharedfolder add $VmName --name "Compartida_VBox" --hostpath $SharedHostPath --automount --auto-mount-point "/mnt/compartida_vb"

Write-Host "[6/6] VM $VmName creada correctamente." -ForegroundColor Green
& $VBoxManage showvminfo $VmName --machinereadable | Select-String "memory|cpus|nic1|nic2"
