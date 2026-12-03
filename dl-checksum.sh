#!/usr/bin/env sh
set -e
MIRROR=https://github.com/starship/starship/releases/download

fetch()
{
    curl -fsSL --proto '=https' --tlsv1.2 "$1"
}

dl()
{
    local ver="$1"
    local arch="$2"
    local os="$3"
    local archive_type="${4:-tar.gz}"
    local platform="${arch}-${os}"

    local url="$MIRROR/$ver/starship-${platform}.${archive_type}.sha256"
    local sum
    sum=$(fetch "$url" | awk 'NR == 1 { print $1 }')
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for $platform at $url" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  %s:\n" "$ver"
    dl "$ver" x86_64 apple-darwin
    dl "$ver" x86_64 pc-windows-msvc zip
    dl "$ver" x86_64 unknown-linux-gnu
    dl "$ver" x86_64 unknown-linux-musl
    dl "$ver" aarch64 apple-darwin
    dl "$ver" aarch64 unknown-linux-musl
    dl "$ver" aarch64 pc-windows-msvc zip
    dl "$ver" arm unknown-linux-musleabihf
}

for v in "${@:-v1.27.0}"; do
    dl_ver "$v"
done
