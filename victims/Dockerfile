FROM ubuntu:24.04

# 1. Сервисы жертвы + утилиты для установки агента
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        openssh-server nginx rsyslog curl gnupg && \
    rm -rf /var/lib/apt/lists/*

# 2. Пользователь со слабым паролем — СПЕЦИАЛЬНО, для брутфорса на этапе 3
RUN useradd -m -s /bin/bash victim && \
    echo 'victim:password123' | chpasswd

# 3. Разрешаем вход по паролю (иначе hydra нечего подбирать)
RUN sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

# 4. Подключаем официальный репозиторий Wazuh и ставим агент той же версии, что менеджер
RUN curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --dearmor -o /usr/share/keyrings/wazuh.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
        > /etc/apt/sources.list.d/wazuh.list && \
    apt-get update && \
    WAZUH_MANAGER="wazuh.manager" WAZUH_AGENT_NAME="victim" \
        apt-get install -y wazuh-agent=4.14.10-1 && \
    rm -rf /var/lib/apt/lists/*

# 5. Какие логи читать агенту — этот файл пишешь ты (шаг 3)
COPY localfiles.conf /tmp/localfiles.conf
RUN cat /tmp/localfiles.conf >> /var/ossec/etc/ossec.conf

# 6. Скрипт запуска
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 22 80
CMD ["/start.sh"]
