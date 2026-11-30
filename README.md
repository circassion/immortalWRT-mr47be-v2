# MERCUSYS MR47BE V2 BE9300 Wi-Fi 7 Router — **ImmortalWrt**

**ImmortalWrt port for the Mercusys MR47BE V2 (Qualcomm IPQ5332 · Wi-Fi 7)**

The image published in the **Releases** section is verified on hardware:
WAN, LAN1-LAN3 and the Wi-Fi radios are up. Keep the UART/U-Boot recovery
procedure at hand before flashing.

This repository is the **ImmortalWrt continuation** of the earlier
[`circassion/openwrt-mr47be-v2`](https://github.com/circassion/openwrt-mr47be-v2)
project. Same device, same documentation and licensing structure, same recovery
and installation guides — but the base was moved from OpenWrt to **ImmortalWrt**
(`VIKINGYFY/immortalwrt`, branch `owrt`).

Everything under [`immortal/`](immortal/) is the **real, working source** of that
port: the kernel patches, the device tree, the target config, the image recipe
and the `base-files` scripts that are compiled into the firmware. It is *not* a
copy of the old project's `build/` folder.

---

## 📊 Current status

| ✔ | Component | Status |
|---|---|---|
| ✅ | WAN (DHCP + Internet) | 2.5G/1G working (QCA8084) |
| ✅ | LAN1 (Ethernet) | 2.5G/1G working (QCA8084) |
| ✅ | LAN2 / LAN3 (Ethernet) | 2.5G/1G working |
| ✅ | LuCI (Web UI) | working — `http://192.168.5.1` |
| ✅ | Wi-Fi 5/6 GHz (QCN6274) | QCN6274 Wi-Fi 7 firmware |
| ✅ | Wi-Fi 2.4 GHz (on-SoC, ath12k) | working |
| ✅ | PCIe | QCN6274 detected (`17cb:1109`) |
| ✅ | LEDs | power + per-port (reworked) |

---

## 🧱 What is in this repository

```
/                      documentation & licensing (same set as the old project)
├── LICENSE  LICENSES  LICENSING.md
├── README.md  TEKNIK_TR.md  hardware.md
├── KURULUM_TR.md  INSTALL_EN.md  INSTALL_RU.md
├── FLASH_RECOVERY_EN.md.md  FLASH_RECOVERY_RU.md.md
├── GECIS_KURTARMA_TR.md.md   (transition firmware)
└── immortal/               ← the actual port sources
    ├── build.sh            reproducible build
    ├── config.seed         the .config the image is built from
    ├── patches/
    │   ├── 0420-net-mr47be-qca8084-switch-mode-serdes-pcs.patch
    │   ├── 0430-crypto-lib-curve25519-user-selectable.patch
    │   ├── 0440-crypto-lib-chacha20poly1305-user-selectable.patch
    │   └── 0695-net-ethernet-qualcomm-ppe-resync-edma-rx-rings-after-uboot.patch
    ├── package/network/mr47be-die-switch/   QCA8084 switch-mode bring-up
    └── feeds/packages/net/mdio-tools/        mdio register access for QCA8084
    └── target/linux/qualcommbe/
        ├── config-6.18
        ├── dts/ipq5332-mr47be-v2.dts
        ├── image/ipq53xx.mk
        └── ipq53xx/base-files/…   (LED daemon, uci-defaults, hotplug)
```

See [`immortal/README.md`](immortal/README.md) for what each piece does and for
the build instructions.

---

## 🧠 Hardware (confirmed, evidence-based)

| Component | Detail | Evidence |
|---|---|---|
| **SoC** | Qualcomm **IPQ5332** (Miami, 4× A53) | Chip-top photo, JTAG mfg 0x70 |
| **5/6 GHz** | **QCN6274** over PCIe (`board-id 0x1015`) | Chip-top photo + boot log |
| **2.4 GHz** | on-SoC (`wifi0`, ath12k, `board-id 0x12`) | Vendor DTS / boot log |
| **Ethernet** | **QCA8386** switch + **QCA8084** 2.5G PHY | Boot log `QCA8084-switch` + GPL |
| **Flash** | Winbond W25N01GW 128 MiB SPI-NAND | Photo + boot log |
| **DRAM** | Samsung K4A8G165WC 1 GiB DDR4 | Photo + boot log |
| **UART** | 4-pin J1, 115200 8N1, `Secure Boot: Off` | Working capture |
| **Antennas** | 6× (2.4 GHz ×2, 5 GHz ×2, 6 GHz ×2) | Photos |

> The boot log prints `IPQ5332` as a **BSP compiler string**, not a hardware
> read. The DTS uses `qcom,ipq5332` compatible (same Miami family/package) and
> boots fine.

### Do not touch (GPIO)

| GPIO | Function |
|---|---|
| 8–13 | NAND — writing here crashes the system |
| 18 / 19 | UART |
| 25–28 | MDIO |
| 29, 35 | Button |
| 30, 39, 43, 45 | PHY reset lines |
| 16 | MDIO reset (used by the DTS) |
| 38, 44, 46–51 | PCIe / BT |

### 🔌 Physical port map

```
   [ BACK PANEL VIEW (Left to Right) ]
|  LAN 1  |  LAN 2  |  LAN 3  |   WAN   |
|  2.5G   |   2.5G  |   2.5G  |  2.5G   |
```

* **WAN** — must be connected to a 2.5G-capable upstream device.
* **LAN 1 / 2 / 3** — must be connected to 2.5G/1G clients.
* Aggregate switch↔CPU bandwidth is **5 Gbps** (QCA8386 has 2 HSGMII links),
  while every port negotiates 2.5G individually.

### 🌐 RAM boot / initial IP

The image is remapped to **192.168.5.1/24** so it does not collide with a
192.168.1.0/24 home network.

1. During boot, put the PC on the static address `192.168.5.2/24`.
2. After the router is fully configured, **remove that static address** and
   return the NIC to DHCP — otherwise the PC shows a false "no IP" symptom.

---

## 📥 Images

Images are published in the GitHub **Releases** of this repository.
Each release contains the full image set plus the stock-to-ImmortalWrt transition
image and the English release notes.

| File | Purpose |
|---|---|
| `*-initramfs-uImage.itb` | RAM boot / hardware testing (TFTP) |
| `*-squashfs-factory.bin` | Factory / UBI write |
| `*-squashfs-factory.ubi` | UBI image |
| `*-squashfs-sysupgrade.bin` | sysupgrade |
| `*-uImage.itb` | FIT kernel image |
| `*-manifest`, `sha256sums` | Package list + checksums |

*(file prefix: `immortalwrt-qualcommbe-ipq53xx-mercusys_mr47be-v2`)*

---

## 🚀 Quick start (UART → TFTP → RAM boot)

```
setenv serverip 192.168.5.10
setenv ipaddr 192.168.5.1
tftpboot 0x46000000 immortalwrt-qualcommbe-ipq53xx-mercusys_mr47be-v2-initramfs-uImage.itb
bootm 0x46000000
```

**UART:** GPIO18=TX, GPIO19=RX, GND @ 115200 8N1.
**Boot address:** `0x46000000` (`0x44000000` collides — do not use).
`Secure Boot: Off` → unsigned image accepted.

```
             V
o   o   o    o
Nc -Gnd -Rx -Tx
```

| AP pin | Signal | Connect to |
|---|---|---|
| 1 | NC | leave unconnected |
| 2 | GND | adapter GND |
| 3 | RX | adapter TX |
| 4 | TX | adapter RX |

3.3 V means TTL logic level, not a power connection. Power the AP through PoE
and connect only RX, TX and GND — never the adapter's VCC/3V3/5V lead.

---

## ⚠️ Flash / recovery warnings

- **Back up the ART partition** (Wi-Fi calibration + MAC) before touching
  anything. Do **not** erase/overwrite it.
- The vendor firmware uses an **RSA-signed, AES-CBC** cloud format → renamed
  or `_nosign_` files are **rejected** by the stock web recovery.
- A/B layout: `rootfs` (A) / `rootfs_1` (B).

See [FLASH_RECOVERY_EN.md.md](FLASH_RECOVERY_EN.md.md),
[FLASH_RECOVERY_RU.md.md](FLASH_RECOVERY_RU.md.md) and
[GECIS_KURTARMA_TR.md.md](GECIS_KURTARMA_TR.md.md) for the full recovery
procedures.

---

## 🔨 Build from source

```sh
git clone https://github.com/circassion/immortalWRT-mr47be-v2.git
cd immortalWRT-mr47be-v2
./immortal/build.sh
```

The script clones ImmortalWrt at the pinned commit, copies the MR47BE sources
from `immortal/` into the tree, applies `config.seed` and builds with
`nice -n 5 make -j$JOBS`. The tree keeps the upstream version scheme;
`VERSION_NUMBER` and `VERSION_CODE` may still be passed explicitly.

Vendor Wi-Fi firmware and the stock 1.1.11 transition payload are not
distributed here; see [`immortal/README.md`](immortal/README.md).

---

## 📄 License / Lisans

| İçerik | Lisans |
|---|---|
| Özgün betikler ve hedef dosyalar | **GPL-2.0-or-later** |
| Linux/ImmortalWrt yamaları | **GPL-2.0-only** |
| Device tree kaynakları (`*.dts`) | **GPL-2.0-or-later OR BSD-3-Clause** |
| Belgeler (`*.md`) | **CC BY-SA 4.0** |
| Qualcomm Wi-Fi firmware | **Repo'da yok** (proprietary; [LICENSING.md](LICENSING.md)) |
| ImmortalWrt / Linux / LuCI | Kendi lisansları (build sırasında indirilir, repo'da tutulmaz) |

Tam metinler: [LICENSES](LICENSES) · Bileşen eşlemesi: [LICENSING.md](LICENSING.md)

---

## 🙏 Credits

- [ImmortalWrt](https://immortalwrt.org) (`qualcommbe/ipq53xx` target)
- [OpenWrt](https://openwrt.org) — the base this port grew out of
- https://github.com/VIKINGYFY/OpenWRT-CI
- https://github.com/perceival/openwrt-flint3
- https://github.com/luckkyboy/SBE1V1K
- Mercusys MR47BE V2 GPL source
- D-Link M95A1 GPL source (IPQ5332 + QCA8386 + QCA8081 + QCN6274)
- Community IPQ53xx work (Perceival / GL.iNet)
- Hardware teardown & reverse-engineering analysis
- https://github.com/morluto/rea
- ACWIFI.NET — TP-LINK 7DR6560 teardown
  https://www.acwifi.net/26503.html

---

## ⚠️ Disclaimer

Experimental community port. Flashing custom firmware can permanently damage
the device. Always keep a backup of the original firmware, the NAND partitions
and especially the ART calibration data. **Use UART recovery whenever
possible.**

🤝 **Contributing** — please open an issue or a pull request for bug reports,
test results and contributions.
