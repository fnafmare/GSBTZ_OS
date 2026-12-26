#!/bin/bash
cd /build/gsbtzos-iso || exit 1
rm -f /build/logs/build.exit
lb clean > /build/logs/clean.log 2>&1
bash /build/scripts/10-lb-config.sh >> /build/logs/clean.log 2>&1
lb build > /build/logs/build.log 2>&1
echo $? > /build/logs/build.exit
