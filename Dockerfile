# Práctica 8: Imagen Ubuntu con SSH lista para Ansible
FROM ubuntu:22.04

# Evita preguntas interactivas durante la instalación de paquetes
ENV DEBIAN_FRONTEND=noninteractive

# Instala openssh-server, sudo y utilidades básicas
RUN apt-get update && \
    apt-get install -y openssh-server sudo python3 && \
    rm -rf /var/lib/apt/lists/*

# Crea el usuario 'ansible' con contraseña 'ansible'
RUN useradd -m -s /bin/bash ansible && \
    echo 'ansible:ansible' | chpasswd && \
    usermod -aG sudo ansible && \
    echo 'ansible ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ansible && \
    chmod 0440 /etc/sudoers.d/ansible

# Configura SSH: permite login por contraseña y crea el directorio de ejecución
RUN mkdir -p /var/run/sshd && \
    sed -i 's/#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

# Expone el puerto 22 (SSH)
EXPOSE 22

# Mantiene el servicio SSH activo en primer plano al iniciar el contenedor
CMD ["/usr/sbin/sshd", "-D"]
