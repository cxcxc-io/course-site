#!/bin/bash
# 課程頁網站：EC2 開機設定（User Data）
# 用法：建立執行個體時貼進「進階詳細資訊 → 使用者資料」，先改下面兩個變數
REPO_URL="https://github.com/cxcxc-io/course-site.git"
BUCKET="<你的儲存桶名稱>"

set -euxo pipefail
dnf install -y docker git amazon-cloudwatch-agent
systemctl enable --now docker

mkdir -p /srv /var/log/course-site /srv/course-site-photos
git clone "$REPO_URL" /srv/course-site

# 照片：用執行個體角色從 S3 同步（角色沒掛上時這步會失敗，之後再跑 sync-photos.sh）
cat > /usr/local/bin/sync-photos.sh <<EOS
#!/bin/bash
aws s3 sync s3://$BUCKET/photos /srv/course-site-photos --delete
EOS
chmod +x /usr/local/bin/sync-photos.sh
/usr/local/bin/sync-photos.sh || echo "照片同步失敗：確認角色已掛上後再執行 sync-photos.sh"

cd /srv/course-site
docker build -t course-site .
docker run -d --name course-site --restart always -p 80:80 \
  -v /var/log/course-site:/var/log/nginx \
  -v /srv/course-site-photos:/usr/share/nginx/html/photos:ro \
  course-site

# CloudWatch 代理程式：設定檔放本機
cp /srv/course-site/aws/cloudwatch-agent.json /opt/aws/amazon-cloudwatch-agent/etc/course-site.json
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/course-site.json -s
