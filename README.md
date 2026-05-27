# mnm-linux-fix

Open source workaround for the Monsters & Memories Linux launcher when the native launcher's `Play` button does nothing.

This project uses the official Linux AppImage for patching and login, but launches the game client directly through `umu-run` for actual play. That matches the workaround currently documented on the wiki, while avoiding a static Steam launch token.

It is not affiliated with Niche Worlds.

## What It Does

- Installs the official `MonstersAndMemories_amd64.AppImage` into a stable directory.
- Extracts the AppImage so the native launcher can be run outside the AppImage runtime.
- Installs a `run-native-launcher.sh` wrapper for patching and login.
- Installs a `run-direct-client.sh` wrapper that:
  - reads the current login token from `launcher.db`
  - launches `mnm.exe` with `umu-run`
  - uses `--popupwindow`
  - falls back to `--patchme` if no token exists yet
  - falls back to the native launcher if the client has not been patched yet
- Reuses the latest token automatically after you sign in again.

## Why This Exists

As of the wiki revision dated May 4, 2026, one common Linux failure mode is:

- the native launcher opens
- patching works
- clicking `Play` does nothing

The wiki documents direct UMU launch as a workaround. This project packages that workaround into reusable scripts.

Sources:

- https://monstersandmemories.miraheze.org/wiki/MnM_on_Linux
- https://account.monstersandmemories.com/launcher

## Requirements

Minimum:

- `umu-run`
- `sqlite3`
- `bash`
- the official Monsters & Memories AppImage

For the native launcher:

- `webkit2gtk-4.1`
- `libsoup3`
- `gtk3`

Optional but recommended:

- Steam installed, with `Proton Hotfix` or `Proton Experimental`

## Install

```bash
git clone <your-repo-url> mnm-linux-fix
cd mnm-linux-fix
./install.sh --appimage /path/to/MonstersAndMemories_amd64.AppImage
```

Default install location:

- `~/Applications/MonstersAndMemories`

Override it if needed:

```bash
./install.sh \
  --appimage /path/to/MonstersAndMemories_amd64.AppImage \
  --install-dir /some/other/path
```

## Steam Setup

Use the direct client wrapper as the non-Steam game target:

- `~/Applications/MonstersAndMemories/run-direct-client.sh`

Do not force a Steam Play compatibility tool for this shortcut. The wrapper already uses `umu-run` and a Proton build directly.

If you want to patch or log in again, run:

- `~/Applications/MonstersAndMemories/run-native-launcher.sh`

## Typical Flow

1. Run `run-native-launcher.sh`
2. Log in
3. Let the launcher patch/update
4. Close the launcher
5. Start `run-direct-client.sh` from Steam

On a brand new install, `run-direct-client.sh` will detect that the game client is not present yet and open the native launcher automatically.

If the token expires later, open `run-native-launcher.sh`, log in again, and the direct wrapper will pick up the new token automatically.

## Environment Overrides

`run-native-launcher.sh` supports:

- `MNM_WINEPREFIX`
- `MNM_PROTONPATH`
- `MNM_ENABLE_WAYLAND_PRELOAD=1`

`run-direct-client.sh` supports:

- `WINEPREFIX`
- `PROTONPATH`
- `GAMEID`
- `MNM_LAUNCHER_DB`

## Known Limits

- This does not fix the upstream launcher bug itself.
- It works around play by bypassing the launcher's internal game-start path.
- Steam shortcut creation is still manual in this version.

## License

MIT
