# Asuswrt-Merlin for ASUS ZenWiFi XD6

Unofficial [Asuswrt-Merlin](https://www.asuswrt-merlin.net/) builds for the **ASUS ZenWiFi XD6 v1**, based on [gnuton's 3004 tree](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng-3004.gnuton).

[![XD6 firmware](https://github.com/bartlomiejborzucki/asuswrt-merlin-xd6/actions/workflows/xd6.yml/badge.svg?branch=master)](https://github.com/bartlomiejborzucki/asuswrt-merlin-xd6/actions/workflows/xd6.yml)

**[Download from Releases](https://github.com/bartlomiejborzucki/asuswrt-merlin-xd6/releases)**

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

On an XD6 A1 used as a main router, upgraded in place from 3004.388.11 to 3004.388.13_2 and then to a build of the current `master`:

- 2.4 and 5 GHz Wi-Fi, guest networks, WAN, LAN and DHCP
- Port forwarding, WireGuard server configuration
- AiMesh with a second XD6 on stock firmware, over Ethernet backhaul
- From the extras: the Tweaks switches, `tcpdump`, loading the CIFS and NFS modules
- From XD6 Network: ad blocking and DNS over HTTPS turned on and off, recovery after the DoH proxy was killed, the update check, and the download and checksum of a release image
- Tailscale: login from the page, a direct connection to a phone on mobile data, and the router's web interface and a NAS on the LAN opened from that phone through the advertised route
- IP blocklist: 4612 networks loaded, packets from them dropped on the WAN port, private addresses left alone

The notification scripts were run on the router against a local webhook listener before they were built into the image.

Not tested on hardware yet:

- The Tailscale exit node, and the notification for a device connecting over Tailscale
- Loading DHCP reservations from CSV, and flashing from the update button
- Telegram and ntfy delivery, backup to a real NAS share, SNMP polling, and the mDNS reflector between two subnets

The XD6 has no USB port. Add-ons that need USB storage, such as Entware, Diversion and Skynet, will not work.

## Extras in this build

Things other Merlin routers get from Entware are built into the image here. All of them are off until you turn them on.

**Administration > XD6 Extras**

- **Notifications** through Telegram, [ntfy](https://ntfy.sh/) or a JSON webhook (for example a Home Assistant webhook trigger). Events: router started, new device on the network, internet outage, firmware update available, high CPU temperature, WireGuard client connected, Tailscale device added to the tailnet or connected to the router. Messages that cannot be sent are queued and delivered when the internet is back.
- **Scheduled backup** of the settings file and `/jffs` to `smb://`, `nfs://`, `ftp(s)://` or `http(s)://` (WebDAV). The archive can be encrypted with a password. It contains Wi-Fi and VPN keys, so keep the target private.

**Administration > XD6 Network**

This page is not in release 3004.388.13_2-gnuton0_xd6. It is in the [3004.388.13_3-beta1_xd6](https://github.com/bartlomiejborzucki/asuswrt-merlin-xd6/releases/tag/3004.388.13_3-beta1_xd6) pre-release, which the router's update check does not offer: download and upload it by hand.

- **Tailscale**: reach the LAN from anywhere without opening a port. The router can offer its LAN to the tailnet as a subnet router and act as an exit node. Log in with the link the page shows, or with an auth key. The `tailscale` command works over SSH as usual.
- **Ad and tracker blocking** in dnsmasq, with the [HaGeZi](https://github.com/hagezi/dns-blocklists) lists or a list of your own. Blocked names get no answer. It works for devices that use the router as their DNS server.
- **DNS over HTTPS** for the router's resolver, through dnscrypt-proxy, with Cloudflare, Quad9, Google, AdGuard, Mullvad or your own `sdns://` stamp. If the proxy stops answering, the router goes back to the provider's DNS servers until it recovers.
- **IP blocklist**: IPv4 traffic from and to addresses on the [FireHOL](https://iplists.firehol.org/) lists is dropped on the WAN side.
- **DHCP reservations** can be saved as CSV and loaded back.
- **Firmware update**: checks this repository's releases, verifies the image against the published SHA256 sum and flashes it.

The lists are refreshed every night. They and the Tailscale login are kept in `/jffs/xd6`.

**Administration > Tweaks**

- **mDNS reflector**: repeats Bonjour/mDNS between the LAN and guest networks, so phones still find Chromecast, AirPlay and IoT devices kept on a separate subnet. A custom guest bridge also has to let UDP 5353 reach the router.
- **Disable ASUS cloud link (awsiot)** and **Disable ASUS device discovery (infosvr)**. The cloud link is used by the ASUS Router app and Alexa. Device discovery is used by the ASUS Windows utilities.

**Command line**

- `tcpdump` is included.
- The CIFS (SMB) and NFS client modules are included. Load one with `modprobe cifs` or `modprobe nfsv3` before `mount`.
- `xd6-temp cpu|wl0|wl1` prints a temperature in °C. With SNMP enabled, the same values are at `NET-SNMP-EXTEND-MIB::nsExtendOutput1Line`:

| Sensor | OID |
|---|---|
| CPU | `.1.3.6.1.4.1.8072.1.3.2.3.1.1.8.99.112.117.45.116.101.109.112` |
| 2.4 GHz radio | `.1.3.6.1.4.1.8072.1.3.2.3.1.1.8.119.108.48.45.116.101.109.112` |
| 5 GHz radio | `.1.3.6.1.4.1.8072.1.3.2.3.1.1.8.119.108.49.45.116.101.109.112` |

## Problems

Report them in [Issues](https://github.com/bartlomiejborzucki/asuswrt-merlin-xd6/issues), with the firmware version and the system log. Remove passwords and public IP addresses from the log first.

Please do not report XD6 problems to gnuton or Asuswrt-Merlin. They do not support this model.

## Building

GitHub Actions builds every change on `master` with [`xd6.yml`](workflows/xd6.yml). In the toolchain container used there:

```sh
cd release/src-rt-5.02axhnd.675x
source /home/docker/envs/bcm-hnd.sh
make rt-ax82_xd6
```

The build downloads the Go toolchain and the Tailscale and dnscrypt-proxy sources, pinned by SHA256 in [`xd6-go/Makefile`](../release/src/router/xd6-go/Makefile), so it needs internet access.

`master` follows gnuton's 3004 releases. It also carries Asuswrt-Merlin's `3004.388.13_4` branch, which is not released yet: the kernel fix for CVE-2026-157642, Dropbear 2026.95, and fixes in httpd. Builds from it are numbered 388.13_3 until that release is out.

A [scheduled workflow](workflows/xd6-upstream-watch.yml) opens an issue here when Asuswrt-Merlin or gnuton publish a new 3004 release.

The closed-source components come from ASUS GPL release 3.0.0.4.388.25573, the newest one available for the XD6. The models built by gnuton use 388.25817, so any fixes ASUS made only in the newer closed components are missing here. The settings change log is not available for the same reason.

## Credits and license

Built on the work of [RMerlin](https://github.com/RMerl/asuswrt-merlin.ng), [gnuton](https://github.com/Asuswrt-Merlin/asuswrt-merlin.ng-3004.gnuton) and their contributors, and on source code released by ASUS. XD6 support was prepared with help from Claude, an AI assistant.

See [License](../License) and [README.proprietary](../README.proprietary) for the terms. This project is not affiliated with or endorsed by ASUS, RMerlin or gnuton. There is no warranty: you flash at your own risk.
