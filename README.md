# course-site：認證課程事業部的課程產品頁

三個靜態網頁＋一份資料檔，用 Nginx 容器提供。

- `site/index.html`：首頁，課程列表
- `site/aws-saa.html`、`site/gcp-ace.html`：課程頁（梯次表、評價、照片）
- `site/data/courses.json`：所有課程的梯次與評價；「追加更新」改這份就好
- `site/photos/`：課程照片範例檔，下載後照同樣路徑（photos/aws-saa/…、photos/gcp-ace/…）上傳到 S3。容器打包時不會包含這些照片（.dockerignore），正式環境從 S3 同步進來
- `nginx/default.conf`：Nginx 設定，存取紀錄用 JSON 格式
- `aws/`：部署與監控用的設定檔

## 本機或 Codespaces 執行

```bash
docker build -t course-site .
docker run --rm -p 8080:80 course-site
# 打開 http://localhost:8080
```
