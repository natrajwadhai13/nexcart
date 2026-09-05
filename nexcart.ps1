# ============================================================
# NexCart Local Control Script
# ============================================================
# Location:
# D:\Project\nexcart_Project\nexcart\nexcart.ps1
#
# Run from project root:
# .\nexcart.ps1
#
# ============================================================

$ErrorActionPreference = "Continue"

# ------------------------------------------------------------
# Project Root
# ------------------------------------------------------------
$Root = $PSScriptRoot
$DockerCompose = Join-Path $Root "docker\docker-compose.yml"

# ------------------------------------------------------------
# Service Configuration
# ------------------------------------------------------------
$Services = @(
    @{
        Name = "User Service"
        Port = 8081
        Path = "application\user-service"
     #   Command = '$env:MAVEN_OPTS="-Duser.timezone=UTC"; mvn spring-boot:run'
  #      Command = 'mvn spring-boot:run'
         Command = '$env:JAVA_TOOL_OPTIONS="-Duser.timezone=UTC"; mvn spring-boot:run'
        HealthUrl = "http://localhost:8081/actuator/health"
    },
    @{
        Name = "Product Service"
        Port = 8082
        Path = "application\product-service"
        Command = 'node .\src\server.js'
        HealthUrl = "http://localhost:8082/health"
    },
    @{
        Name = "Order Service"
        Port = 8083
        Path = "application\order-service"
     #   Command = '$env:MAVEN_OPTS="-Duser.timezone=UTC"; mvn spring-boot:run'
    #    Command = 'mvn spring-boot:run'
         Command = '$env:JAVA_TOOL_OPTIONS="-Duser.timezone=UTC"; mvn spring-boot:run'
        HealthUrl = "http://localhost:8083/actuator/health"
    },
    @{
        Name = "Payment Service"
        Port = 8084
        Path = "application\payment-service"
        Command = '& .\.venv\Scripts\Activate.ps1; uvicorn app.main:app --reload --port 8084'
        HealthUrl = "http://localhost:8084/health"
    },
    @{
        Name = "Notification Service"
        Port = 8085
        Path = "application\notification-service"
        Command = '& .\.venv\Scripts\Activate.ps1; uvicorn app.main:app --reload --port 8085'
        HealthUrl = "http://localhost:8085/health"
    },
    @{
        Name = "Frontend"
        Port = 5173
        Path = "application\frontend"
        Command = 'npm run dev'
        HealthUrl = "http://localhost:5173/"
    }
)

# ------------------------------------------------------------
# Start Service in New PowerShell Window
# ------------------------------------------------------------
function Start-NewNexCartWindow {
    param(
        [string]$Title,
        [string]$WorkingDirectory,
        [string]$Command
    )

    $FullPath = Join-Path $Root $WorkingDirectory

    if (-not (Test-Path $FullPath)) {
        Write-Host ""
        Write-Host "[ERROR] Directory not found:" -ForegroundColor Red
        Write-Host $FullPath -ForegroundColor Red
        return $false
    }

    Write-Host "[START] $Title" -ForegroundColor Cyan

    $EncodedCommand = [Convert]::ToBase64String(
        [Text.Encoding]::Unicode.GetBytes(
            "Set-Location '$FullPath'; `$Host.UI.RawUI.WindowTitle='$Title'; $Command"
        )
    )

    Start-Process powershell.exe -ArgumentList @(
        "-NoExit",
        "-EncodedCommand",
        $EncodedCommand
    )

    return $true
}

# ------------------------------------------------------------
# Start Databases
# ------------------------------------------------------------
function Start-Databases {
    Write-Host ""
    Write-Host "=== Starting NexCart Databases ===" -ForegroundColor Cyan

    if (-not (Test-Path $DockerCompose)) {
        Write-Host "[ERROR] docker-compose.yml not found:" -ForegroundColor Red
        Write-Host $DockerCompose
        return $false
    }

    docker compose -f $DockerCompose up -d

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Databases started." -ForegroundColor Green
        return $true
    }

    Write-Host "[ERROR] Failed to start databases." -ForegroundColor Red
    return $false
}

# ------------------------------------------------------------
# Stop Databases
# ------------------------------------------------------------
function Stop-Databases {
    Write-Host ""
    Write-Host "=== Stopping NexCart Databases ===" -ForegroundColor Yellow

    docker compose -f $DockerCompose stop

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Databases stopped." -ForegroundColor Green
    }
    else {
        Write-Host "[ERROR] Failed to stop databases." -ForegroundColor Red
    }
}

