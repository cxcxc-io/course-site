#!/bin/bash
# CloudWatch 代理程式：安裝、套用設定檔、啟動
# 先確認機器的角色已加上 CloudWatchAgentServerPolicy，再執行：
#   sudo bash /srv/course-site/aws/setup-cloudwatch-agent.sh
set -euxo pipefail
dnf install -y amazon-cloudwatch-agent
cp /srv/course-site/aws/cloudwatch-agent.json /opt/aws/amazon-cloudwatch-agent/etc/course-site.json
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/course-site.json -s
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
