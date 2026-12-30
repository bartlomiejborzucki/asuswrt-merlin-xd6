##  ZenWiFi XD6 v1 (RT-AX82_XD6, hardware A1)  ##

Not for the XD6S or the XD6 V2.

  - NEW: Administration > XD6 Network: Tailscale, ad and tracker blocking in dnsmasq, DNS over HTTPS through dnscrypt-proxy, an IP blocklist on the WAN side, DHCP reservations as CSV, and firmware updates from this repository
  - NEW: Notifications when a device joins the tailnet or connects to the router over Tailscale
  - UPDATED: Base is 3004.388.13_2-gnuton1 plus Asuswrt-Merlin's 3004.388.13_4 branch, which is not released yet
  - NOTE: Every extra is off until you turn it on
  - NOTE: Tested on hardware: ad blocking, DNS over HTTPS, the IP blocklist, the update check and download, Tailscale login and access to the router and a NAS from a phone through the advertised LAN route
  - NOTE: Not tested on hardware yet: the Tailscale exit node, the Tailscale "connected" notification, loading reservations from CSV, flashing from the update button
  - NOTE: The image is 54 MB, 10 MB more than the previous release, because of Tailscale and dnscrypt-proxy
  - NOTE: The closed-source components still come from ASUS GPL 388_25573

The notes below are Asuswrt-Merlin's, for the 3004.388.13_4 branch this build includes.
