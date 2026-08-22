#!/bin/bash

# Configurações - Aponta para a pasta correta do servidor CS2 no HD externo
SERVER_DIR="/media/astral/HD/Counter-Strike2-Server/cs2/game/csgo"
# Usando o repositório oficial do roflmuffin com a versão mais recente (v1.0.371)
DOWNLOAD_URL="https://github.com/roflmuffin/CounterStrikeSharp/releases/download/v1.0.371/counterstrikesharp-with-runtime-linux-1.0.371.zip"
TEMP_DIR="/tmp/cssharp_update"

echo "Iniciando atualização do CounterStrikeSharp..."

# Criar pasta temporária
mkdir -p $TEMP_DIR

# Baixar a versão oficial
echo "Baixando v280 oficial..."
wget -q --show-progress -O $TEMP_DIR/cssharp.zip $DOWNLOAD_URL

# Garantir que a pasta de destino existe no SSD
mkdir -p $SERVER_DIR

# Extrair diretamente no servidor
echo "Extraindo..."
unzip -o $TEMP_DIR/cssharp.zip -d $SERVER_DIR

# Corrigir flag GNU_STACK (exFAT não suporta pilha executável)
echo "Corrigindo flag GNU_STACK do .so (necessário para exFAT)..."
SO_FILE="$SERVER_DIR/addons/counterstrikesharp/bin/linuxsteamrt64/counterstrikesharp.so"
cp "$SO_FILE" /tmp/cssharp_fix.so
python3 -c "
import struct
f = open('/tmp/cssharp_fix.so', 'r+b')
f.seek(32); phoff = struct.unpack('<Q', f.read(8))[0]
f.seek(54); phsize = struct.unpack('<H', f.read(2))[0]; phnum = struct.unpack('<H', f.read(2))[0]
for i in range(phnum):
    o = phoff + i * phsize; f.seek(o); pt = struct.unpack('<I', f.read(4))[0]
    if pt == 0x6474e551:
        f.seek(o+4); fl = struct.unpack('<I', f.read(4))[0]
        if fl & 1: f.seek(o+4); f.write(struct.pack('<I', fl & ~1)); print('GNU_STACK RWE -> RW: OK')
        break
f.close()
"
cp /tmp/cssharp_fix.so "$SO_FILE"
rm /tmp/cssharp_fix.so

# Limpar arquivos temporários
rm -rf $TEMP_DIR
echo "Atualização concluída com sucesso!"
