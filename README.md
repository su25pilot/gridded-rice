# Made by @su25pilot and @fenstic

waybar/ → ~/.config/waybar/   
quickshell/ → ~/.config/quickshell/

INSTRUCTIONS
1. Create the directories if they do not exist:
```bash
mkdir -p ~/.config/waybar ~/.config/quickshell
```
2. Copy the files from the cloned repository into ~/.config/:
``` bash
cp -r path-to-repo/waybar/* ~/.config/waybar/
cp -r path-to-repo/quickshell/* ~/.config/quickshell/
```
Alternatively, copy them one by one:
```bash
cp path-to-installation/waybar/config-top ~/.config/waybar/
cp path-to-installation/waybar/config-bottom ~/.config/waybar/
cp path-to-installation/waybar/style.css ~/.config/waybar/
cp path-to-installation/waybar/grid.frag ~/.config/quickshell/
cp path-to-installation/waybar/grid.frag.qsb ~/.config/quickshell/
cp path-to-installation/waybar/Launcher.qml ~/.config/quickshell/
cp path-to-installation/waybar/shell.qml ~/.config/quickshell/
```
