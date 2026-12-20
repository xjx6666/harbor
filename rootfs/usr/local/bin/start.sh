#!/bin/sh
mkdir -p /tmp/lists
for f in /etc/app/seeds/*.yaml; do
  b=$(basename "$f")
  [ -f "/tmp/lists/$b" ] || cp "$f" "/tmp/lists/$b"
done
sed "s/__APP_UUID__/$APP_UUID/g" /etc/app/core.yaml > /tmp/core.yaml
sed "s/__FEED_TOKEN__/$FEED_TOKEN/g" /etc/app/edge.conf > /tmp/edge.conf
: > /tmp/links.txt
for cc in $(echo "${FEED_COUNTRIES:-jp,kr,us,ru}" | tr ',' ' '); do
  up=$(echo "$cc" | tr 'a-z' 'A-Z')
  echo "vless://$APP_UUID@$APP_DOMAIN:443?encryption=none&security=tls&sni=$APP_DOMAIN&fp=chrome&type=ws&host=$APP_DOMAIN&path=%2Fch%2F$cc#$up-Home" >> /tmp/links.txt
done
base64 /tmp/links.txt | tr -d '\n' > /tmp/feed.txt
/usr/local/bin/core -d /tmp -f /tmp/core.yaml &
/usr/local/bin/refresh &
exec nginx -c /tmp/edge.conf -g "daemon off;"
