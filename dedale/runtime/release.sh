#!/bin/sh
# Run on the VPS from a reviewed Git checkout. Only dedale is managed.
set -eu
cd "$(dirname "$0")"
test "$1" = "--publish"
test -s public/index.html
grep -q 'Livre interactif' public/index.html
root=/docker/dedale
cd "$root" && cd - >/dev/null
exec 9>"$root/.release.lock"
flock -n 9
id=$(date -u +%Y%m%dT%H%M%SZ)
dir=$root/releases/$id
mkdir -p "$dir/public"
install -m 644 public/index.html "$dir/public/index.html"
install -m 644 site.conf "$dir/site.conf"
cp "$root/docker-compose.yml" "$dir/previous.yml"
sed "s|\./public:|$dir/public:|;s|\./site.conf:|$dir/site.conf:|" compose.yaml > "$dir/current.yml"
apply() {
  cp "$1" "$root/docker-compose.next" || return 1
  mv "$root/docker-compose.next" "$root/docker-compose.yml" || return 1
  docker compose -p dedale -f "$root/docker-compose.yml" up -d --no-deps --wait --wait-timeout 60 dedale
}
docker compose -p dedale -f "$dir/current.yml" config -q
if apply "$dir/current.yml" && curl -fsS --max-time 12 https://kmacht.io/ > "$dir/check" && cmp "$dir/check" "$dir/public/index.html"; then
  echo "Released $id"
else
  apply "$dir/previous.yml"
  exit 1
fi
