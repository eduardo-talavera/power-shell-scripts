$primeraIpUtil = 1
$ultimaIpUtil = 254

$primeraIpUtil..$ultimaIpUtil | ForEach-Object {
    $ip = "192.168.1.$_"

    if (Test-Connection $ip -Count 1 -Quiet -TimeoutSeconds 1) {
        Write-Host "$ip está en uso"
    } else {
        Write-Host "$ip no responde"
    }
}