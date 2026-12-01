set -e

password=4WLgL0x1MhliR3lV6OimAm94A13dyJmr

ROOT="$(pwd)"
cacheDir="$ROOT/.local.deploy"
if [ ! -e $cacheDir ]; then
  mkdir $cacheDir
fi

echo "正在压缩..."
cd ./src
tar -czf dist.tar.gz --exclude=dist.tar.gz ./*
cd ..
mv ./src/dist.tar.gz $cacheDir/dist.tar.gz

echo "正在推送..."
postCommand="
  net stop HomeWeb
  tar -xzvf dist.tar.gz
  net start HomeWeb
  del dist.tar.gz /q";
status=$(
curl \
    -s \
    -X PUT \
    -H 'Content-Type:multipart/form-data;charset=utf-8' \
    -H "ApiKey:${password}" \
    -F "path=D:/Services/home-web/web" \
    -F "dist.tar.gz=@$cacheDir/dist.tar.gz" \
    -F "postCommand=\"$postCommand\"" \
    -w "%{http_code}" \
    --connect-timeout 240 \
    --keepalive-time 240 \
    --retry 50 \
    --retry-max-time 0 \
    --retry-all-errors \
    --compressed \
    https://srv-fd.frp.hal.wang
)

if [ $status -ne 200 ] && [ $status -ne 204 ]; then
echo "请求失败, status = ${status}"
exit 1
fi

echo "部署完成"
