#!/bin/bash
# reLCS: https://github.com/Polarrrris/reLCS (from reLCS-PS3, with SDL2)
# reLCS_vk: librw with a Vulkan renderer, https://github.com/Polarrrris/librw-vulkan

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

GAMEDIR="/$directory/ports/gtalcs"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

if [ ! -f "$GAMEDIR/models/gta3.img" ]; then
  pm_message "Missing game files. Copy the PS2 game files converted with the reLCS Asset Converter to ports/gtalcs."
  sleep 5
  pm_finish
  exit 1
fi

chmod +x reLCS reLCS_vk
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"

# Vulkan: pace with vsync instead of the 30 fps limiter, which busy-waits
FL=$(sed -n 's/^FrameLimiter=//p' reLCS.ini)
VS=$(sed -n 's/^VSync=//p' reLCS.ini)
sed -i -e 's/^FrameLimiter=.*/FrameLimiter=0/' -e 's/^VSync=.*/VSync=1/' reLCS.ini

$GPTOKEYB "reLCS_vk" &
pm_platform_helper "$GAMEDIR/reLCS_vk"
START=$SECONDS
./reLCS_vk
# no usable Vulkan driver: reLCS_vk fails at startup, fall back to OpenGL ES
if [ $? -ne 0 ] && [ $((SECONDS - START)) -lt 10 ]; then
  pm_gptokeyb_finish
  sed -i -e "s/^FrameLimiter=.*/FrameLimiter=$FL/" -e "s/^VSync=.*/VSync=$VS/" reLCS.ini
  $GPTOKEYB "reLCS" &
  ./reLCS
fi

pm_finish
