# shellcheck shell=bash
# Enable services
services=(avahi-daemon cups jellyfin)

for svc in "${services[@]}"; do
  sudo systemctl enable "$svc.service" --now
done

# Set up Rclone config (desktop only)
if [[ "$(yadm config local.class)" != "laptop" ]]; then
    "$script_dir/set_rclone.sh"
fi
