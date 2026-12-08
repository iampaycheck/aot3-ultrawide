# A.O.T. 3 Ultrawide Gameplay Patch

A reversible resolution patch for Attack on Titan 3 on Windows. It replaces the stock 3440×1440 preset in Steam build `26917873`.

| Resolution | Format | Testing |
| --- | --- | --- |
| 2560×1600 | 16:10 | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |
| 5120×1440 | 32:9 | Tested in gameplay. The pause, loading, and dialogue history screens can still show black strips. |
| 5120×2160 | 5K2K ultrawide | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |
| 5120×2880 | 5K (16:9) | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |
| 5760×1080 | 48:9 (triple monitor) | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |
| 7680×1440 | 48:9 (triple monitor) | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |
| 7680×2160 | 32:9 (dual UHD) | Apply and restore verified on a copy of the supported executable. Live display testing is pending. |

## Install

1. Close the game and download this repository using **Code → Download ZIP**. Extract it to a folder.
2. Open the folder named for your resolution and double-click its `.cmd` launcher. For all seven presets in one menu, use **Run AOT3 Resolution Patcher.cmd** in `resolution-patcher`.
3. Choose **Check compatibility**, then run the launcher again and choose **Apply**. If prompted for the game folder, use Steam's **Manage → Browse local files** to find it.
4. Start the game and select your new resolution in its display settings.

Each resolution uses the same slot. To switch, select the new resolution in the patcher. If the original backup is missing, choose **Restore original** before applying a different resolution. The patcher checks the SHA-256 of supported game executables, saves a backup, and verifies the patched file. The standalone demo uses a different executable. Recheck compatibility after a Steam update.

## Restore

Close the game, open the resolution patcher, and choose **Restore original**. Steam's **Verify integrity of game files** can also restore the stock executable.

The 2560×1600, 5120×2880, 5760×1080, 7680×1440, and 7680×2160 launchers use the `resolution-patcher` folder from the same ZIP. Keep the extracted folder structure together. The patch runs locally and requires your own installed copy of the game. The uploader tested the 32:9 patch in gameplay. ChatGPT assisted with the patcher and documentation.
