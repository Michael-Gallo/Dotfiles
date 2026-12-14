#!/bin/sh
# Daily cron example
# 0 6 * * * "$HOME/.bin/backup.sh"

# Keep existing cloud schedules working. Never redirect an old NAS job.
if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != cloud ]; }; then
    echo "Usage: backup.sh" >&2
    exit 2
fi

for name in Music Documents Pictures; do
    echo "$name to Backblaze"
    if ! rclone sync --skip-links --transfers 32 "/mnt/storage/$name" "b2crypt:/$name"; then
        notify-send -u critical "Backup Failed" "$name sync failed"
        exit 1
    fi
done

echo "Backblaze backup complete"