# ------------------------------------------------------------
# Stop Process Using Port
# ------------------------------------------------------------
function Stop-PortProcess {
    param([int]$Port)

    $Connections = Get-NetTCPConnection `
        -LocalPort $Port `
        -State Listen `
        -ErrorAction SilentlyContinue

    foreach ($Connection in $Connections) {
        $ProcessId = $Connection.OwningProcess

        if ($ProcessId -and $ProcessId -ne 0) {
            try {
                Stop-Process -Id $ProcessId -Force -ErrorAction Stop
                Write-Host "[STOPPED] PID $ProcessId on port ${Port}" -ForegroundColor Yellow
            }
            catch {
                Write-Host "[ERROR] Could not stop PID $ProcessId on port ${Port}" -ForegroundColor Red
                Write-Host $_.Exception.Message
            }
        }
    }
}

# ------------------------------------------------------------
# Stop Application Services
# ------------------------------------------------------------
function Stop-Application {
    Write-Host ""
    Write-Host "=== Stopping NexCart Application ===" -ForegroundColor Yellow

    foreach ($Service in $Services) {
        Stop-PortProcess -Port $Service.Port
    }

    Write-Host ""
    Write-Host "[OK] Application services stopped." -ForegroundColor Green
}

# ------------------------------------------------------------
# Check Single Service
# ------------------------------------------------------------
function Test-Service {
    param(
        [string]$Name,
        [int]$Port,
        [string]$HealthUrl
    )

    try {
        $Response = Invoke-RestMethod `
            -Uri $HealthUrl `
            -TimeoutSec 3 `
            -ErrorAction Stop

        Write-Host "[UP]   $Name ($Port)" -ForegroundColor Green

        if ($Response) {
            $Response | Format-List
        }

        return $true
    }
    catch {
        Write-Host "[DOWN] $Name ($Port)" -ForegroundColor Red
        return $false
    }
}

# ------------------------------------------------------------
# Database Status
# ------------------------------------------------------------
function Show-DatabaseStatus {
    Write-Host ""
    Write-Host "=== Database Containers ===" -ForegroundColor Cyan

    docker ps `
        --filter "name=nexcart-" `
        --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}

# ------------------------------------------------------------
# Show Status
# ------------------------------------------------------------
function Show-Status {
    Clear-Host

    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "        NexCart Service Status" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan

    foreach ($Service in $Services) {
        Test-Service `
            -Name $Service.Name `
            -Port $Service.Port `
            -HealthUrl $Service.HealthUrl | Out-Null
    }

    Show-DatabaseStatus
    Write-Host ""
}

# ------------------------------------------------------------
# Wait For Service
# ------------------------------------------------------------
function Wait-ForService {
    param(
        [string]$Name,
        [int]$Port,
        [string]$HealthUrl,
        [int]$MaxAttempts = 30
    )

    Write-Host ""
    Write-Host "Waiting for $Name..." -ForegroundColor Cyan

    for ($Attempt = 1; $Attempt -le $MaxAttempts; $Attempt++) {
        try {
            Invoke-RestMethod `
                -Uri $HealthUrl `
                -TimeoutSec 2 `
                -ErrorAction Stop | Out-Null

            Write-Host "[READY] $Name is UP on port $Port" -ForegroundColor Green
            return $true
        }
        catch {
            Write-Host "  Attempt $Attempt/$MaxAttempts..." -ForegroundColor DarkGray
            Start-Sleep -Seconds 2
        }
    }

    Write-Host "[TIMEOUT] $Name did not become ready." -ForegroundColor Red
    return $false
}

