#!/bin/bash
# Instala ou atualiza o servidor de CS2

DIR="/media/astral/7DFD-F7FB/Counter-Strike2-Server"
STEAMCMD_DIR="${DIR}/steamcmd"
CS2_DIR="${DIR}/cs2"

echo "Instalando/Atualizando o servidor de CS2 (AppID 730)..."
cd "${STEAMCMD_DIR}"
./steamcmd.sh +force_install_dir "${CS2_DIR}" +login anonymous +app_update 730 validate +quit

echo "Processo de instalação/atualização finalizado!"
