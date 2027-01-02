# Framework 13 Wi-Fi throughput regression

On 2027-01-02 I pinned the MediaTek MT7925 (RZ717) Wi-Fi firmware to build
`20260813113118` on this laptop. **Fedora updates will not replace the active
override.** Revisit it when Fedora ships a driver with block ACK offload support
or a firmware fix. Until then, the override also masks Wi-Fi security fixes.

## What failed

Framework Laptop 13 (AMD Ryzen AI 300), BIOS 04.02, Fedora 45, kernel
`7.3.11-300.fc45.x86_64`, driver `mt7925e`, Huawei OptiXstar HG8145B7N.
With firmware `20261126113102` from `mt7xxx-firmware-20261224-1.fc45`,
the TX rate repeatedly fell to 6 Mbps while RX stayed in the hundreds.
Uploads fell to 3–4 Mbps and gateway latency sometimes exceeded a second.
The failure reproduced on 5 GHz with Wi-Fi 6 and 7, WPA2 and WPA3, and
power saving on and off.

The [upstream patch series](https://lore-kernel.gnuweeb.org/all/20261228023923.88006-3-lucid_duck%40justthetip.ca/T/)
describes a likely cause. The firmware negotiates block ACK sessions itself.
Linux also tries to negotiate them, times out and retries. On receive, Linux
misses the session setup needed to reorder frames. We did not capture those
exchanges locally.

## What improved

After loading the August build, five 30 MB uploads on 5 GHz reached
219–309 Mbps. During the final 68-second test on a temporary 5 GHz profile,
the driver reported zero failed transmissions across 94,032 TX packets.
All 120 gateway pings returned within 21 ms. Download rates still varied,
and the original profile still roamed to 2.4 GHz. The initial slow uploads
used smaller transfers, so the numbers are not a controlled speed ratio.

## Where the pin lives

The [kernel firmware search order](https://docs.kernel.org/driver-api/firmware/fw_search_path.html)
prefers files in `/usr/lib/firmware/updates/mediatek/mt7925/` on this system.
Only these two uncompressed files were copied from Fedora's signed
`mt7xxx-firmware-20260916-1.fc45.noarch` RPM.

- `WIFI_MT7925_PATCH_MCU_1_1_hdr.bin`
- `WIFI_RAM_CODE_MT7925_1_1.bin`

Both copies matched the RPM byte for byte. The installed kernel boot images
contained neither the Wi-Fi driver nor its firmware. No initramfs rebuild
was needed. Bluetooth and DNF updates remain independent. This repository
documents the pin and does not install it.

## How to retest and remove it

1. After reboot, check the firmware version reported by ethtool for
   `wlp192s0`. The initial test loaded the August build before installing
   the persistent override.
2. With a fallback connection available, move only the two files above
   outside the firmware search path and reboot. Verify the running build
   changed. Keep the files until the comparison is complete.
3. Use the same 5 GHz radio and location for at least a minute. Repeat
   uploads, monitor TX rate and failures, and ping the gateway. A fast
   first transfer alone missed the regression.
4. If the failure returns, restore both files with root ownership and
   mode 0644, then reboot. Otherwise discard the saved copies.
