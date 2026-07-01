$cfg = Get-NetIPConfiguration | Where-Object {
    $_.IPv4DefaultGateway -and $_.IPv4Address
} | Select-Object -First 1

$addr = $cfg.IPv4Address | Where-Object {
    $_.IPAddress -notlike "169.254*"
} | Select-Object -First 1

$ip = $addr.IPAddress
$prefix = [int]$addr.PrefixLength
$gateway = $cfg.IPv4DefaultGateway.NextHop

function ConvertTo-UInt32IP($ipString) {
    $bytes = [System.Net.IPAddress]::Parse($ipString).GetAddressBytes()

    return (
        (([uint64]$bytes[0]) -shl 24) -bor
        (([uint64]$bytes[1]) -shl 16) -bor
        (([uint64]$bytes[2]) -shl 8)  -bor
        ([uint64]$bytes[3])
    )
}

function ConvertFrom-UInt32IP([uint64]$number) {
    return "{0}.{1}.{2}.{3}" -f `
        (($number -shr 24) -band 255),
        (($number -shr 16) -band 255),
        (($number -shr 8) -band 255),
        ($number -band 255)
}

$ipInt = ConvertTo-UInt32IP $ip

$totalIps = [uint64][math]::Pow(2, 32 - $prefix)

$network = [uint64]([math]::Floor($ipInt / $totalIps) * $totalIps)
$broadcast = $network + $totalIps - 1

$firstUsable = if ($prefix -lt 31) { $network + 1 } else { $network }
$lastUsable = if ($prefix -lt 31) { $broadcast - 1 } else { $broadcast }

Write-Host "IP del equipo:     $ip"
Write-Host "Gateway:           $gateway"
Write-Host "Prefijo CIDR:      /$prefix"
Write-Host "Red:               $(ConvertFrom-UInt32IP $network)"
Write-Host "Primera IP útil:   $(ConvertFrom-UInt32IP $firstUsable)"
Write-Host "Última IP útil:    $(ConvertFrom-UInt32IP $lastUsable)"
Write-Host "Broadcast:         $(ConvertFrom-UInt32IP $broadcast)"
Write-Host "Total de IPs:      $totalIps"