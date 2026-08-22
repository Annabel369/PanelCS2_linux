#!/bin/bash
# Inicia o servidor de CS2

DIR="/media/astral/HD/Counter-Strike2-Server"
CS2_DIR="${DIR}/cs2"
EXECUTABLE="${CS2_DIR}/game/cs2.sh"

if [ ! -f "${EXECUTABLE}" ]; then
     echo "Erro: O executável do servidor CS2 não foi encontrado em:"
     echo "${EXECUTABLE}"
     echo "Por favor, execute o script ./install_server.sh primeiro para baixar os arquivos do servidor."
     exit 1
fi

echo "=========================================================="
echo "Iniciando o servidor de CS2 (Counter-Strike 2)..."
echo "=========================================================="
echo "Aviso: Para que o servidor seja visível na lista pública do jogo,"
echo "       você precisará configurar um GSLT (Game Server Login Token)."
echo "       Para adicioná-lo, edite este arquivo (start_server.sh) e adicione"
echo "       +sv_setsteamaccount SEUTOKENAQUI na linha de comando abaixo."
echo "=========================================================="
echo "Pressione CTRL+C para fechar o servidor."
echo ""

# Corrigido: Caminho completo das bibliotecas do jogo e do Metamod/CSSharp
export LD_LIBRARY_PATH="${CS2_DIR}/game/bin/linuxsteamrt64:${CS2_DIR}/game/csgo/bin/linuxsteamrt64:${CS2_DIR}/game/csgo/addons/metamod/bin/linuxsteamrt64:$LD_LIBRARY_PATH"

cd "${CS2_DIR}/game"

# Parâmetros padrão:
# -condebug: Salva o console em arquivo para diagnóstico
# -secure: Garante que Steam/VAC e os plugins carreguem corretamente
./cs2.sh -dedicated -secure -condebug -usercon +ip 0.0.0.0 +port 27015 +game_type 0 +game_mode 1 +map de_dust2
