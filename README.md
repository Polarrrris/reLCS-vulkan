# reLCS-vulkan

reLCS (GTA Liberty City Stories, reverse engineered) with SDL2 and the librw Vulkan backend from
[librw-vulkan](https://github.com/Polarrrris/librw-vulkan), packaged as a PortMaster port. The game is built
from [reLCS](https://github.com/Polarrrris/reLCS), which is [reLCS-PS3](https://github.com/stingziz0u/reLCS-PS3)
(the most complete reLCS, with the fixes of the reStories and Nintendo 3DS ports) brought back to Linux
and handhelds. Made for and played on the R36S (Mali-G31, dArkOS).

No game data is included. You need the **PS2** version of the game (USA, SLUS-21423), converted with the
[reLCS Asset Converter](https://github.com/knackers4/res/releases/download/relcs/reLCSAssetConverter.exe).

## Install

1. Convert your copy of the PS2 game with the reLCS Asset Converter on a PC (Windows, or Wine on Linux).
2. Download `gtalcs.zip` from [Releases](../../releases) and unzip it into `roms/ports/`.
3. Copy the converter's output into `roms/ports/gtalcs/` (about 1.7 GB).
4. Start "Grand Theft Auto Liberty City Stories" from Ports.

The package:

- `gtalcs/reLCS_vk` is the Vulkan build, `gtalcs/reLCS` the OpenGL ES build (with `gtalcs/libs`, libglvnd's
  `libOpenGL`).
- The launcher runs `reLCS_vk` and paces it with vsync (60 fps) instead of the 30 fps limiter. If `reLCS_vk`
  can't start (no Vulkan driver, or glibc older than 2.38), it falls back to `reLCS`. To always run the
  OpenGL ES build (30 fps limiter), create an empty file `gtalcs/use_gles`.
- `gtalcs/reLCS.ini`: 640x480, Classic controls and the free camera (the player turns to where he walks, the
  right stick turns the camera, as on the PS2).
- `gtalcs/licenses/` holds the licenses of the libraries built into the binaries.

The first launch builds the Vulkan pipeline and texture caches in `gtalcs/vkcache`, so the first minutes
stutter more.

`port/` has the port's files in the PortMaster repository layout. The game binaries are only in the release
zip.

## Build from source

The simplest way is [reLCS](https://github.com/Polarrrris/reLCS), which has these changes applied. To apply
them to reLCS-PS3 yourself:

```sh
git clone https://github.com/stingziz0u/reLCS-PS3.git relcs
cd relcs
git checkout c27401a
# vendor/librw: librw-vulkan with the PS3 port's librw changes
git rm -rq vendor/librw && rm -rf vendor/librw
git clone https://github.com/Polarrrris/librw-vulkan.git vendor/librw
git -C vendor/librw checkout 45afec7 && rm -rf vendor/librw/.git
(cd vendor/librw && patch -p1 < /path/to/librw-ps3.patch)
git add vendor/librw && git commit -m "librw: librw-vulkan + the PS3 port's librw changes"
git am /path/to/relcs-vulkan.patch
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_FLAGS="-fno-strict-aliasing -fwrapv" \
  -DCMAKE_CXX_FLAGS="-fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks" \
  -DLIBRW_PLATFORM=GL3 -DLIBRW_GL3_GFXLIB=SDL2 -DLIBRW_GL3_VULKAN=ON -DLIBRW_TOOLS=OFF
cmake --build build -j
```

For the OpenGL ES build use `-DLIBRW_GL3_VULKAN=OFF -DLIBRW_FORCE_GLES=ON`. The flags
`-fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks` are needed with newer compilers, or the game
scripts break. For aarch64, cross-compile with a toolchain file and a Debian 13 sysroot (SDL2, Vulkan,
OpenAL, mpg123, libOpenGL).

- `librw-ps3.patch`: the PS3 port's changes to aap/librw 895556f (its RSX backend in `src/ps3`, big-endian
  and stream fixes), applied on librw-vulkan.
- `relcs-vulkan.patch`: the PC targets build again (PS3-only code behind `__PS3__`), the SDL2 platform layer
  and input from [nosro1/re3](https://github.com/nosro1/re3) `miami-sdl2`, the post effects and screen
  droplets on the Vulkan backend, a CMake build, Classic controls and the free camera by default with SDL2,
  and an error exit when the renderer can't start, so the launcher can fall back.

Saves from v0.1 can't be loaded: they were written in a broken layout. Since v1.0 the game saves its
native layout, as the 3DS and PS3 ports do; such saves move between PC (x86_64) and the R36S.

## Known issues

- Thin dark lines between road pieces (in every PC renderer so far).
- reLCS itself is unfinished: expect bugs.

## Credits

The [re3 team](https://github.com/GTAmodding/re3) for reLCS, the reStories team for
[reStories](https://github.com/knackers4/res) and its asset converter, Epic0522 for the reLCS fixes of the
[Nintendo 3DS port](https://github.com/Epic0522/REGTA-3DSPort-Complete), stingziz0u for
[reLCS-PS3](https://github.com/stingziz0u/reLCS-PS3), Nosro for the SDL2 port of re3/reVC, and aap for
[librw](https://github.com/aap/librw).

Grand Theft Auto: Liberty City Stories is © Rockstar Games / Take-Two Interactive. This project is not
affiliated with or endorsed by Rockstar Games or Take-Two Interactive.
