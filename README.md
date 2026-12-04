# wine-firecast

Wine 11.21 **não oficial** com um remendo para o [Firecast](https://firecast.app/pt_br/) mostrar emoji e outros caracteres fora do plano básico do Unicode (pares substitutos UTF-16 no GDI), no **Fedora 45 x86_64**.

No Wine oficial esses caracteres aparecem como dois quadradinhos ([bug 53929](https://bugs.winehq.org/show_bug.cgi?id=53929)).

## Baixar e instalar

Baixe [`wine-firecast.zip`](../../releases/latest/download/wine-firecast.zip) (última versão) e rode:

```
unzip wine-firecast.zip
cd wine-firecast
./instalar.sh
```

Descompacte pelo terminal (`unzip`). Alguns descompactadores gráficos perdem permissões e links simbólicos.
Rode como usuário normal (sem `sudo`); o script avisa se faltar algum pacote do Fedora.

Detalhes, desinstalação e como compilar: [LEIAME.txt](LEIAME.txt).

## O que vem junto

- Fontes de reserva com **Noto Emoji** primeiro (emoji em preto e branco: o GDI não desenha emoji colorido).
- **DXVK 3.1.1** (Direct3D via Vulkan), ligado por padrão se houver driver Vulkan. Para comparar ou se der problema gráfico:
  `firecast-dxvk off` / `firecast-dxvk on` / `firecast-dxvk status` (reabra o Firecast depois).

## Aviso

- A correção foi feita com ajuda de IA (Claude), por isso **não pode ser enviada ao projeto Wine** e problemas desta versão **não devem ser reportados ao WineHQ**.
- Testado só com o Firecast. Use num prefixo separado (o instalador já faz isso).

## Licença

Wine é LGPL 2.1. Este pacote é o código oficial `wine-11.21.tar.xz` + [`firecast-surrogates.patch`](firecast-surrogates.patch).
DXVK: [doitsujin/dxvk](https://github.com/doitsujin/dxvk) v3.1.1, licença zlib.
