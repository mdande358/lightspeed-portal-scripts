#!/bin/bash
#if [ $(df -h | awk '$NF=="/"{printf "%s", $5}'|sed 's/%//') -gt 80 ]
if [ $(df -h /data | tail -n 1 | awk '{print $5}' | tr -d '%') -gt 50 ]
then
    echo "Disk space usage in /data is higher than 80%"
    # Delete oldest 10 files in backup directory
    cd  /data/95.217.151.170
    ls -tr | head -n 10 | xargs rm
else
	echo "Disk usage is < 50%"
fi

