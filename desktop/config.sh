# Does not work when run in chroot
cd ~
# Install Yay
yes | sudo pacman -S --needed git base-devel && git clone https://aur.archlinux.org/yay.git && cd yay && yes | makepkg -si
# Install required packages from Yay
yes | yay -S mkinitcpio-firmware konsave epson-inkjet-printer-escpr2 opencl-amd protonup-qt-bin jamesdsp-pipewire-bin rustdesk-bin gemini-cli
# Required for AMD Video Encoding Handbrake
yes | yay -S  amf-amdgpu-pro
# Linux Modules Hook to stop issues by kernel updates
sudo systemctl enable --now linux-modules-cleanup
# QEMU virtualization services
sudo systemctl enable libvirtd
# Printer services
sudo systemctl enable cups.service
# DNS
sudo systemctl enable --now systemd-resolved
# Power profiles daemon
sudo systemctl enable --now power-profiles-daemon
# Download monitor ICM profile
cd ~/Documents/
curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/EX240N.icm
# Apply SDDM Wayland
sudo mkdir /etc/sddm.conf.d/
cd /etc/sddm.conf.d/
sudo curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/10-wayland.conf
# Konsave KDE config import - if wallpaper and icon does not apply, they are located in ~/.local/share/wallpapers and ~/.local/share/icons
cd ~/
curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/arch.knsv
konsave -i arch.knsv
konsave -a arch
#OpenRGB Config
mkdir ~/.config/OpenRGB/
cd ~/.config/OpenRGB/
curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/OpenRGB.json
curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/Profile.orp
# Wi-Fi country (wireless-regdb), without it Linux uses the restrictive "unknown country" rules
sudo sed -i 's/^#WIRELESS_REGDOM="GB"/WIRELESS_REGDOM="GB"/' /etc/conf.d/wireless-regdom
# Disable Wi-Fi power save on all networks (2 = off), gives much better speeds on the RTL8922AE
printf '[connection]\nwifi.powersave=2\n' | sudo tee /etc/NetworkManager/conf.d/wifi-powersave-off.conf
# Keep the current Wi-Fi connection on 5GHz, as it sometimes falls back to 2.4GHz when it does not need to
# Note - this also blocks 6GHz. If the router gets 6GHz, undo with: sudo nmcli connection modify "WIFI NAME" 802-11-wireless.band ""
nmcli -t -f UUID,TYPE connection show --active | awk -F: '/802-11-wireless/{print $1}' | xargs -r -I{} sudo nmcli connection modify {} 802-11-wireless.band a
# Bluetooth
sudo modprobe btusb
sudo systemctl enable bluetooth
# Motherboard Sensors
sudo modprobe nct6775
# Install slower packages from Yay (separated so it can be commented out for quicker testing runs of script)
yes | yay -S bolt-launcher bambustudio-bin zapzap
# Note - QT broken currently on a few apps. QTWEBENGINE_FORCE_USE_GBM=0 as enviroment variable required for Kmail & ZapZap
# Remove subvolid on btrfs mounts as it breaks restores
sudo sed -i '/subvolid=[0-9]*/s/subvolid=[0-9]*,//g' /etc/fstab
# Remove consolefont hook to stop error for missing config
sudo sed -i 's/consolefont//g' /etc/mkinitcpio.conf
# Virtual 5.1 Upmix Audio
sudo mkdir /usr/share/pipewire/pipewire.conf.d/
cd /usr/share/pipewire/pipewire.conf.d/
sudo curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/refs/heads/main/desktop/25-sink-upmix-5.1.conf
systemctl --user restart pipewire.service
# Timeshift Config
cd /etc/timeshift
sudo rm /etc/timeshift/default.json
sudo curl -O https://raw.githubusercontent.com/imdabossou/archinstallconfig/main/desktop/default.json
sudo systemctl enable cronie
sudo timeshift --btrfs
sudo timeshift --check
# AutoUpdate
curl --silent https://raw.githubusercontent.com/cmuench/pacman-auto-update/master/install.sh | bash
# Restart to apply changes (disabled until script completed)
sudo reboot now
