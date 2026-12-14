# shellcheck shell=bash
# Enable services
services=(avahi-daemon cups)

for svc in "${services[@]}"; do
  sudo systemctl enable "$svc.service" --now
done

if [[ "$machine_class" != laptop ]]; then
    sudo systemctl enable jellyfin.service --now
    "$script_dir/set_rclone.sh"
fi
