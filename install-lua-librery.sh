#!/usr/bin/env bash
#
# Instala Lua, LuaRocks y las librerias que usan los bots de Telegram
# en Debian, Ubuntu y derivados.
#
# Uso: ./install-lua-librery.sh [--help]

set -Eeuo pipefail

LUA_VERSION="${LUA_VERSION:-5.3.6}"
LUAROCKS_VERSION="${LUAROCKS_VERSION:-3.13.0}"
PREFIX="${PREFIX:-/usr/local}"

APT_PACKAGES=(
  build-essential ca-certificates cmake curl git unzip
  libreadline-dev libssl-dev libcurl4-openssl-dev
  libconfig-dev libevent-dev libexpat1-dev libjansson-dev
  redis-server tmux
)

ROCKS=(
  luasocket luasec redis-lua lua-term serpent std.normalize
  luaposix copas dkjson lua-curl
)

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }

usage() {
  cat <<AYUDA
Uso: ./install-lua-librery.sh [--help]

Variables opcionales:
  LUA_VERSION       version de Lua       (actual: $LUA_VERSION)
  LUAROCKS_VERSION  version de LuaRocks  (actual: $LUAROCKS_VERSION)
  PREFIX            donde instalar       (actual: $PREFIX)
AYUDA
}

# Ejecuta un comando como root, con sudo solo si hace falta.
as_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi
}

download() {
  curl --fail --silent --show-error --location --retry 3 --output "$2" "$1"
}

install_packages() {
  info "Instalando paquetes del sistema"
  as_root apt-get update
  as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${APT_PACKAGES[@]}"
}

install_lua() {
  if [ -x "$PREFIX/bin/lua" ] && [ -f "$PREFIX/include/lua.h" ] &&
    [[ "$("$PREFIX/bin/lua" -v 2>&1)" == "Lua $LUA_VERSION "* ]]; then
    info "Lua $LUA_VERSION ya esta instalado"
    return
  fi
  info "Compilando Lua $LUA_VERSION"
  download "https://www.lua.org/ftp/lua-$LUA_VERSION.tar.gz" "$WORKDIR/lua.tar.gz"
  tar -xzf "$WORKDIR/lua.tar.gz" -C "$WORKDIR"
  make -C "$WORKDIR/lua-$LUA_VERSION" linux
  as_root make -C "$WORKDIR/lua-$LUA_VERSION" install INSTALL_TOP="$PREFIX"
}

install_luarocks() {
  info "Compilando LuaRocks $LUAROCKS_VERSION"
  download "https://luarocks.org/releases/luarocks-$LUAROCKS_VERSION.tar.gz" "$WORKDIR/luarocks.tar.gz"
  tar -xzf "$WORKDIR/luarocks.tar.gz" -C "$WORKDIR"
  (
    cd "$WORKDIR/luarocks-$LUAROCKS_VERSION"
    ./configure --prefix="$PREFIX" --with-lua="$PREFIX"
    make
    as_root make install
  )
}

install_rocks() {
  local rock multiarch
  # Debian y Ubuntu guardan los headers de curl y OpenSSL en un directorio
  # por arquitectura (por ejemplo /usr/include/x86_64-linux-gnu).
  multiarch="$(gcc -print-multiarch)"
  for rock in "${ROCKS[@]}"; do
    info "Instalando $rock"
    as_root "$PREFIX/bin/luarocks" install "$rock" \
      CURL_INCDIR="/usr/include/$multiarch" \
      CURL_LIBDIR="/usr/lib/$multiarch"
  done
}

main() {
  case "${1:-}" in
    -h | --help) usage; exit 0 ;;
    "") ;;
    *) usage >&2; die "opcion desconocida: $1" ;;
  esac

  command -v apt-get >/dev/null || die "este script necesita apt (Debian, Ubuntu o derivados)"
  [ "$(id -u)" -eq 0 ] || command -v sudo >/dev/null || die "ejecutalo como root o instala sudo"

  WORKDIR="$(mktemp -d)"
  trap 'rm -rf "$WORKDIR"' EXIT
  trap 'die "fallo en la linea $LINENO: $BASH_COMMAND"' ERR

  install_packages
  install_lua
  install_luarocks
  install_rocks

  info "Todo listo. Gracias por usar mi script."
  "$PREFIX/bin/lua" -v
  "$PREFIX/bin/luarocks" --version
}

main "$@"
