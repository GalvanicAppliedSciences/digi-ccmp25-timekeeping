FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append:ccmp25 = " \
    file://0001-arm64-dts-digi-ccmp25-dvk-make-rv3028-rtc0.patch \
"
