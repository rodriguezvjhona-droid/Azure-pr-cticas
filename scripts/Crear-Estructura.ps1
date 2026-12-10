param([string]$Root = '.')
$ErrorActionPreference = 'Stop'
$dirs = @('scripts','modulos/01-fundamentos-cli','modulos/02-redes-seguridad','modulos/03-computo-contenedores','modulos/04-bases-datos-storage','modulos/05-proyecto-final')
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path (Join-Path $Root $d) | Out-Null }
function Save-Text([string]$Path, [string]$Text) {
  $full = Join-Path $Root $Path
  $parent = Split-Path -Parent $full
  New-Item -ItemType Directory -Force -Path $parent | Out-Null
  Set-Content -Path $full -Value $Text -Encoding utf8
}
Save-Text 'README.md' @'
# Azure práctico para backend

Ruta práctica de Azure para backend con Node.js/NestJS o Python, Docker y PostgreSQL. Completa los módulos en orden y revisa costos antes de crear recursos.

## Ruta de aprendizaje

1. Fundamentos y CLI: cuenta Free/Students, suscripciones, grupos y `az`.
2. Redes y seguridad: VNet, subredes, NSG y Key Vault.
3. Cómputo: VM Linux, App Service, ACR y Container Apps.
4. Datos: PostgreSQL Flexible Server y Blob Storage.
5. Proyecto: API REST contenerizada, PostgreSQL y GitHub Actions CI/CD.

Las ofertas y cuotas pueden cambiar; consulta Azure Portal antes de desplegar. Nunca subas secretos ni `.env` real. Al terminar, elimina únicamente el grupo del laboratorio: `az group delete --name rg-azure-lab --yes --no-wait`.
'@
Save-Text '.gitignore' @'
.env
.env.*
!.env.example
*.pem
*.key
*.pfx
*.p12
secrets/
.azure/
azureProfile.json
node_modules/
dist/
coverage/
__pycache__/
*.py[cod]
.venv/
venv/
.pytest_cache/
.vscode/
.idea/
.DS_Store
Thumbs.db
'@
Save-Text 'modulos/01-fundamentos-cli/README.md' @'
# Módulo 01 · Fundamentos y CLI

## Teoría
Una suscripción contiene recursos y se asocia a facturación y límites. El grupo de recursos organiza recursos con ciclo de vida común. La región define dónde se despliega cada servicio. Azure Free y Azure for Students tienen elegibilidad, créditos y cuotas sujetos a cambios.

## Objetivos y práctica
Inicia sesión, consulta suscripciones y crea un grupo etiquetado:

```bash
az login
az account list -o table
az account set --subscription "<SUBSCRIPTION_ID>"
az group create -n rg-azure-lab -l <REGION> --tags owner=aprendizaje entorno=lab
az group show -n rg-azure-lab -o table
```
Confirma la suscripción activa antes de desplegar.

## Control de costos
Inspecciona y limpia el grupo al finalizar: `az group delete --name rg-azure-lab --yes --no-wait`. Verifica con `az group exists --name rg-azure-lab`.
'@
Save-Text 'modulos/02-redes-seguridad/README.md' @'
# Módulo 02 · Redes y seguridad básica

## Teoría
VNet define una red privada; subredes dividen rangos IP. NSG filtra tráfico con reglas de entrada/salida. Key Vault almacena secretos y claves; usa RBAC/identidades administradas y mínimo privilegio. Una VNet por sí sola no privatiza todos los servicios PaaS.

## Objetivos y práctica
Diseña CIDR sin solapamientos, crea VNet/subred/NSG y Key Vault con RBAC:

```bash
az network vnet create -g rg-azure-lab -n vnet-lab --address-prefix 10.20.0.0/16 --subnet-name snet-app --subnet-prefix 10.20.1.0/24
az network nsg create -g rg-azure-lab -n nsg-app
az network vnet subnet update -g rg-azure-lab --vnet-name vnet-lab -n snet-app --network-security-group nsg-app
az keyvault create -g rg-azure-lab -n <NOMBRE_GLOBAL_UNICO> -l <REGION> --enable-rbac-authorization true
```
No abras puertos globalmente sin razón y no guardes secretos en Git.

## Control de costos
VNet/NSG suelen ser gratuitos, pero NAT, IP pública, firewall, Key Vault y transferencia pueden cobrar. Elimina recursos con `az group delete --name rg-azure-lab --yes --no-wait`.
'@
Save-Text 'modulos/03-computo-contenedores/README.md' @'
# Módulo 03 · Cómputo y contenedores

## Teoría
VM Linux da control y exige parches/operación. App Service administra hosting web. ACR almacena imágenes Docker privadas. Container Apps ejecuta contenedores administrados con escalado sin operar directamente Kubernetes.

## Objetivos y práctica
Crea una API `/health`, construye y prueba una imagen Docker local, publícala en ACR y despliega en Container Apps. Compara también App Service y una VM Linux.

```bash
az acr create -g rg-azure-lab -n <ACR_GLOBAL_UNICO> --sku Basic
az acr login -n <ACR_GLOBAL_UNICO>
docker build -t <ACR_GLOBAL_UNICO>.azurecr.io/api:dev .
docker push <ACR_GLOBAL_UNICO>.azurecr.io/api:dev
```
Usa identidad administrada para extraer la imagen y configuración externa para secretos.

## Control de costos
VM encendida, discos, ACR, réplicas mínimas y logs pueden cobrar. Detener la VM no elimina cargos de disco/IP. Elimina el grupo: `az group delete --name rg-azure-lab --yes --no-wait`.
'@
Save-Text 'modulos/04-bases-datos-storage/README.md' @'
# Módulo 04 · Bases de datos y Storage

## Teoría
PostgreSQL Flexible Server es una base administrada; evalúa red, TLS, backups, capacidad y alta disponibilidad. Blob Storage guarda objetos en contenedores; define acceso privado, redundancia y ciclo de vida.

## Objetivos y práctica
Crea un servidor PostgreSQL pequeño, restringe red, conecta con TLS y crea una tabla. Crea una cuenta Storage y contenedor privado, sube y lee un archivo con autenticación Azure.

## Control de costos
PostgreSQL cobra cómputo, almacenamiento/backups y HA; Storage cobra capacidad, operaciones y transferencia. Detener PostgreSQL puede conservar almacenamiento facturable. Limpia el grupo: `az group delete --name rg-azure-lab --yes --no-wait`.
'@
Save-Text 'modulos/05-proyecto-final/README.md' @'
# Módulo 05 · Proyecto final integrador

## Teoría
Conecta API, PostgreSQL administrado y opcionalmente Blob Storage. CI valida y construye; CD despliega. GitHub Actions debe autenticarse con OIDC, usar permisos mínimos y proteger ambientes. Nunca pongas credenciales en YAML, imágenes ni logs.

## Objetivos y práctica
Implementa CRUD y `/health` en NestJS o Python, pruebas y Dockerfile multi-stage. Publica la imagen versionada por commit SHA en ACR, despliega en Container Apps y conecta PostgreSQL con TLS. Añade workflow para lint/tests/build y CD con OIDC y ambiente protegido.

## Terminado cuando
La API persiste datos, secretos no aparecen en Git/logs, CI/CD es reproducible y documentas rollback, arquitectura y limpieza.

## Control de costos
Container Apps, ACR, PostgreSQL, logs y tráfico pueden cobrar. Revisa consumo y al acabar ejecuta `az group delete --name rg-azure-lab --yes --no-wait`; verifica con `az group exists --name rg-azure-lab`.
'@
Write-Host "Estructura de aprendizaje creada en $Root"
