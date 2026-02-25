# Keep system time driven by RTC/manual policy.
# Do not build/install systemd-timesyncd.
PACKAGECONFIG:remove = "timesyncd"
