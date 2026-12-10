# Módulo 02 · Redes y seguridad básica

## Teoría clave

Una **VNet** define una red privada direccionable en Azure. Las **subredes** dividen su espacio IP para separar cargas. Un **NSG** contiene reglas de entrada/salida aplicadas a subredes o interfaces; aplica mínimo privilegio y evita abrir puertos a Internet sin necesidad. **Key Vault** almacena secretos, claves y certificados; concede acceso mediante identidades administradas o roles adecuados, no mediante secretos pegados al código.

La conectividad privada depende de DNS, rutas y reglas. La existencia de una VNet no vuelve automáticamente privado un servicio PaaS.

## Objetivos

- Diseñar un rango CIDR sin solaparlo con redes existentes.
- Crear VNet, subred y NSG con reglas deliberadas.
- Crear un Key Vault y comprender permisos de acceso sin imprimir secretos.

## Práctica

```bash
az network vnet create -g rg-azure-lab -n vnet-lab --address-prefix 10.20.0.0/16 --subnet-name snet-app --subnet-prefix 10.20.1.0/24
az network nsg create -g rg-azure-lab -n nsg-app
az network vnet subnet update -g rg-azure-lab --vnet-name vnet-lab -n snet-app --network-security-group nsg-app
az network nsg rule list -g rg-azure-lab --nsg-name nsg-app -o table
az keyvault create -g rg-azure-lab -n <NOMBRE_GLOBAL_UNICO> -l <REGION> --enable-rbac-authorization true
```

El nombre de Key Vault debe ser globalmente único. Asigna acceso RBAC al usuario o identidad apropiada desde el portal/CLI según el rol mínimo requerido. Para una práctica, crea un secreto de prueba sin incluir su valor en el repositorio ni en capturas/logs.

## Control de costos

VNet, subredes y NSG suelen no tener costo directo, pero componentes conectados (NAT Gateway, VPN, firewall, IP pública y transferencia) sí pueden cobrar. Key Vault puede facturar operaciones y características. Elimina el entorno al terminar:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
