<#
.SYNOPSIS
Comprueba el espacio libre en la unidad indicada
.DESCRIPTION
Comprueba el espacio libre en la unidad indicada y muestra un mensaje de estado. Muestra el espacio total, ocupado y libre en GB con dos decimales.
.PARAMETER unidad
Indica la letra de la unidad a comprobar (C por defecto), sin los dos puntos
.EXAMPLE
PS> ./comprobar-espacio-libre.ps1 C
✅ Unidad C: tiene 8.16GB free (51% de 16.00GB utilizado)
.LINK
https://github.com/ISO-VJP/iso-scripts-vjp-idGitHub/
.NOTES
Author: Antonio BP | License: GNU
#>
param(
	# [Parameter(Mandatory=$true)] obliga a introducir un valor o lo solicita
    [string]$Unidad = $( Read-Host "Unidad (sin dos puntos)" )
)

# Verifica si la unidad especificada existe
if (-not (Test-Path $unidad":")) {
    Write-Host "La unidad $Unidad no existe."
    exit 1
}

# Obtiene el espacio total, ocupado y libre en bytes
$DriveInfo = Get-PSDrive -Name $unidad
$TotalSpaceBytes = $DriveInfo.Used + $DriveInfo.Free
$UsedSpaceBytes = $DriveInfo.Used
$FreeSpaceBytes = $DriveInfo.Free

# Convierte bytes a GB y muestra el resultado
$TotalSpaceGB = [Math]::Round($TotalSpaceBytes / 1GB, 2)
$UsedSpaceGB = [Math]::Round($UsedSpaceBytes / 1GB, 2)
$FreeSpaceGB = [Math]::Round($FreeSpaceBytes / 1GB, 2)

Write-Host "Espacio total en la unidad ${Unidad}: $TotalSpaceGB GB" # Con las llaves delimitamos el nombre de la variable, de lo contrario daría error al estar los dos puntos seguidos
Write-Host "Espacio ocupado en la unidad ${Unidad}: $UsedSpaceGB GB ($([Math]::Round(($UsedSpaceBytes / $TotalSpaceBytes) * 100, 2)) %)"
Write-Host "Espacio libre en la unidad ${Unidad}: $FreeSpaceGB GB ($([Math]::Round(($FreeSpaceBytes / $TotalSpaceBytes) * 100, 2)) %)"

# Comprueba si el espacio ocupado es superior al 90% o el espacio libre es inferior a 2GB
if (($UsedSpaceBytes / $TotalSpaceBytes) -gt 0.9 -or $FreeSpaceGB -lt 2) {
    Write-Host "¡ADVERTENCIA! El espacio ocupado es superior al 90% o el espacio libre es inferior a 2GB." -BackgroundColor Red
}

exit 0