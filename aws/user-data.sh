#!/bin/bash
# 課程頁網站：EC2 開機設定（User Data）
# 用法：整段貼進「進階詳細資訊 → 使用者資料」
# 不用改任何東西
# 照片儲存桶自動找：名稱開頭 course-site-photos-
# 有幾個就全部同步
REPO_URL="https://github.com/cxcxc-io/course-site.git"

set -euxo pipefail
dnf install -y docker git
systemctl enable --now docker

mkdir -p /srv /var/log/course-site
mkdir -p /srv/course-site-photos
git clone "$REPO_URL" /srv/course-site

# 照片：用執行個體角色從 S3 同步
# 角色沒掛上時會失敗，之後再跑 sync-photos.sh
cat > /usr/local/bin/sync-photos.sh <<'EOS'
#!/bin/bash
# 找出 course-site-photos- 開頭的儲存桶
# 逐一把 photos/ 同步到本機
PREFIX=course-site-photos-
BUCKETS=$(aws s3 ls | awk '{print $3}' \
  | grep "^$PREFIX" || true)
if [ -z "$BUCKETS" ]; then
  echo "找不到 $PREFIX 開頭的儲存桶"
  echo "（或機器沒有掛角色）"
  exit 1
fi
for b in $BUCKETS; do
  echo "同步照片：s3://$b/photos"
  aws s3 sync "s3://$b/photos" \
    /srv/course-site-photos
done
EOS
chmod +x /usr/local/bin/sync-photos.sh
/usr/local/bin/sync-photos.sh \
  || echo "照片同步失敗：掛好角色後再跑 sync-photos.sh"

cd /srv/course-site
docker build -t course-site .
docker run -d --name course-site \
  --restart always -p 80:80 \
  -v /var/log/course-site:/var/log/nginx \
  -v /srv/course-site-photos:/usr/share/nginx/html/photos:ro \
  course-site
