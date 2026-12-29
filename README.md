# install-luarocks

Script que instala Lua, LuaRocks y las librerías que suelen usar los bots de
Telegram en Debian, Ubuntu y derivados.

## Uso

```bash
git clone https://github.com/george0884/install-luarocks
cd install-luarocks
./install-lua-librery.sh
```

El script pide `sudo` cuando lo necesita. Si algo falla, se detiene y muestra
el error. Se puede volver a ejecutar sin problema.

### En un solo comando

```bash
git clone https://github.com/george0884/install-luarocks && ./install-luarocks/install-lua-librery.sh
```

## Qué instala

- Lua 5.3.6 y LuaRocks 3.13.0, en `/usr/local`
- Paquetes del sistema: compilador, cabeceras de desarrollo, Redis, tmux y git
- Rocks: `luasocket`, `luasec`, `redis-lua`, `lua-term`, `serpent`,
  `std.normalize`, `luaposix`, `copas`, `dkjson` y `lua-curl`

## Opciones

Las versiones y el destino se cambian con variables de entorno:

```bash
LUA_VERSION=5.3.5 PREFIX=/opt/lua ./install-lua-librery.sh
```

| Variable | Valor por defecto |
| --- | --- |
| `LUA_VERSION` | `5.3.6` |
| `LUAROCKS_VERSION` | `3.13.0` |
| `PREFIX` | `/usr/local` |

## Más información

[Instalación de LuaRocks en Unix](https://github.com/luarocks/luarocks/wiki/Installation-instructions-for-Unix)
