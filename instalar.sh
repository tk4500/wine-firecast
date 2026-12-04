#!/usr/bin/env bash
# Instala o Firecast (versão Windows) no Fedora usando um Wine 11.21 com remendo
# para emoji e outros caracteres fora do plano básico do Unicode (pares substitutos UTF-16 no GDI).
#
# Uso:  ./instalar.sh
# Não precisa de sudo (só para instalar os pacotes do Fedora, se faltarem).
set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/opt/wine-firecast"
export WINEPREFIX="$HOME/.local/share/wineprefixes/firecast"
export WINEARCH=win64
W="$DEST/bin"
export WINE="$W/wine" WINESERVER="$W/wineserver"
export PATH="$W:$PATH"
DL="$HOME/.cache/firecast-installer"
EXE="$WINEPREFIX/drive_c/users/$USER/AppData/Local/Firecast/Firecast.exe"

echo "==> Conferindo pacotes do Fedora"
PKGS="wine winetricks gdouros-symbola-fonts google-noto-emoji-fonts google-noto-sans-math-fonts google-noto-sans-symbols-2-fonts curl"
FALTA=""
for p in $PKGS; do rpm -q "$p" >/dev/null 2>&1 || FALTA="$FALTA $p"; done
if [ -n "$FALTA" ]; then
    echo "Faltam pacotes:$FALTA"
    echo "Instale com:  sudo dnf install$FALTA"
    echo "e rode este script de novo."
    exit 1
fi

echo "==> Copiando o Wine com remendo para $DEST"
if [ -e "$DEST" ]; then
    echo "    (já existe; movendo o antigo para $DEST.antigo)"
    rm -rf "$DEST.antigo"; mv "$DEST" "$DEST.antigo"
fi
mkdir -p "$(dirname "$DEST")"
cp -a "$AQUI/wine" "$DEST"
"$W/wine" --version

NOVO=1
if [ -f "$EXE" ]; then
    NOVO=0
    echo "==> Prefixo com Firecast já existe em $WINEPREFIX; só vou atualizar a configuração."
fi

echo "==> Preparando o prefixo Wine em $WINEPREFIX"
mkdir -p "$(dirname "$WINEPREFIX")"
"$W/wineboot" -u

if [ "$NOVO" = 1 ]; then
    echo "==> Winetricks: runtimes e fontes (demora um pouco)"
    winetricks -q vcrun2022 corefonts fontsmooth=rgb
    winetricks -q cjkfonts || echo "(cjkfonts falhou; japonês/coreano/chinês podem aparecer como quadrados)"
fi
winetricks -q win10
# gdiplus nativo da MS não carrega no Wine 11; usar o do próprio Wine
"$W/wine" reg add "HKCU\\Software\\Wine\\DllOverrides" /v gdiplus /d builtin /f >/dev/null

echo "==> Configurando fontes de reserva (emoji, símbolos, matemática, CJK, Unifont)"
"$W/wine" regedit /S "$("$W/winepath" -w "$AQUI/fontlink.reg")"

echo "==> DXVK 3.1.1 (Direct3D via Vulkan)"
DXVK_DEST="$HOME/.local/opt/wine-firecast-dxvk"
rm -rf "$DXVK_DEST"; cp -a "$AQUI/dxvk" "$DXVK_DEST"
BAK="$WINEPREFIX/dll-wine-antes-dxvk"
if [ ! -d "$BAK" ]; then
    mkdir -p "$BAK/system32" "$BAK/syswow64"
    for d in d3d8 d3d9 d3d10core d3d11 dxgi; do
        for s in system32 syswow64; do
            f="$WINEPREFIX/drive_c/windows/$s/$d.dll"
            if [ -f "$f" ]; then cp -p "$f" "$BAK/$s/"; fi
        done
    done
fi
mkdir -p "$HOME/.local/bin"
install -m755 "$AQUI/firecast-dxvk" "$HOME/.local/bin/firecast-dxvk"
if ls /usr/share/vulkan/icd.d/*.json >/dev/null 2>&1; then
    "$HOME/.local/bin/firecast-dxvk" on
else
    echo "    Nenhum driver Vulkan encontrado; DXVK fica desligado (use 'firecast-dxvk on' depois de instalar o driver)."
fi

if [ "$NOVO" = 1 ]; then
    echo "==> Baixando e instalando o Firecast"
    mkdir -p "$DL"
    curl -L --fail -o "$DL/firecast8_13_win64.exe" https://firecast.app/downloads/firecast8_13_win64.exe
    "$W/wine" "$DL/firecast8_13_win64.exe" /VERYSILENT /WINE
    "$W/wineserver" -w
fi
[ -f "$EXE" ] || { echo "Firecast.exe não encontrado em $EXE"; exit 1; }

echo "==> Criando o lançador e o atalho no menu"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
cat > "$HOME/.local/bin/firecast" <<'LANC'
#!/usr/bin/env bash
# Abre o Firecast com o Wine 11.21 com remendo de emoji.
W="$HOME/.local/opt/wine-firecast/bin"
export WINEPREFIX="$HOME/.local/share/wineprefixes/firecast"
export PATH="$W:$PATH"
EXE="$WINEPREFIX/drive_c/users/$USER/AppData/Local/Firecast/Firecast.exe"
cd "$(dirname "$EXE")" && exec "$W/wine" "$EXE" "$@"
LANC
chmod +x "$HOME/.local/bin/firecast"
cat > "$HOME/.local/share/applications/firecast.desktop" <<DESK
[Desktop Entry]
Name=Firecast
Comment=RPG de mesa online (Wine 11.21 com remendo de emoji)
Exec=$HOME/.local/bin/firecast
Type=Application
Categories=Game;RolePlaying;
StartupWMClass=firecast.exe
DESK
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo
echo "Pronto! Procure 'Firecast' no menu, ou rode:  ~/.local/bin/firecast"
