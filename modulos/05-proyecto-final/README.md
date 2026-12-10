# Módulo 05 · Proyecto final integrador

## Teoría clave

La arquitectura conecta un cliente con una API REST contenerizada, una base PostgreSQL administrada y, opcionalmente, Blob Storage. **GitHub Actions** compila, valida y publica artefactos; separa CI (validar/construir) de CD (desplegar). Usa identidad federada OIDC para que el workflow obtenga credenciales de corta duración, asigna permisos mínimos y protege ramas/entornos.

No incluyas contraseñas ni credenciales en YAML, logs, argumentos de comandos o imágenes. Para PostgreSQL usa TLS y una ruta de red restringida; para secretos de aplicación considera Key Vault y una identidad administrada.

## Objetivos

- Implementar API en NestJS o Python con `/health` y operaciones CRUD.
- Contenerizar y ejecutar localmente con configuración externa.
- Desplegar en Azure Container Apps, conectar PostgreSQL Flexible Server y probar persistencia.
- Automatizar validación, build/publicación y despliegue controlado con GitHub Actions.

## Hitos

1. API, pruebas locales y Dockerfile multi-stage.
2. PostgreSQL con esquema/migraciones y usuario de aplicación con privilegios mínimos.
3. ACR y Container App; configura puerto, variables y health probe.
4. Workflow de CI para lint/tests/build y publicación versionada de imagen.
5. Configura OIDC entre GitHub y Microsoft Entra ID; workflow de CD con ambiente protegido y aprobación si corresponde.
6. Documenta diagrama, decisiones, URL, procedimiento de rollback y limpieza.

## Criterios de terminado

- Endpoint `/health` responde correctamente y la API persiste datos en PostgreSQL.
- La imagen se identifica por tag inmutable (idealmente commit SHA).
- Los secretos no aparecen en Git ni en logs.
- El workflow tiene permisos mínimos y el despliegue se puede repetir.
- Existe un procedimiento escrito para volver a una revisión anterior y eliminar recursos.

## Control de costos

Container Apps, ACR, PostgreSQL, almacenamiento, logs y transferencia pueden generar cargos. Establece escalado mínimo apropiado para prácticas, vigila métricas/costos y elimina todos los recursos cuando termines:

```bash
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
```
