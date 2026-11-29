#!/bin/bash
rsyslogd                 
service nginx start
/var/ossec/bin/wazuh-control start    
mkdir -p /run/sshd                    
exec /usr/sbin/sshd -D                