ROOTFS_POSTPROCESS_COMMAND:append = " ccmp25_time_policy_config;"

ccmp25_time_policy_config() {
    install -d ${IMAGE_ROOTFS}${sysconfdir}

    # Persist RTC interpretation as UTC for hwclock/systemd tools.
    printf "0.0 0 0.0\n0\nUTC\n" > ${IMAGE_ROOTFS}${sysconfdir}/adjtime
    printf "UTC\n" > ${IMAGE_ROOTFS}${sysconfdir}/timezone

    # Force network time sync services to start disabled in the image.
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/sysinit.target.wants/systemd-timesyncd.service
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/dbus-org.freedesktop.timesync1.service
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/multi-user.target.wants/chronyd.service
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/multi-user.target.wants/ntpd.service
    rm -f ${IMAGE_ROOTFS}${sysconfdir}/systemd/system/multi-user.target.wants/busybox-ntpd.service
}
