# Módulo 03 · Cómputo y contenedores

## Teoría clave

Una **VM Linux** da control del sistema operativo y requiere mantenimiento, parches y configuración de red. **App Service** ejecuta aplicaciones web administradas y abstrae parte de la operación de servidores. **Azure Container Registry (ACR)** guarda imágenes privadas. **Azure Container Apps** ejecuta contenedores como servicio administrado, con escalado y revisiones; es distinto de administrar un clúster Kubernetes directamente.

Una imagen Docker es un artefacto reproducible; configura secretos y variables de entorno en el servicio, nunca dentro de la imagen.

## Objetivos

- Comparar VM, App Service y Container Apps según operación y escala.
- Publicar una imagen en ACR e iniciar una Container App.
- Entender autenticación del registro, puertos y configuración.

## Práctica

1. Crea una API mínima con endpoint `/health` y Dockerfile que escuche en `0.0.0.0`.
2. Prueba localmente con `docker build` y `docker run`.
3. Crea ACR con SKU apropiado para laboratorio, autentícate y publica la imagen.
4. Crea un entorno de Container Apps y despliega la imagen desde ACR usando identidad administrada cuando sea posible.
5. Prueba la URL y revisa logs; elimina la VM de laboratorio si la usaste.

Comandos orientativos (revisa los nombres y requisitos de región antes de ejecutar):

```bash
az acr create -g rg-azure-lab -n <ACR_GLOBAL_UNICO> --sku Basic
az acr login -n <ACR_GLOBAL_UNICO>
docker build -t <ACR_GLOBAL_UNICO>.azurecr.io/api:dev .
docker push <ACR_GLOBAL_UNICO>.azurecr.io/api:dev
```

## Control de costos

VMs encendidas, discos, IPs, ACR, Container Apps con réplicas mínimas y logs pueden generar cargos. Detener una VM no necesariamente elimina costos de discos/IP. Revisa consumo y elimina el grupo al concluir:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
