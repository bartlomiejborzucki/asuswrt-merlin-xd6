# Asuswrt-Merlin for ASUS ZenWiFi XD6

Unofficial [Asuswrt-Merlin](https://www.asuswrt-merlin.net/) builds for the **ASUS ZenWiFi XD6 v1**, based on [gnuton's 3004 tree](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng-3004.gnuton).

[![XD6 firmware](https://github.com/bartlomiejborzucki/asuswrt-merlin.ng-3004.gnuton/actions/workflows/xd6.yml/badge.svg?branch=master)](https://github.com/bartlomiejborzucki/asuswrt-merlin.ng-3004.gnuton/actions/workflows/xd6.yml)

**[Download from Releases](https://github.com/bartlomiejborzucki/asuswrt-merlin.ng-3004.gnuton/releases)**

## Is my router supported?

| Model | Supported |
|---|---|
| ZenWiFi XD6 v1 (hardware A1, `RT-AX82_XD6`) | Yes |
| ZenWiFi XD6S | No, different board |
| ZenWiFi XD6 V2 | No, different platform |
| Any other ASUS router | No, use [gnuton](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng-3004.gnuton) or [Asuswrt-Merlin](https://www.asuswrt-merlin.net/) |

The hardware version is on the label under the router. With SSH enabled, `nvram get productid` must print `RT-AX82_XD6`.

## Installation

1. Save your settings in **Administration > Restore/Save/Upload Setting**.
2. Download the [stock firmware](https://www.asus.com/networking-iot-servers/whole-home-mesh-systems/asus-zenwifi/asus-zenwifi-xd6/) as well, so you can go back.
3. Download the `.w` file and compare its checksum with `SHA256SUMS`.
4. Upload it in **Administration > Firmware Upgrade**, over a cable, and do not cut the power.
5. Coming from stock firmware, do a factory reset afterwards and set the router up again.

To return to stock, upload the ASUS firmware the same way.

In an AiMesh system only the main router needs this firmware. Nodes can stay on stock.

## What has been tested

On an XD6 A1 with a 3004.388.11 build, used as a main router:

- 2.4 and 5 GHz Wi-Fi, guest networks, WAN, LAN and DHCP
- Port forwarding, WireGuard server configuration, YazFi
- AiMesh with a second XD6 on stock firmware, over Ethernet backhaul

The XD6 has no USB port. Add-ons that need USB storage, such as Entware, Diversion and Skynet, will not work.

## Problems

Report them in [Issues](https://github.com/bartlomiejborzucki/asuswrt-merlin.ng-3004.gnuton/issues), with the firmware version and the system log. Remove passwords and public IP addresses from the log first.

Please do not report XD6 problems to gnuton or Asuswrt-Merlin. They do not support this model.

## Building

GitHub Actions builds every change on `master` with [`xd6.yml`](workflows/xd6.yml). In the toolchain container used there:

```sh
cd release/src-rt-5.02axhnd.675x
source /home/docker/envs/bcm-hnd.sh
make rt-ax82_xd6
```

The closed-source components come from ASUS GPL release 3.0.0.4.388.25573, the newest one available for the XD6. The models built by gnuton use 388.25817, so any fixes ASUS made only in the newer closed components are missing here. The settings change log is not available for the same reason.

## Credits and license

Built on the work of [RMerlin](https://github.com/RMerl/asuswrt-merlin.ng), [gnuton](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng-3004.gnuton) and their contributors, and on source code released by ASUS. XD6 support was prepared with help from Claude, an AI assistant.

See [License](../License) and [README.proprietary](../README.proprietary) for the terms. This project is not affiliated with or endorsed by ASUS, RMerlin or gnuton. There is no warranty: you flash at your own risk.
