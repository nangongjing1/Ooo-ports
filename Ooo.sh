#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# 变量
GAMEDIR="/$directory/ports/Ooo"

# 接管日志
cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

echo "Starting Ooo"

# 赋予执行权限
$ESUDO chmod +x "$GAMEDIR/gmloadernext.aarch64"
$ESUDO chmod +x "$GAMEDIR/tools/patchscript"

# 环境变量
export LD_LIBRARY_PATH="$GAMEDIR/lib:$GAMEDIR/libs:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# 首次启动：把 gamedata 里的 Windows 版数据转换成 GMLoaderNext 可用的 game.droid
if [ ! -f "$GAMEDIR/install_completed" ]; then
    if [ ! -f "$GAMEDIR/gamedata/data.win" ]; then
        pm_message "data.win not found in gamedata, please copy the Steam game files into Ooo/gamedata first."
        sleep 5
        pm_finish
        exit 1
    fi
    if [ -f "$controlfolder/utils/patcher.txt" ]; then
        export PATCHER_FILE="$GAMEDIR/tools/patchscript"
        export PATCHER_GAME="Ooo"
        export PATCHER_TIME="2 to 5 minutes"
        export ESUDO
        export controlfolder
        export DEVICE_ARCH
        source "$controlfolder/utils/patcher.txt"
        $ESUDO kill -9 $(pidof gptokeyb) 2>/dev/null
    else
        echo "This port requires the latest PortMaster, please update it."
    fi
fi

if [ ! -f "$GAMEDIR/install_completed" ]; then
    pm_message "Installation failed, see patchlog_error.txt in the port folder."
    sleep 5
    pm_finish
    exit 1
fi

# 启动 gptokeyb 与游戏
$GPTOKEYB "gmloadernext.aarch64" -c "Ooo.gptk" &
pm_platform_helper "$GAMEDIR/gmloadernext.aarch64" >/dev/null
./gmloadernext.aarch64 -c gmloader.json

# 收尾
pm_finish
