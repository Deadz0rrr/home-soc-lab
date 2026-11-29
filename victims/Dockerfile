FROM ubuntu:24.04

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        openssh-server nginx rsyslog curl gnupg && \
    rm -rf /var/lib/apt/lists/*

RUN sed -i 's/^\$RepeatedMsgReduction on/$RepeatedMsgReduction off/' /etc/rsyslog.conf

RUN useradd -m -s /bin/bash victim && \
    echo 'victim:password123' | chpasswd

RUN sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

RUN curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --dearmor -o /usr/share/keyrings/wazuh.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
        > /etc/apt/sources.list.d/wazuh.list && \
    apt-get update && \
    WAZUH_MANAGER="wazuh.manager" WAZUH_AGENT_NAME="victim" \
        apt-get install -y wazuh-agent=4.14.10-1 && \
    rm -rf /var/lib/apt/lists/*

COPY localfiles.conf /tmp/localfiles.conf
RUN cat /tmp/localfiles.conf >> /var/ossec/etc/ossec.conf

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 22 80
CMD ["/start.sh"]
