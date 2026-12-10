# Módulo 04 · Bases de datos y Storage

## Teoría clave

**Azure Database for PostgreSQL Flexible Server** es PostgreSQL administrado; Azure opera infraestructura y opciones de alta disponibilidad, mientras tú gestionas esquema, usuarios, consultas y respaldo lógico. Evalúa red pública/privada, firewall, TLS, zona, backup y capacidad. La configuración de desarrollo no debe trasladarse a producción sin revisión.

**Azure Blob Storage** guarda objetos no estructurados en cuentas y contenedores. Usa identidad administrada y roles de datos cuando sea posible; configura acceso privado, ciclo de vida y redundancia conscientemente.

## Objetivos

- Desplegar un servidor PostgreSQL de tamaño de laboratorio y conectarse con TLS.
- Guardar credenciales fuera de Git y limitar el acceso de red.
- Crear un contenedor Blob privado y cargar/leer un archivo de muestra.

## Práctica

1. Crea PostgreSQL Flexible Server en una región compatible y el SKU mínimo apropiado.
2. Define acceso solo desde el cliente necesario; evita `0.0.0.0/0` salvo prueba temporal controlada.
3. Conecta con `psql`/cliente usando TLS y una contraseña local no versionada; crea una tabla sencilla.
4. Crea una cuenta de Storage, contenedor privado y carga un archivo de muestra con autenticación de Azure.
5. Prueba borrar el objeto y verifica que el contenedor no permita acceso anónimo.

## Control de costos

PostgreSQL puede cobrar por cómputo, almacenamiento, backups y alta disponibilidad. Storage puede cobrar por capacidad, operaciones, redundancia y salida de datos. Detener un servidor puede conservar almacenamiento facturable; elimina recursos de prueba:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
