# 锐捷Web认证脚本
一个基于curl的认证脚本，用于认证校园网。

# RUN IN OPENWRT TERMINAL
```bash
sh /etc/config/login.sh >> /tmp/login.log 2>&1
```
# OPENWRT CRONTAB RULES
```bash
0-15 6 * * 0-7 sh /etc/config/login.sh >> /tmp/login.log 2>&1
0 0 * * 0 rm /tmp/login.log
```
# OPENWRT RC.LOCAL FILE 
```bash
# Put your custom commands here that should be executed once
# the system init finished. By default this file does nothing.

(sleep 10; wifi) &  #(MT7921E ADAPTED)
sleep 45
sh /etc/config/login.sh >> /tmp/login.log 2>&1

exit 0
```