# nx2-imgui starter

An app, a [kaiHEN](https://github.com/ouncebrew/kaihen) plugin and a game mod for Switch 2, all with [Dear ImGui](https://github.com/ocornut/imgui) windows from [nx2-imgui](https://github.com/capibawa/nx2-imgui). Copy it to start your own.

- **The app** starts from hbmenu and draws on the GPU with [drako3d](https://github.com/ouncebrew/drako3d).
- **The plugin** shows its menu on top of games and the HOME menu, and a HUD that stays on screen while you play.
- **The game mod** shows its menu inside of one game, and can use its memory and replace its functions. It's a LayeredFS mod.

## Starting

1. [Create a repository from this template](https://github.com/new?template_owner=capibawa&template_name=nx2-imgui-starter), and clone it.
2. Delete the folders you don't need: `app/`, `plugin/` or `mod/`.
3. Change the names:

| Name | Where |
|---|---|
| The app's file | `APP` in the [Makefile](Makefile) |
| The app's title, author and version in hbmenu | `APP_TITLE`, `APP_AUTHOR` and `APP_VERSION` in the Makefile |
| The plugin's file | `PLUGIN` in the Makefile |
| The plugin's entry in the menu | `.Title` in [plugin/main.cpp](plugin/main.cpp) |
| The plugin's log and its settings | `.Name` in plugin/main.cpp |
| The mod's folder | `MOD` in the Makefile |
| The mod's log and its settings | `.Name` in [mod/main.cpp](mod/main.cpp) |
| The mod's version, author and summary | [mod/mod.ini](mod/mod.ini) |

`make` compiles all `.cpp` files in the three folders. The app can also have an `icon.jpg` with 256x256 pixels, and a `romfs/` folder, whose files are at `romfs:/` after `romfsInit()`.

## Building

You need Docker.

```sh
docker build -t nx2-imgui-starter .
docker run --rm -v "${PWD}:/work" nx2-imgui-starter make -j
```

This puts the files into `dist/`. GitHub also builds each push, and the files are on the page of the run in the "Actions" tab.

To update nx2-imgui, change `NX2_IMGUI_VERSION` in the [Dockerfile](Dockerfile) and build the image again.

## Installing

The plugin and the mod need kaiHEN from December 19, 2026 or later. Its last release is older, so [build it from source](https://github.com/ouncebrew/kaihen). If one of them doesn't work, look at the logs in `/logs` on the SD card.

### App

Copy `dist/switch` to the SD card, and start the app from hbmenu.

### Plugin

1. [Install nx2-imgui](https://github.com/capibawa/nx2-imgui#installing), which draws the windows. It has to be the version in the [Dockerfile](Dockerfile) or a newer one.
2. Copy `dist/kaihen` to the SD card and restart kaiHEN.
3. Hold **C** for half a second to open the menu, or press **ZL + ZR + -**.

### Game mod

1. Copy the folder in `dist/mods` into `/kaihen/contents/<title id>/mods/`.
2. Turn it on in nx2-imgui's [mods plugin](https://github.com/capibawa/nx2-imgui/blob/main/plugins/mods/README.md) and restart the game. Without that plugin, copy the mod's `subsdk9` into `/kaihen/contents/<title id>/exefs/` instead.
3. Press both sticks to open the menu.

## Learning more

- [ImGui in an app](https://github.com/capibawa/nx2-imgui/blob/main/docs/apps.md), [in a plugin](https://github.com/capibawa/nx2-imgui/blob/main/docs/plugins.md) and [inside of a game](https://github.com/capibawa/nx2-imgui/blob/main/docs/game-mods.md) have the functions and the limits.
- [The examples](https://github.com/capibawa/nx2-imgui/blob/main/examples/README.md) show more of what you can do, with clips.
- The app's setup and the code that shows each frame are in nx2-imgui's [`app.h`](https://github.com/capibawa/nx2-imgui/blob/main/examples/app/common/app.h). To change it, copy that file into `app/`.
- [`theme.h`](https://github.com/capibawa/nx2-imgui/blob/main/include/nx2-imgui/theme.h) has the colors and widgets of nx2-imgui's own plugins. Leave it out for Dear ImGui's look.

## License

[MIT No Attribution](LICENSE), so you can choose your own license. The files in `dist/` contain nx2-imgui and other libraries, so keep `licenses.txt` with them.
