# ZeroTier remote-access package

Enabled by `CONFIG_TARGET_PACKAGE_ZEROTIER=y`; depends on
`CONFIG_TARGET_PACKAGE_EC200A` for the 4G uplink.

Installed layout:

```text
/usr/sbin/zerotier-one
/usr/sbin/zerotier-cli
/usr/sbin/zerotier-idtool
/etc/zerotier/zerotier.conf          # default (NETWORK_ID empty)
/etc/zerotier/zerotier.conf.local    # project override (NETWORK_ID)
/etc/init.d/S99zerotier
/usr/share/zerotier/zt-setup.sh
/usr/share/zerotier/identity/        # optional preseed, 0600
```

Binaries are the verified aarch64 files from the 4G field package.
All three are identical copies (the upstream package ships the same
ELF under three names):

```text
SHA256 30f5e2abfb22804da9ba7252c4b55d5a40ce956f0d79c1fb676064f64e478c5d
```

The 4G data path is provided by `/usr/share/ec200a/4g-net.sh`; this
package does not keep a second copy.
