#!/bin/bash
# 課程頁網站：EC2 開機設定（User Data）
# 用法：建立執行個體時整段貼進「進階詳細資訊 → 使用者資料」，不用改任何東西
# 照片儲存桶會自動找：名稱開頭是 course-site-photos- 的桶，有幾個就全部同步
REPO_URL="https://github.com/cxcxc-io/course-site.git"

set -euxo pipefail
dnf install -y docker git amazon-cloudwatch-agent
systemctl enable --now docker

mkdir -p /srv /var/log/course-site /srv/course-site-photos
git clone "$REPO_URL" /srv/course-site

# 照片：用執行個體角色從 S3 同步（角色沒掛上時這步會失敗，之後再跑 sync-photos.sh）
cat > /usr/local/bin/sync-photos.sh <<'EOS'
#!/bin/bash
# 找出名稱開頭是 course-site-photos- 的儲存桶，逐一把 photos/ 同步到本機
BUCKETS=$(aws s3api list-buckets --query "Buckets[?starts_with(Name, 'course-site-photos-')].Name" --output text)
if [ -z "$BUCKETS" ] || [ "$BUCKETS" = "None" ]; then
  echo "找不到名稱開頭是 course-site-photos- 的儲存桶（或機器沒有掛角色）"
  exit 1
fi
for b in $BUCKETS; do
  echo "同步照片：s3://$b/photos"
  aws s3 sync "s3://$b/photos" /srv/course-site-photos
done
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
