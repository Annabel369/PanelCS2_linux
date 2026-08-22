#!/bin/bash
set -e

SERVER_DIR="/media/astral/HD/Counter-Strike2-Server/cs2/game/csgo"
TEMP_DIR="/tmp/cs2_plugin_updater"

echo "================================================="
echo "   Auto-Updater de Plugins CS2 (com patch exFAT) "
echo "================================================="

mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

# Função para baixar e instalar plugin do GitHub
update_github_plugin() {
    REPO=$1
    ASSET_PATTERN=$2
    NAME=$3

    echo ""
    echo ">>> Atualizando $NAME ($REPO)..."
    
    # Obter URL do último release (Linux) usando Python para ler o JSON da API do GitHub
    DOWNLOAD_URL=$(curl -sL "https://api.github.com/repos/$REPO/releases/latest" | python3 -c "
import sys, json, re
data = json.load(sys.stdin)
url = next((a['browser_download_url'] for a in data.get('assets', []) if re.search(r'$ASSET_PATTERN', a['name'], re.IGNORECASE)), None)
if url: print(url)
else: sys.exit(1)
" 2>/dev/null)

    if [ -z "$DOWNLOAD_URL" ]; then
        echo "ERRO: Não foi possível encontrar a versão Linux mais recente para $NAME."
        return 1
    fi

    FILENAME=$(basename "$DOWNLOAD_URL")
    echo "Baixando: $FILENAME"
    wget -q --show-progress -O "$FILENAME" "$DOWNLOAD_URL"

    echo "Extraindo no servidor..."
    if [[ "$FILENAME" == *.zip ]]; then
        unzip -q -o "$FILENAME" -d "$SERVER_DIR"
    elif [[ "$FILENAME" == *.tar.gz ]]; then
        tar xzf "$FILENAME" --no-same-owner -C "$SERVER_DIR"
    fi
    
    rm "$FILENAME"
    echo "$NAME atualizado com sucesso!"
}

# Atualizar cada plugin
update_github_plugin "roflmuffin/CounterStrikeSharp" "with-runtime-linux.*\.(zip|tar\.gz)" "CounterStrikeSharp"
update_github_plugin "Source2ZE/MultiAddonManager" "linux.*\.(zip|tar\.gz)" "MultiAddonManager"
update_github_plugin "Source2ZE/CleanerCS2" "CleanerCS2.*\.(zip|tar\.gz)" "CleanerCS2"
update_github_plugin "Source2ZE/CS2Fixes" "linux.*\.(zip|tar\.gz)" "CS2Fixes"

echo ""
echo "================================================="
echo "Aplicando Patch exFAT (GNU_STACK) nos plugins..."
echo "================================================="

# O script Python varre e corrige as permissões de memória de todos os .so dos addons para rodar no exFAT
python3 -c "
import os, struct, glob

addons_path = '$SERVER_DIR/addons'
so_files = glob.glob(os.path.join(addons_path, '**', '*.so'), recursive=True)

for filepath in so_files:
    try:
        with open(filepath, 'r+b') as f:
            magic = f.read(4)
            if magic != b'\x7fELF': continue
            
            # Verificar se é 64-bit
            f.seek(4)
            if f.read(1) != b'\x02': continue

            f.seek(32); phoff = struct.unpack('<Q', f.read(8))[0]
            f.seek(54); phsize = struct.unpack('<H', f.read(2))[0]
            phnum = struct.unpack('<H', f.read(2))[0]
            
            for i in range(phnum):
                offset = phoff + i * phsize
                f.seek(offset)
                pt = struct.unpack('<I', f.read(4))[0]
                if pt == 0x6474e551: # PT_GNU_STACK
                    f.seek(offset + 4)
                    flags = struct.unpack('<I', f.read(4))[0]
                    if flags & 1: # Tem permissão de execução
                        new_flags = flags & ~1
                        f.seek(offset + 4)
                        f.write(struct.pack('<I', new_flags))
                        print(f'Corrigido: {os.path.basename(filepath)}')
                    break
    except Exception as e:
        pass
"

# Limpeza
rm -rf "$TEMP_DIR"

echo ""
echo "Tudo pronto! Seus plugins estão na versão mais recente e com os patches necessários aplicados."
