# Módulo 01 · Fundamentos y CLI

## Teoría clave

Azure organiza recursos bajo una **suscripción** asociada a facturación y límites. Un **grupo de recursos** es un contenedor lógico para recursos con ciclo de vida común; su ubicación es la de los metadatos del grupo, no necesariamente la de cada recurso. Una región es una ubicación de despliegue. Azure CLI (`az`) permite consultar y administrar estos objetos desde terminal.

Azure Free y Azure for Students tienen condiciones, créditos, cuotas y servicios elegibles que pueden cambiar. Una oferta gratuita no vuelve gratis cualquier recurso ni evita cargos al exceder límites.

## Objetivos

- Iniciar sesión y distinguir tenant, suscripción, región y grupo de recursos.
- Consultar la suscripción activa y elegir la correcta.
- Crear, inspeccionar y eliminar un grupo de laboratorio.

## Práctica

```bash
az login
az account list --output table
az account show --output table
az account set --subscription "<SUBSCRIPTION_ID>"
az group create --name rg-azure-lab --location <REGION> --tags owner=aprendizaje entorno=lab
az group show --name rg-azure-lab --output table
az configure --defaults group=rg-azure-lab location=<REGION>
az group list --output table
```

Guarda el ID de suscripción solo en tus notas privadas si es necesario. Ejecuta `az account show` antes de cualquier despliegue para confirmar el contexto.

## Control de costos

El grupo vacío no suele generar cargos, pero sus recursos sí. Al finalizar, inspecciona y elimina solo el grupo de práctica:

```bash
az resource list --resource-group rg-azure-lab --output table
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
```
