<div align="center">

# 🔥 WildCustom `v3.3` `5.10.236` — Realme GT 2 Pro (ColorOS 17 Edition)

[![SukiSU-Nova](https://img.shields.io/badge/SukiSU__Nova-v3.0.0_(30007)-green)](https://github.com/SukiSU-Nova/SukiSU-Nova)
[![KPM](https://img.shields.io/badge/KPM-v0.14.0_(0xe00)-brightgreen)](https://github.com/SukiSU-Nova/SukiSU_KernelPatch_patch)
[![SUSFS](https://img.shields.io/badge/SUSFS-v2.4.0-orange?logo=gitlab)](https://gitlab.com/simonpunk/susfs4ksu)
[![NoMount](https://img.shields.io/badge/NoMount-v2.3.1_(Built--in)-teal)](https://github.com/maxsteeel/nomount)
[![BBRv3](https://img.shields.io/badge/TCP-BBRv3%20%2B%20FQ-blue)](https://github.com/google/bbr)
[![SSG](https://img.shields.io/badge/I%2FO-Samsung%20SSG-blueviolet)](#)
[![Device](https://img.shields.io/badge/Device-Realme%20GT%202%20Pro%20(ferrarri)-red)](#)

**Kernel:** `5.10.236-android12-WildCustom-v3.3-HZ250` · **Base:** QCOM `android12-5.10` common (SM8450 / waipio), HZ=250
**Maintainer:** [Dev_Eslam (`DevEslam1`)](https://github.com/DevEslam1)
**Release:** [`v5.10.236-WildCustom-v3.3-GT2Pro-COS17`](https://github.com/DevEslam1/OnePlus_KernelSU_SUSFS/releases/tag/v5.10.236-WildCustom-v3.3-GT2Pro-COS17)

</div>

---

## ⚠️ Disclaimer

Flashing a custom kernel carries an inherent risk. Please make sure to:
- 💾 Back up your data and `boot` partition before flashing
- 🧠 Verify your device (`RMX3301` / `RMX3300` / `RED8ACL1` / `ferrarri`) and kernel branch (`5.10`)

The maintainers and upstream developers are **not responsible** for bricked devices, damaged hardware, or data loss. **Proceed at your own risk!**

---

## ✨ What's New in `v3.3`

v3.3 is the consolidation of the BP1–BP10 backport program on top of WildCustom v3.2
(435 commits). The previous v3.3-LTS / v3.3B experiment line was removed; this is now
the single supported 5.10 line for GT2 Pro ColorOS 17. Inherited v3.x stack: SukiSU-Nova + KPM + SUSFS v2.4.0 + NoMount + Baseband Guard (`CONFIG_BBG=y`), `CONFIG_NTSYNC=y`, CLOSE_RANGE_CLOEXEC preservation, hidden ADB/JDWP sockets.

### 🛡️ Security backports from stable 5.10.237–5.10.276
Selective, KMI-verified backports of the security-relevant stable fixes (462-commit relevant
set, P0/P1 batches): binder UAFs, f2fs/ext4/erofs fixes, net/packet & netfilter races,
xfrm/cpufreq/cpuset fixes, CAN raw refcounts, USB gadget UAFs, Bluetooth locking/race fixes,
ALSA PCM drain UAF, audit/proc/fork locking fixes, perf UAF, posix-clock context series.

### 🌐 IPv6 multicast series
Complete upstream mcast rework (timer→delayed-work, RCU conversions, MLD workqueues,
`mc_lock` rework). Struct changes in `if_inet6.h` are hidden from genksyms via
`__GENKSYMS__` guards (KABI bypass) so vendor module CRCs stay identical to stock.

### ⚙️ Behavior changes vs v3.2
- **Vendor module debloat removed** — `CONFIG_DEBLOAT_VENDOR_MODULES=""`; all vendor_dlkm
  modules load at boot (no more `Failed to load module ... Operation not permitted` spam).
- **Balanced governor by default** — bootloader `cpufreq.default_governor=performance` is
  ignored in favor of the config default (**schedutil**); per-policy sysfs switching still works.
- **`oplus_locking_strategy` futex warning silenced** — the `android_vh_alter_futex_plist_add`
  call site is disabled (vendor handler read rq clocks without updating them).
- **KSM enabled** (`CONFIG_KSM=y`) — runtime opt-in: `echo 1 > /sys/kernel/mm/ksm/run`.
- **`CONFIG_MODULE_FORCE_LOAD=y`** added to `arch/arm64/configs/gki_defconfig` (post-v3.3 release commit) to tolerate minor vermagic/CRC drift on future rebuilds.
- **cpufreq `scaling_min_freq_limit`** clamped to `[cpuinfo.min_freq, cpuinfo.max_freq]`.
- **AVB `security_patch` bumped to 2026-12-01.**

### ✅ Verification
- Clean build, in-tree clang r416183c (ThinLTO), 0 errors.
- **KMI:** 14711 exported symbols, 377 vendor modules checked, **20062/20062 CRCs matched, 0 mismatches**.
- Boot image AVB 2.0 (`SHA256_RSA4096`) verified with `avbtool verify_image`.
- Device-tested lineage (BP3–BP8 booted/used on RMX3301; suspend + fingerprint verified).
  The v3.3 binary is BP10 code with only the version string changed — **test-boot with
  `fastboot boot` before permanent flash.**

---

## 📥 Downloads

| File | SHA-256 |
|---|---|
| `boot_wild_custom_v3.3_hz250.img` | `fbe0dff026c070ba087c4024f7032d7b648833ef6de667fd910afd5c54f25f98` |
| `AK3_GT2Pro_COS17_WildCustom_v3.3_HZ250_KPM.zip` | `2f816bdc7e5a3c870da11f3612df1c599d0054cf377a7aa62abfedcd9c7c53c2` |
| `Image_v3.3` | `a49aa0ddfa0be8850ee07ed7a8adf9107758a2a0d9adf9436e2bf31ec9df6beb` |

## 🔧 Install / Rollback

- **Test boot (recommended):** `fastboot boot boot_wild_custom_v3.3_hz250.img`
- **Permanent:** `fastboot flash boot boot_wild_custom_v3.3_hz250.img`
  or flash the AK3 zip from recovery.
- **Rollback:** reflash the previous boot image (`boot_wild_custom_v3.2bp8_hz250.img` or stock).

## 🛠️ Build

This tree is the QCOM `android12-5.10` common kernel (waipio) with
`LOCALVERSION=-android12-WildCustom-v3.3-HZ250` (HZ=250, ThinLTO).

```bash
make O=out ARCH=arm64 gki_defconfig
make O=out ARCH=arm64 -j$(nproc)
```

Notes:
- Use the in-tree clang r416183c toolchain (`prebuilts-master/clang/.../clang-r416183c`).
- A clean build is required for the embedded ikconfig/banner to match your `LOCALVERSION`.
- KPM patching: `kptools-linux -p -i Image -k kpimg -S "" -o Image_kpm` (expect `patched=true`, `version=0xe00`).
- Fast charging needs the original VOOC charger **and its original cable**; a generic cable caps negotiation at 5V/1.5A regardless of kernel.

## 📌 Known deferred items (documented, not regressions)
- `bt_accept_get` iterator series, `nf_conncount` rework, `vsock` locking contract,
  `netlink` BE types, `xhci` `run_graceperiod` (breaks premade module CRCs — reverted).
- P2 header batch (~50) intentionally selective: applied only where a series above needs it.

## 🙏 Credits
OnePlusOSS / QCOM Android common kernel, Linux stable, SukiSU-Nova, KernelPatch (KPM),
SUSFS (simonpunk), NoMount (maxsteeel), NoMount/BBRv3/SSG upstream contributors.
