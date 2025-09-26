#!/bin/bash

echo "
destination m_samba_audit { file("/var/samba/audit.log"); };" >> /etc/local/syslog-ng.conf
echo "log { source(src); filter(f_local5); filter(f_notice); destination(m_samba_audit); flags(final); };" >> /etc/local/syslog-ng.conf


mkdir /var/samba


touch /var/samba/audit.log

sleep 10


service syslog-ng restart
