# nx2-imgui starter

This is an app, a [kaiHEN](https://github.com/ouncebrew/kaihen) plugin and a game mod for Switch 2, ready to build. All three show [Dear ImGui](https://github.com/ocornut/imgui) windows with [nx2-imgui](https://github.com/capibawa/nx2-imgui). Copy it to start your own.

- **The app** starts from hbmenu and draws on the GPU with [drako3d](https://github.com/ouncebrew/drako3d).
- **The plugin** has a menu on top of games and the HOME menu, and a HUD that stays on screen while you play.
- **The game mod** has a menu inside of one game, and can use its memory and replace its functions. This is experimental and was only tested in a few games.

## Starting

1. [Create a repository from this template](https://github.com/new?template_owner=capibawa&template_name=nx2-imgui-starter) and clone it.
2. Delete the folders you don't need: `app/`, `plugin/` or `mod/`.
3. Change the names:

| File | What to change |
|---|---|
| [`Makefile`](Makefile) | `APP`, `PLUGIN` and `MOD` are the names on the SD card. `APP_TITLE`, `APP_AUTHOR` and `APP_VERSION` are shown in hbmenu. |
| [`plugin/main.cpp`](plugin/main.cpp) | `Title` is the name in the list of plugins. `Version`, `Author` and `Repository` are shown under "Plugin details". `Name` is for the log and the settings. |
| [`mod/main.cpp`](mod/main.cpp) | `Name` is for the log and the settings. |
| [`mod/mod.ini`](mod/mod.ini) | The version, author and summary are shown in the mods plugin. |

The titles of the windows are in the three `main.cpp` files.

`make` compiles all `.cpp` files directly in these folders. The app can have two more things:

- An icon for hbmenu, `app/icon.jpg`, with 256x256 pixels.
- A folder `app/romfs/`. Its files are at `romfs:/` after `romfsInit()`.

The app's setup is in nx2-imgui's [`app.h`](https://github.com/capibawa/nx2-imgui/blob/main/examples/app/common/app.h). If you want to change it, copy that file into `app/`.

## Building

You need Docker.

```sh
docker build -t nx2-imgui-starter .
docker run --rm -v "${PWD}:/work" nx2-imgui-starter make -j4
```

You find the files in `dist/` then. GitHub also builds each push. To download those files, open the run in the "Actions" tab.

To update nx2-imgui, change `NX2_IMGUI_VERSION` in the [Dockerfile](Dockerfile) and run both commands again.

## Installing

The plugin and the mod need [kaiHEN 1.0.0](https://github.com/ouncebrew/kaihen/releases/latest) or later.

### App

Copy `dist/switch` to the SD card and start the app from hbmenu. Press **+** to close it.

### Plugin

1. [Install nx2-imgui](https://github.com/capibawa/nx2-imgui#installing), in the version from the [Dockerfile](Dockerfile) or a newer one.
2. Copy `dist/kaihen` to the SD card and restart kaiHEN.
3. Hold **C** for half a second to open the menu. If your controller has no C button, press **ZL + ZR + -**. **B** goes back.

If it doesn't work, press "View log" in "Plugin details". If the plugin isn't listed there, look at its log in `/logs` on the SD card.

### Game mod

1. Copy the folder in `dist/mods` into `/kaihen/contents/<title id>/mods/`.
2. Turn it on in the [mods plugin](https://github.com/capibawa/nx2-imgui/blob/main/plugins/mods/README.md) and restart the game.
3. Press both sticks to open or close the menu.

Without the mods plugin, copy the mod's `subsdk9` into `/kaihen/contents/<title id>/exefs/` instead, if there isn't one already.

If it doesn't work, look at its log in `/logs` on the SD card.

## Learning more

- [ImGui in an app](https://github.com/capibawa/nx2-imgui/blob/main/docs/apps.md)
- [ImGui in a plugin](https://github.com/capibawa/nx2-imgui/blob/main/docs/plugins.md)
- [ImGui inside of a game](https://github.com/capibawa/nx2-imgui/blob/main/docs/game-mods.md)
- [Theme and controls](https://github.com/capibawa/nx2-imgui/blob/main/docs/theme.md), to make any of them look and work like our menus
- [Examples](https://github.com/capibawa/nx2-imgui/blob/main/examples/README.md) of all three, with clips

## License

[MIT No Attribution](LICENSE), so you can choose your own license. The files in `dist/` contain nx2-imgui and other libraries, so keep `licenses.txt` with them.
