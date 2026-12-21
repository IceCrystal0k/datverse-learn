# scripts/auth-dev.ps1 — creează sau selectează profilul pentru RCM-DEV
param(
    [Parameter(Mandatory = $true)]
    [string]$EnvironmentUrl
)

$existing = pac auth list | Select-String -Pattern "rcm-dev"
if ($existing) {
    pac auth select --name rcm-dev
} else {
    pac auth create --name rcm-dev --environment $EnvironmentUrl
}
pac org who