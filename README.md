# nx2-imgui starter

A [kaiHEN](https://github.com/ouncebrew/kaihen) plugin and a game mod for Switch 2, both with a [Dear ImGui](https://github.com/ocornut/imgui) menu from [nx2-imgui](https://github.com/capibawa/nx2-imgui). Copy it to start your own.

- **The plugin** shows its menu on top of games and the HOME menu, and a HUD that stays on screen while you play.
- **The game mod** shows its menu inside of one game, and can use its memory and replace its functions. It's a LayeredFS mod.

## Starting

1. [Create a repository from this template](https://github.com/new?template_owner=capibawa&template_name=nx2-imgui-starter), and clone it.
2. Delete `plugin/` or `mod/` if you only need one of them.
3. Choose the names:
   - **Plugin:** `PLUGIN` in the [Makefile](Makefile) names the file, and `.Name` in [plugin/main.cpp](plugin/main.cpp) the plugin's entry in the menu, its log and its settings.
   - **Mod:** `MOD` in the Makefile names the folder, and `.Name` in [mod/main.cpp](mod/main.cpp) the mod's log and its settings. [mod.ini](mod/mod.ini) has the version, author and summary.

`make` compiles all `.cpp` files in the two folders.

## Building

You need Docker.

```sh
docker build -t nx2-imgui-starter .
docker run --rm -v "${PWD}:/work" nx2-imgui-starter make -j
```

This puts the files into `dist/`. GitHub also builds each push, and the files are on the page of the run in the "Actions" tab.

## Installing

Both need kaiHEN from December 19, 2026 or later.

- **Plugin:** [install nx2-imgui](https://github.com/capibawa/nx2-imgui#installing), which draws the windows. It has to be the version in the Dockerfile or a newer one. Then copy `dist/kaihen` to the SD card and restart kaiHEN. Hold **C** for half a second to open the menu, or press **ZL + ZR + -**.
- **Mod:** copy the folder in `dist/mods` into `/kaihen/contents/<title id>/mods/`, turn it on in nx2-imgui's [mods plugin](https://github.com/capibawa/nx2-imgui/blob/main/plugins/mods/README.md) and restart the game. Without that plugin, copy its `subsdk9` into `/kaihen/contents/<title id>/exefs/` instead. Press both sticks to open the menu.

If something doesn't work, look at the logs in `/logs` on the SD card.

## Next

- [ImGui in a plugin](https://github.com/capibawa/nx2-imgui/blob/main/docs/plugins.md) and [ImGui inside of a game](https://github.com/capibawa/nx2-imgui/blob/main/docs/game-mods.md) have the functions and the limits.
- [The examples](https://github.com/capibawa/nx2-imgui/blob/main/examples/README.md) show more of what you can do, with clips.
- [`theme.h`](https://github.com/capibawa/nx2-imgui/blob/main/include/nx2-imgui/theme.h) has the colors and widgets of nx2-imgui's own plugins. Leave it out for Dear ImGui's look.
- To update nx2-imgui, change `NX2_IMGUI_VERSION` in the [Dockerfile](Dockerfile) and build the image again.

## License

[MIT No Attribution](LICENSE), so you can choose your own license. The files in `dist/` contain nx2-imgui and other libraries, so keep `licenses.txt` with them.
