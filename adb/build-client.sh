#!/bin/sh
set -eu

bundle=/opt/adb-client
mkdir -p "$bundle/lib"
install -m 0755 /usr/bin/adb "$bundle/adb.bin"

dependencies="$(ldd /usr/bin/adb)"
printf '%s\n' "$dependencies" |
    awk '$2 == "=>" && $3 ~ /^\// { print $3 }' |
    while IFS= read -r library; do
        install -m 0644 "$library" "$bundle/lib/"
    done

loader="$(printf '%s\n' "$dependencies" | awk '$1 ~ /^\/.*\/ld-linux/ { print $1 }')"
install -m 0755 "$loader" "$bundle/loader"

cat > "$bundle/adb" <<'EOF'
#!/bin/sh
exec /opt/adb-client/loader --library-path /opt/adb-client/lib \
    /opt/adb-client/adb.bin -H 127.0.0.1 -P 5037 "$@"
EOF
chmod 0755 "$bundle/adb"
"$bundle/adb" version
