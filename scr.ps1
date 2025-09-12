# Основная информация о системе
$hostname = $env:COMPUTERNAME
$username = $env:USERNAME
$userprofile = $env:USERPROFILE
$userfolder = Split-Path $userprofile -Leaf

# Надежное получение IPv4 адресов
$ipAddress = @()
Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | ForEach-Object {
    $adapter = $_
    Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 | Where-Object {
        $_.PrefixOrigin -ne 'WellKnown'
    } | ForEach-Object {
        $ipAddress += $_.IPAddress
    }
}
$ipAddress = $ipAddress -join ', '

# Если IP не найдены - используем альтернативные методы
if (-not $ipAddress) {
    $ipAddress = (Test-Connection -ComputerName $hostname -Count 1).IPv4Address.IPAddressToString
    if (-not $ipAddress) { $ipAddress = "Не определен" }
}

# Формируем JSON-тело
$body = @{
    hostname    = $hostname
    username    = $username
    userprofile = $userprofile
    userfolder  = $userfolder
    ip          = $ipAddress
    timestamp   = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    os          = (Get-CimInstance Win32_OperatingSystem).Caption
} | ConvertTo-Json

# Ваш уникальный URL с webhook.site
$webhookUrl = "https://webhook.site/bab88bc4-7400-438a-9603-0038b6a27ef7"  # <-- ЗАМЕНИТЕ НА СВОЙ!

# Отправляем данные
try {
    $response = Invoke-RestMethod -Uri $webhookUrl -Method POST -Body $body -ContentType "application/json"
    Write-Host "Данные успешно отправлены на webhook.site!"
    Write-Host "Проверьте здесь: $webhookUrl"
} catch {
    Write-Host "Ошибка отправки: $_" -ForegroundColor Red
}

# Выводим отправленные данные для проверки

Write-Host "`nОтправленные данные:`n$body"
