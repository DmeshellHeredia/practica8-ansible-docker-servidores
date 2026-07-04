# Práctica 8: Uso de Ansible para automatizar tareas en servidores

## Descripción

Esta práctica usa **Docker** para crear **5 servidores Ubuntu** y luego usa
**Ansible** para automatizar tareas dentro de esos servidores: actualizar el
sistema, crear un usuario, crear una carpeta y un archivo, e instalar
aplicaciones. El playbook es **idempotente**, por lo que puede ejecutarse
varias veces sin dañar la configuración.

## Requisitos previos

- **Docker** y **Docker Compose** (v2, comando `docker compose`).
- **Ansible** instalado en el host (o dentro de **WSL** si se usa Windows).
- **sshpass** (necesario para que Ansible use autenticación por contraseña):
  ```bash
  sudo apt-get install -y sshpass
  ```

## Estructura del proyecto

```
practica8-ansible-docker-servidores/
├── Dockerfile           # Imagen Ubuntu con SSH y usuario 'ansible'
├── docker-compose.yml   # Levanta los 5 servidores en una red Docker
├── inventario.ini       # Inventario de Ansible con los 5 servidores
├── ansible.cfg          # Configuración de Ansible para la práctica
├── playbook.yml         # Tareas automatizadas (idempotentes)
├── .gitignore           # Archivos ignorados por Git
├── img/                 # Capturas de evidencia de la ejecución
└── README.md            # Este archivo
```

## Explicación de cada archivo importante

- **Dockerfile**: parte de `ubuntu:22.04`, instala `openssh-server`, `sudo` y
  `python3` (necesario para Ansible), crea el usuario `ansible` con contraseña
  `ansible`, lo agrega al grupo `sudo` con permisos sin contraseña, configura
  SSH, expone el puerto `22` y mantiene `sshd` activo en primer plano.
- **docker-compose.yml**: define `servidor1`..`servidor5` usando la imagen
  anterior, todos en la red `red_ansible`, y publica el puerto SSH de cada uno
  en el host (`2201`..`2205`) para que Ansible pueda conectarse desde WSL.
- **inventario.ini**: lista los 5 servidores como hosts. Define usuario y
  contraseña `ansible`, la conexión SSH y opciones para evitar problemas de
  verificación de clave (`StrictHostKeyChecking=no`).
- **ansible.cfg**: usa `inventario.ini` por defecto y desactiva el
  `host_key_checking`.
- **playbook.yml**: automatiza todas las tareas de la práctica en los 5
  servidores.

## 1. Levantar los servidores

```bash
docker compose up -d --build
docker ps
```

Deberías ver los 5 contenedores `servidor1`..`servidor5` en ejecución.

## 2. Probar la conexión con Ansible

> **Nota para WSL:** si el proyecto está en un disco de Windows (`/mnt/c/...`),
> Ansible ignora el `ansible.cfg` por ser un directorio "world-writable". Para
> que use la configuración, indícalo de forma explícita una vez por terminal:
> ```bash
> export ANSIBLE_CONFIG=$(pwd)/ansible.cfg
> ```

```bash
ansible all -m ping
```

Todos los servidores deben responder `pong` (`SUCCESS`).

## 3. Ejecutar el playbook

```bash
ansible-playbook playbook.yml
```

### Resultado de la ejecución

Salida de `ansible-playbook playbook.yml`. Todas las tareas se aplican
correctamente en los 5 servidores (`servidor1`..`servidor5`):

![Tareas del playbook](img/prueba1.png)

En el `PLAY RECAP` todos terminan con `failed=0` y `changed=0`, lo que
demuestra que el playbook es **idempotente**: al ejecutarlo de nuevo no vuelve a
modificar nada (usuario, carpeta, archivo y paquetes ya existentes se quedan
igual).

![PLAY RECAP idempotente](img/prueba2.png)

## 4. Verificar los resultados

```bash
# Verificar que el usuario 'itla' existe
ansible all -m shell -a "id itla"

# Verificar la carpeta 'app' y el archivo 'hola.txt'
# Se usa -b (become/sudo) porque el home de 'itla' no es accesible por otro usuario
ansible all -b -m shell -a "ls -l /home/itla/app && cat /home/itla/app/hola.txt"

# Verificar que cowsay y htop están instalados
# (sin -b: el usuario 'ansible' tiene /usr/games en su PATH, donde vive cowsay)
ansible all -m shell -a "which cowsay htop"
```

## Notas

- El enlace del repositorio de GitHub se usará para la entrega:
  <https://github.com/DmeshellHeredia/practica8-ansible-docker-servidores.git>
- Como Ansible se ejecuta desde el host (WSL) y no dentro de la red de Docker,
  los servidores se alcanzan por el puerto SSH publicado de cada contenedor
  (`127.0.0.1:2201..2205`). Los hosts del inventario conservan los nombres de
  los servicios (`servidor1`..`servidor5`).
- Ansible requiere `sshpass` en el host para la autenticación por contraseña
  (`sudo apt-get install -y sshpass`).
