# EC200A 4G userspace package

Enabled by `CONFIG_TARGET_PACKAGE_EC200A=y` (board defconfig).

Installed layout:

```text
/etc/ec200a/apn.conf                 # default config (APN empty)
/etc/ec200a/apn.conf.local           # project override (APN=ctnet)
/etc/init.d/S99ec200a                # boot: 4G link up
/usr/share/ec200a/4g-net.sh          # single 4G data-path implementation
/usr/share/ec200a/dial-ecm.sh        # wrapper -> 4g-net.sh
/usr/share/ec200a/dial-ppp.sh        # optional, needs pppd
/usr/share/ec200a/check-modem.sh     # field self-check
/usr/share/ec200a/modeswitch.sh      # zero-CD switch
/usr/share/ec200a/ppp/               # peers/chat templates
```

The rootfs is BusyBox-based; 4G uses the in-kernel option/cdc_ether
drivers and does not build any `.ko` in this package.

PPP is optional: the default rootfs has no `pppd`, and the peers/chat
files are written to `/tmp/ppp` because `/etc` is read-only.
