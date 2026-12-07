# A.O.T. 3 Ultrawide Gameplay Patch

A reversible resolution patch for Attack on Titan 3 on Windows. It replaces the stock 3440×1440 preset in Steam build `26917873`.

| Resolution | Variant | Testing |
| --- | --- | --- |
| 5120×1440 | [32:9 patcher](5120x1440/) | Tested in gameplay at 32:9. The pause, loading, and dialogue history screens can still show black strips. |
| 5120×2160 | [5K2K patcher](5120x2160/) | Apply and restore verified on copies of the supported executable. Live display testing is pending. |

## Install

1. Close the game and download this repository using **Code → Download ZIP**. Extract it to a folder.
2. Open the folder for your resolution. Keep the `.cmd` and `.ps1` files together, then double-click the `.cmd` launcher.
3. Choose **Check compatibility**, then **Apply**. If prompted for the game folder, use Steam's **Manage → Browse local files** to find it.
4. Start the game and select your new resolution in its display settings.

Each variant uses the same resolution slot. To switch variants, restore the stock preset first, then apply the other patch. The patcher checks the SHA-256 of supported game executables, saves a backup, and verifies the patched file. The standalone demo uses a different executable. Recheck compatibility after a Steam update.

## Restore

Close the game, open the patcher you applied, and choose **Restore original**. Steam's **Verify integrity of game files** can also restore the stock executable.

The repository contains the PowerShell source and a launcher for each variant. The patch runs locally and requires your own installed copy of the game. The uploader tested the 32:9 patch in gameplay. ChatGPT assisted with the patcher and documentation.
