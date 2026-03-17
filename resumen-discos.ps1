<#
.SYNOPSIS
Muestra el espacio libre y utilizado de todos los sistemas de ficheros.

.DESCRIPTION
Este script obtiene todas las unidades del sistema mediante Get-PSDrive,
filtra únicamente las unidades de tipo FileSystem y muestra en formato tabla
el espacio utilizado y libre expresado en GB.

.EXAMPLE
PS> ./resumen-discos.ps1
Muestra una tabla con las unidades del sistema y su espacio libre y utilizado.

.NOTES
Author: Antonio 
Repositorio: iso-scripts
License: GNU
#>

# Obtener unidades de tipo FileSystem
$drives = Get-PSDrive -PSProvider FileSystem

# Convertir a GB y mostrar tabla
$drives |
    Select-Object `
        Name,
        Root,
        @{Name="Utilizado(GB)"; Expression = { [math]::Round(($_.Used / 1GB), 2) }},
        @{Name="Libre(GB)"; Expression = { [math]::Round(($_.Free / 1GB), 2) }} |
    Format-Table -AutoSize
