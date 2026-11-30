# ImmortalWrt port — MR47BE V2

This directory holds the **real sources** of the ImmortalWrt port for the
Mercusys MR47BE V2 (Qualcomm IPQ5332, Wi-Fi 7). It is the ImmortalWrt
replacement of the old project's `build/` folder: instead of shipping three
large monolithic patches, every device-specific change is kept as the file it
actually is inside the OpenWrt/ImmortalWrt tree.

## Contents

| Path | What it is |
|---|---|
| `build.sh` | Reproducible build: clone ImmortalWrt → copy the sources below → `make defconfig` → `make -j` |
| `config.seed` | The `.config` the image is built from (target + packages) |
| `patches/0420-net-mr47be-qca8084-switch-mode-serdes-pcs.patch` | QCA8084 switch mode, SerDes and PCS network stack for the IPQ5332 ↔ QCA8386/QCA8084 link |
| `patches/0430-crypto-lib-curve25519-user-selectable.patch` | Makes `CONFIG_CRYPTO_LIB_CURVE25519` user-selectable so it can be built as a module |
| `patches/0440-crypto-lib-chacha20poly1305-user-selectable.patch` | Same for `CONFIG_CRYPTO_LIB_CHACHA20POLY1305` (AmneziaWG dependency) |
| `patches/0695-net-ethernet-qualcomm-ppe-resync-edma-rx-rings-after-uboot.patch` | Re-syncs the EDMA Rx ring after the U-Boot handover, so the first packets after boot are not lost |
| `package/network/mr47be-die-switch/` | QCA8084 switch-mode bring-up: flips the PHY to switch mode and keeps the DSA path disabled |
| `feeds/packages/net/mdio-tools/` | `mdio` with the `qca` bus object, needed to read/write the QCA8084 registers |
| `target/linux/qualcommbe/config-6.18` | Kernel config for this target (includes the crypto symbols below) |
| `target/linux/qualcommbe/dts/ipq5332-mr47be-v2.dts` | Device tree: ports, LEDs, PHY nodes, MDIO, PCIe |
| `target/linux/qualcommbe/image/ipq53xx.mk` | Image recipe (firmware layout, `sysupgrade`, factory image) |
| `target/linux/qualcommbe/ipq53xx/base-files/…` | Files copied into the rootfs: LED daemon, uci-defaults, hotplug handlers, Wi-Fi defaults |

## Build

```sh
git clone https://github.com/circassion/immortalWRT-mr47be-v2.git
cd immortalWRT-mr47be-v2
./immortal/build.sh
```

Output lands in `immortalwrt-mr47be/bin/targets/qualcommbe/ipq53xx/`.

The base tree is ImmortalWrt branch `owrt`, commit
`3b220d26471ebcdf6083d0d2dcded7886ed8c36f` (kernel **6.18.60**).

The version label follows the upstream scheme; `VERSION_NUMBER` and
`VERSION_CODE` can still be passed to `build.sh` if a specific label is
needed.

## Verified behaviour

Measured on the device with this tree:

| Function | Result |
|---|---|
| WAN (DHCP client) | link up, packets received |
| LAN 1 / 2 / 3 | link up, packets received |
| QCA8084 register read (`mdio … qca 0xc90f030`) | `0x00000010` — switch mode active |
| LuCI | `http://192.168.5.1` |
| Wi-Fi 5 / 6 GHz (QCN6274) | up, 2401.9 Mbit/s measured on 6 GHz |

## Notes that are easy to get wrong

* **The Ethernet path needs two separate pieces.** The `0420` patch brings in
  the QCA8084 switch-mode/SerDes/PCS driver, and the `mr47be-die-switch`
  package flips the PHY into switch mode at boot. Without the second one the
  PHY stays in its default mode and no packet is ever received on the copper
  ports, even though the links negotiate.
* **`mdio` needs the `qca` bus object.** The stock `mdio-tools` cannot reach
  the QCA8084 registers (`mdio BUS qca` is missing), so the switch-mode
  register write silently fails. The `feeds/packages/net/mdio-tools` entry
  carries the patched `mdio-tools` release that provides it.
* **The DSA driver is not required.** The device runs with the DSA port set
  disabled on purpose; the `mr47be-die.dsa` marker file is not installed.
* **Kernel crypto symbols.** The amneziawg kernel module needs the exported
  symbol `curve25519`. In `lib/crypto/Kconfig` the `CRYPTO_LIB_CURVE25519`
  symbol has **no prompt of its own**, so a value written into the kernel
  `.config` is dropped by `syncconfig` and the module is never built.
  `0430-…user-selectable.patch` gives it a prompt, which is what makes
  `CONFIG_CRYPTO_LIB_CURVE25519=m` stick. `0440-…` does the same for
  `CONFIG_CRYPTO_LIB_CHACHA20POLY1305`.
* **Only tristates, no bools.** Writing `CONFIG_CRYPTO_LIB_CURVE25519_GENERIC=y`
  or `CONFIG_CRYPTO_LIB_POLY1305_ARCH=y` into `config-6.18` cascades into
  dropping the `CHACHA` / `CHACHA20POLY1305` / `CURVE25519` / `POLY1305`
  tristates. Only these two lines belong there:

  ```
  CONFIG_CRYPTO_CHACHA20POLY1305=y
  CONFIG_CRYPTO_LIB_CURVE25519=m
  ```

  `CRYPTO_LIB_CHACHA` and `CRYPTO_LIB_POLY1305` are pulled in by `select`.
* **The kernel config does not refresh itself.** After changing
  `config-6.18`, delete `build_dir/…/linux-6.18.60/.config` (and `.config.prev`)
  before `make target/linux/compile`, otherwise the old values are reused.
* **Patch order is numeric.** New kernel patches must be placed after the
  patches that modify the same files, otherwise `patch` reports
  `Hunk #N FAILED`.
* **Device tree file names lie.** `ipq5332-mercusys-mr47be-v2.dts` is a stale
  backup — the live device tree is `ipq5332-mr47be-v2.dts`.
* **Backup files must live outside the patch directories.** A `*.bak` file left
  inside `patches-6.18/` is applied as a patch during the build and fails the
  whole kernel build.
