# USB/IP on Raspberry Pi 4

Share USB devices connected to a Raspberry Pi 4 over the network, so a remote computer can use them as if they were plugged in locally.

## Motivation

The original use case: two Sinden Lightguns need to be connected to a PC that's physically far from them. Each gun exposes an isochronous USB camera plus a composite HID/serial device. Running two isochronous camera streams in parallel can be demanding for a USB controller and is not always reliably supported when the devices share the same USB path, hub, or USB/AV extender. 

Running a small Raspberry Pi 4 right next to the guns and exporting their USB devices over Ethernet via USB/IP turned out to be a much more reliable way.

## Why a Pi 4 specifically

Older/cheaper boards (Pi 1, Pi 3B+) route all their USB ports and their Ethernet through a single internal USB 2.0 link shared with the SoC — meaning two simultaneous high-bandwidth isochronous camera streams already compete for bandwidth internally, before the network is even involved. The Pi 4 is the first model with a genuinely separate USB controller and Gigabit Ethernet on independent buses.

If your use case is less demanding (a single low-bandwidth device, keyboards/storage/serial devices, no simultaneous isochronous video streams), a cheaper/smaller board is likely to be fine.

## What does it do?

`setup-usbip.sh` sets up the Pi so that USB sharing is fully automatic and needs no manual steps after a reboot:

- Installs **usbip** server
- **Kernel modules** (`usbip_core`, `usbip_host`) are loaded automatically at boot.
- A **systemd service** starts the `usbipd` daemon at boot and restarts it if it ever crashes.
- A **udev rule** watches for any USB device being connected (at boot or hot-plugged later) and automatically exports it — no need to identify specific devices or ports, anything plugged into the Pi gets shared.

## Server installation (Raspberry Pi)

1. Flash **Raspberry Pi OS Lite** to an SD card and boot the Pi.
2. Copy `setup-usbip.sh` (in this folder) to the Pi and run it:
   ```bash
   chmod +x setup-usbip.sh
   sudo ./setup-usbip.sh
   ```
3. (Recommended) Enable the overlay filesystem so the SD card can't get corrupted by a hard power cut:
   ```
   sudo raspi-config
   → 4 Performance Options → P2 Overlay FS → Enable (also protect the boot partition)
   → Reboot
   ```
4. (Recommended) Use an Ethernet connection if you intend to connect bandwidth-intensive devices, especially isochronous devices.

### Checking it works

```bash
usbip list -r localhost
```

This should list every USB device currently plugged into the Pi as exported and ready to be attached from a client.

## Client installation (Windows)

Download and install the USB/IP client from:

**https://github.com/vadimgrn/usbip-win2/releases**

## Usage

Open the USB/IP client app, point it at the Pi's IP address, and the devices exported by the Pi should show up in its device list. Attach the ones you need — they'll appear in Windows as if they were connected locally.