# ------------------------------------------------------------
# Start All Application Services
# ------------------------------------------------------------
function Start-Application {
    Clear-Host

    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "       Starting NexCart Application" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan

    # 1. Start databases
    if (-not (Start-Databases)) {
        Write-Host ""
        Write-Host "[ERROR] Startup stopped because databases could not start." -ForegroundColor Red
        return
    }

    Write-Host ""
    Write-Host "Waiting for databases..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5

    # 2. Start backend services
    foreach ($Service in $Services) {
        if ($Service.Name -eq "Frontend") {
            continue
        }

        Start-NewNexCartWindow `
            -Title "NexCart - $($Service.Name)" `
            -WorkingDirectory $Service.Path `
            -Command $Service.Command | Out-Null

        Start-Sleep -Seconds 2
    }

    # 3. Wait for backend services
    Write-Host ""
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "       Checking Backend Services" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan

    foreach ($Service in $Services) {
        if ($Service.Name -eq "Frontend") {
            continue
        }

        Wait-ForService `
            -Name $Service.Name `
            -Port $Service.Port `
            -HealthUrl $Service.HealthUrl
    }

    # 4. Start frontend
    $Frontend = $Services | Where-Object { $_.Name -eq "Frontend" }

    Start-NewNexCartWindow `
        -Title "NexCart - Frontend" `
        -WorkingDirectory $Frontend.Path `
        -Command $Frontend.Command | Out-Null

    Start-Sleep -Seconds 5

    # 5. Final status
    Write-Host ""
    Write-Host "=========================================" -ForegroundColor Green
    Write-Host "       NexCart Startup Completed" -ForegroundColor Green
    Write-Host "=========================================" -ForegroundColor Green

    Write-Host ""
    Write-Host "Frontend : http://localhost:5173" -ForegroundColor Green
    Write-Host "User     : http://localhost:8081" -ForegroundColor Green
    Write-Host "Product  : http://localhost:8082" -ForegroundColor Green
    Write-Host "Order    : http://localhost:8083" -ForegroundColor Green
    Write-Host "Payment  : http://localhost:8084" -ForegroundColor Green
    Write-Host "Notify   : http://localhost:8085" -ForegroundColor Green
}

# ------------------------------------------------------------
# Add Product
# ------------------------------------------------------------
function Add-Product {
    Write-Host ""
    Write-Host "=== Add Product ===" -ForegroundColor Cyan

    $Name = Read-Host "Product name"
    $Price = Read-Host "Price"
    $Stock = Read-Host "Stock"

    try {
        $Product = @{
            name = $Name
            price = [decimal]$Price
            stock = [int]$Stock
        } | ConvertTo-Json

        $Result = Invoke-RestMethod `
            -Uri "http://localhost:8082/api/products" `
            -Method POST `
            -ContentType "application/json" `
            -Body $Product `
            -ErrorAction Stop

        Write-Host ""
        Write-Host "Product added successfully:" -ForegroundColor Green
        $Result | Format-List
    }
    catch {
        Write-Host ""
        Write-Host "Failed to add product." -ForegroundColor Red
        Write-Host "Make sure Product Service is running on port 8082."
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

# ------------------------------------------------------------
# List Products
# ------------------------------------------------------------
function List-Products {
    Write-Host ""
    Write-Host "=== Products ===" -ForegroundColor Cyan

    try {
        $Products = Invoke-RestMethod `
            -Uri "http://localhost:8082/api/products" `
            -ErrorAction Stop

        if ($Products) {
            $Products | Format-Table id, name, price, stock -AutoSize
        }
        else {
            Write-Host "No products found." -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "Product Service is not reachable on port 8082." -ForegroundColor Red
    }
}

# ------------------------------------------------------------
# Menu
# ------------------------------------------------------------
function Show-Menu {
    Clear-Host

    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "        NexCart Local Control" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. Start ALL"
    Write-Host "2. Stop ALL application services"
    Write-Host "3. Start databases only"
    Write-Host "4. Stop databases"
    Write-Host "5. Check status / health"
    Write-Host "6. Add product"
    Write-Host "7. List products"
    Write-Host "8. Exit"
    Write-Host ""
    Write-Host "=========================================" -ForegroundColor Cyan
}

# ------------------------------------------------------------
# Main Menu
# ------------------------------------------------------------
while ($true) {
    Show-Menu

    $Choice = Read-Host "Choose an option"

    switch ($Choice) {
        '1' {
            Start-Application
            Read-Host "Press Enter to continue"
        }

        '2' {
            Stop-Application
            Read-Host "Press Enter to continue"
        }

        '3' {
            Start-Databases
            Read-Host "Press Enter to continue"
        }

        '4' {
            Stop-Databases
            Read-Host "Press Enter to continue"
        }

        '5' {
            Show-Status
            Read-Host "Press Enter to continue"
        }

        '6' {
            Add-Product
            Read-Host "Press Enter to continue"
        }

        '7' {
            List-Products
            Read-Host "Press Enter to continue"
        }

        '8' {
            Write-Host ""
            Write-Host "Exiting NexCart Local Control..." -ForegroundColor Cyan
            return
        }

        default {
            Write-Host ""
            Write-Host "Invalid option. Please choose 1-8." -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
}
