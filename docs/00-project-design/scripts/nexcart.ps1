# NexCart local control script
# Run from the NexCart project root:
# powershell -ExecutionPolicy Bypass -File .\scripts\nexcart.ps1

$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $PSScriptRoot
$DockerCompose = Join-Path $Root "docker\docker-compose.yml"

$Services = @(
    @{ Name="User Service"; Port=8081; Path="application\user-service"; Command='mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"' },
    @{ Name="Product Service"; Port=8082; Path="application\product-service"; Command='node .\src\server.js' },
    @{ Name="Order Service"; Port=8083; Path="application\order-service"; Command='mvn spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Asia/Kolkata"' },
    @{ Name="Payment Service"; Port=8084; Path="application\payment-service"; Command='& .\.venv\Scripts\Activate.ps1; uvicorn app.main:app --reload --port 8084' },
    @{ Name="Notification Service"; Port=8085; Path="application\notification-service"; Command='& .\.venv\Scripts\Activate.ps1; uvicorn app.main:app --reload --port 8085' },
    @{ Name="Frontend"; Port=5173; Path="application\frontend"; Command='npm run dev' }
)

function Start-NewNexCartWindow {
    param([string]$Title, [string]$WorkingDirectory, [string]$Command)
    $fullPath = Join-Path $Root $WorkingDirectory
    Start-Process powershell.exe -ArgumentList '-NoExit','-Command',"Set-Location '$fullPath'; `$Host.UI.RawUI.WindowTitle='$Title'; $Command"
}

function Start-Databases {
    Write-Host "Starting NexCart databases..." -ForegroundColor Cyan
    docker compose -f $DockerCompose up -d
}

function Stop-Databases {
    Write-Host "Stopping NexCart databases..." -ForegroundColor Yellow
    docker compose -f $DockerCompose stop
}

function Stop-PortProcess {
    param([int]$Port)
    $connections = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    foreach ($connection in $connections) {
        $processId = $connection.OwningProcess
        if ($processId -and $processId -ne 0) {
            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
                Write-Host "Stopped PID $processId on port $Port" -ForegroundColor Yellow
            } catch {
                Write-Host "Could not stop PID $processId on port $Port: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
}

function Stop-Application {
    Write-Host "Stopping NexCart application services..." -ForegroundColor Yellow
    foreach ($service in $Services) {
        Stop-PortProcess -Port $service.Port
    }
}

function Start-Application {
    Start-Databases
    Start-Sleep -Seconds 3

    foreach ($service in $Services) {
        Start-NewNexCartWindow -Title "NexCart - $($service.Name)" -WorkingDirectory $service.Path -Command $service.Command
        Start-Sleep -Seconds 1
    }

    Write-Host "All NexCart application services are being started in separate PowerShell windows." -ForegroundColor Green
}

function Test-Service {
    param([string]$Name, [int]$Port, [string]$HealthUrl)
    try {
        $response = Invoke-RestMethod $HealthUrl -TimeoutSec 3
        Write-Host "[UP]   $Name ($Port)" -ForegroundColor Green
        $response | Format-List
    } catch {
        Write-Host "[DOWN] $Name ($Port)" -ForegroundColor Red
    }
}

function Show-Status {
    Write-Host "`n=== NexCart Service Status ===" -ForegroundColor Cyan
    Test-Service "User Service" 8081 "http://localhost:8081/actuator/health"
    Test-Service "Product Service" 8082 "http://localhost:8082/health"
    Test-Service "Order Service" 8083 "http://localhost:8083/actuator/health"
    Test-Service "Payment Service" 8084 "http://localhost:8084/health"
    Test-Service "Notification Service" 8085 "http://localhost:8085/health"

    Write-Host "`n=== Database Containers ===" -ForegroundColor Cyan
    docker ps --filter "name=nexcart-"
}

function Add-Product {
    $name = Read-Host "Product name"
    $price = Read-Host "Price"
    $stock = Read-Host "Stock"

    $product = @{
        name = $name
        price = [decimal]$price
        stock = [int]$stock
    } | ConvertTo-Json

    try {
        $result = Invoke-RestMethod `
            -Uri "http://localhost:8082/api/products" `
            -Method POST `
            -ContentType "application/json" `
            -Body $product

        Write-Host "Product added successfully:" -ForegroundColor Green
        $result | Format-List
    } catch {
        Write-Host "Failed to add product. Is Product Service running on port 8082?" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}

function List-Products {
    try {
        Invoke-RestMethod "http://localhost:8082/api/products" | Format-Table -AutoSize
    } catch {
        Write-Host "Product Service is not reachable on port 8082." -ForegroundColor Red
    }
}

function Show-Menu {
    Clear-Host
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "        NexCart Local Control" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "1. Start ALL (DB + 5 services + frontend)"
    Write-Host "2. Stop ALL application services"
    Write-Host "3. Start databases only"
    Write-Host "4. Stop databases"
    Write-Host "5. Check status / health"
    Write-Host "6. Add product"
    Write-Host "7. List products"
    Write-Host "8. Exit"
    Write-Host "=========================================" -ForegroundColor Cyan
}

while ($true) {
    Show-Menu
    $choice = Read-Host "Choose an option"

    switch ($choice) {
        '1' { Start-Application; Read-Host "Press Enter to continue" }
        '2' { Stop-Application; Read-Host "Press Enter to continue" }
        '3' { Start-Databases; Read-Host "Press Enter to continue" }
        '4' { Stop-Databases; Read-Host "Press Enter to continue" }
        '5' { Show-Status; Read-Host "Press Enter to continue" }
        '6' { Add-Product; Read-Host "Press Enter to continue" }
        '7' { List-Products; Read-Host "Press Enter to continue" }
        '8' { break }
        default { Write-Host "Invalid option." -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
}
