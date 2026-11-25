#!/bin/bash
rsyslogd                 # без него sshd не пишет auth.log
service nginx start
/var/ossec/bin/wazuh-control start    # в контейнере нет systemd, поэтому не systemctl
mkdir -p /run/sshd                    # sshd требует эту папку
exec /usr/sbin/sshd -D                # главный процесс; -D = не уходить в фон
