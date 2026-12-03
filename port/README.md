## Notes

Thanks to the [re3](https://github.com/GTAmodding/re3) team for reLCS, the reStories team for
[reStories](https://github.com/knackers4/res) and its asset converter, stingziz0u for
[reLCS-PS3](https://github.com/stingziz0u/reLCS-PS3), Epic0522 for the reLCS fixes of the Nintendo 3DS port,
and [Nosro1](https://github.com/nosro1/re3) for the SDL2 port of re3/reVC.

The game is built from [reLCS](https://github.com/Polarrrris/reLCS). The Vulkan renderer is
[librw-vulkan](https://github.com/Polarrrris/librw-vulkan). On devices with a Vulkan driver the game uses it
(`reLCS_vk`), otherwise it falls back to OpenGL ES (`reLCS`). The first launch is slower while shaders and
textures are cached in `ports/gtalcs/vkcache`. To always run the OpenGL ES build, create an empty file
`ports/gtalcs/use_gles`.

## Installation

reLCS needs the files of the **PS2** version (USA, SLUS-21423), converted on a PC with the
[reLCS Asset Converter](https://github.com/knackers4/res/releases/download/relcs/reLCSAssetConverter.exe).
Copy the converter's output into `ports/gtalcs/`. The data takes about 1.7 GB.

The player turns to where he walks and the right stick turns the camera (Classic controls and the free
camera). If needed, readjust analog sticks sensitivity/deadzone by changing
[Left,Right]StickSens[X,Y] or [Left,Right]StickDeadzone values in reLCS.ini.

reLCS is unfinished: expect bugs.
