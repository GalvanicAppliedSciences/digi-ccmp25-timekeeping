# digi-ccmp25-timekeeping

Yocto customizations for reliable RTC timekeeping on `ccmp25-dvk` in offline UTC operation.

Versions:
- Digi Embedded Yocto (DEY): `5.0-r3`
- Yocto Project release: `scarthgap`

Reference:
- https://docs.digi.com/resources/documentation/digidocs/embedded/dey/5.0/ccmp25/bsp-rtc_r_stm.html

## Goal

Keep the device in Coordinated Universal Time (UTC), offline, using the external battery-backed RTC (RV3028), with no network time sync daemon.

## Problem (Before Fix)

On the original setup, kernel `HCTOSYS` used `rtc0`, which mapped to the internal STM32 RTC.
After reboot, system time was restored close to `00:00:00` instead of the value previously written.

## Reproduction (Before Fix)

1. Disable time sync first:

```bash
timedatectl set-ntp false
systemctl stop systemd-timesyncd
systemctl disable systemd-timesyncd
```

2. Check RTC mapping:

```bash
cat /sys/class/rtc/rtc0/name
cat /sys/class/rtc/rtc1/name
zcat /proc/config.gz | grep RTC_HCTOSYS_DEVICE
```

Observed:
- `rtc0` = `stm32_rtc` (internal)
- `rtc1` = `rtc-rv3028` (external)
- `CONFIG_RTC_HCTOSYS_DEVICE="rtc0"`

3. Write time to `rtc0`, then reboot:

```bash
date -u -s "2026-02-22 12:34:56"
hwclock --systohc -f /dev/rtc0 --utc
sync
reboot
```

4. After reboot, read system/RTC state:

```bash
date -u
dmesg | grep -i "setting system clock"
hwclock -r -f /dev/rtc0 --utc
hwclock -r -f /dev/rtc1 --utc
```

Failure signature:
- kernel log showed STM32 RTC setting clock near midnight
- system time came back around `2026-02-22 00:00:xx UTC`

## Implemented Fix

`meta-ccmp25-timekeeping` layer includes:
- DTS alias change: external RV3028 is `rtc0`, internal STM32 RTC is `rtc1`
- UTC RTC policy: `/etc/adjtime` set to `UTC`
- default image policy to avoid auto time sync

Validation command used after the fix:

```bash
date -u -s "2026-02-22 12:34:56"
hwclock --systohc -f /dev/rtc0 --utc
sync
reboot
```

After reboot:

```bash
date -u
dmesg | grep -i "setting system clock"
cat /sys/class/rtc/rtc0/name
```

Results:
- system time came back correctly from RTC (`2026-02-24 16:30:xx UTC` in validation run)
- kernel log showed RV3028 restoring boot time (`rtc-rv3028 0-0052: setting system clock ...`)
- `rtc0` is `rtc-rv3028 0-0052`

## Service (Time Sync)

Time sync service policy is intentionally disabled for offline operation:
- `systemd-timesyncd` is removed from `systemd` package configuration
- no timesync service is enabled by default in the image

Expected runtime state:

```bash
systemctl status systemd-timesyncd
# Unit systemd-timesyncd.service could not be found.

timedatectl status
# NTP service: n/a
# RTC in local TZ: no
```

## Layer Setup

Add this layer in `conf/bblayers.conf`:

```conf
/path/to/digi-ccmp25-timekeeping/meta-ccmp25-timekeeping \
```

## Build

```bash
cd <your-yocto-build-dir>
source dey-setup-environment
bitbake core-image-base
bitbake core-image-base-swu
```
