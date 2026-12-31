# Server aplikasi tiruan untuk praktikum: berperan seperti VM baru yang
# hanya berisi SSH dan Python. Isinya dikonfigurasi oleh Ansible.
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server python3 python3-venv sudo supervisor \
 && rm -rf /var/lib/apt/lists/*

# Pengguna deploy: masuk hanya dengan kunci SSH, sudo tanpa password
RUN useradd --create-home --shell /bin/bash deploy \
 && echo "deploy ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/deploy \
 && chmod 0440 /etc/sudoers.d/deploy \
 && install -d -m 0700 -o deploy -g deploy /home/deploy/.ssh \
 && sed -ri 's/^#?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config \
 && sed -ri 's/^#?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config

EXPOSE 22 5000
CMD ["/bin/sh", "-c", "mkdir -p /run/sshd && service supervisor start && exec /usr/sbin/sshd -D -e"]
