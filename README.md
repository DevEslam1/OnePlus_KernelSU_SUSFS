<div align="center">

# 🔥 WildCustom `v3.1` `5.10.236` — Realme GT 2 Pro (ColorOS 17 Edition)

[![SukiSU-Nova](https://img.shields.io/badge/SukiSU__Nova-v3.0.0_(30007)-green)](https://github.com/SukiSU-Nova/SukiSU-Nova)
[![KPM](https://img.shields.io/badge/KPM-v0.14.0_(0xe00)-brightgreen)](https://github.com/SukiSU-Nova/SukiSU_KernelPatch_patch)
[![SUSFS](https://img.shields.io/badge/SUSFS-v2.4.0-orange?logo=gitlab)](https://gitlab.com/simonpunk/susfs4ksu)
[![NoMount](https://img.shields.io/badge/NoMount-v2.3.1_(Built--in)-teal)](https://github.com/maxsteeel/nomount)
[![BBRv3](https://img.shields.io/badge/TCP-BBRv3%20%2B%20FQ-blue)](https://github.com/google/bbr)
[![SSG](https://img.shields.io/badge/I%2FO-Samsung%20SSG-blueviolet)](#)
[![Device](https://img.shields.io/badge/Device-Realme%20GT%202%20Pro%20(ferrarri)-red)](#)

**Forked from [`WildKernels/OnePlus_KernelSU_SUSFS`](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS)**  
**Maintainer:** [Dev_Eslam (`DevEslam1`)](https://github.com/DevEslam1)

</div>

---

## ⚠️ Disclaimer

Flashing a custom kernel carries an inherent risk. Please make sure to:
- 💾 Back up your data and `boot` partition before flashing
- 🧠 Verify your device (`RMX3301` / `RMX3300` / `RED8ACL1` / `ferrarri`) and kernel branch (`5.10`)

The maintainers and upstream developers are **not responsible** for bricked devices, damaged hardware, or data loss. **Proceed at your own risk!**

---

## ✨ What's New in `v3` & `v3.1`

### 🆕 `v3.1` Highlights
- **Android 16 / ColorOS 17 `CLOSE_RANGE_CLOEXEC` Preserved (`gt2pro_cos17/patches/close_range_cloexec.patch`):** Backported `CLOSE_RANGE_CLOEXEC` (`(1U << 2)`) for Android 16 `bionic` `posix_spawn(..., POSIX_SPAWN_CLOEXEC_DEFAULT)` — fixes Wi-Fi Hotspot (`netd` → `dnsmasq`) and Android 16 child-FD spawning.
- **Hidden ADB & JDWP Sockets (`gt2pro_cos17/patches/hide_adb_jdwp_sockets_5.10.patch`):** Adapted cleanly for Linux `5.10.236` (`static int` filldir actors + `SUSFS_FILLDIR_SKIP = 0`) and SUSFS `v2.4.0` (`fs/readdir.c`, `fs/susfs.c`, `net/unix/af_unix.c`). Hides `/dev/socket/adbd` and abstract `@jdwp-control` (including `/proc/net/unix`) from untrusted app UIDs (`>= 10000`) while keeping UID `0` / `2000` (`adb`) functional.
- **Silenced Sucompat `dmesg` Leak:** Guarded `susfs: mark no sucompat checks` in `SukiSU-Nova/kernel/feature/sucompat.c` with `#ifdef CONFIG_KSU_SUSFS_ENABLE_LOG` so zero `susfs` messages leak into `dmesg`.
- **Skipped Unsafe `optimise_memcmp.patch`:** Deliberately excluded because its `L(loop64)` path touches ARM64 NEON registers (`q0`–`q5`) inside kernel `memcmp()` without `kernel_neon_begin()`/`kernel_neon_end()`.

### 🔥 `v3` Architecture Upgrades (Clean Rebase from `8f29664f1`)
- **Clean OnePlusOSS `8f29664f1` Rebase:** Built cleanly from upstream `OnePlusOSS/android_kernel_common_oneplus_sm8450` (`5.10.236`, Clang `12.0.6` `r416183c`, ThinLTO + `CFI_CLANG` + `SHADOW_CALL_STACK`).
- **SukiSU-Nova `v3.0.0` (`builtin`, `KSU_VERSION=30007`) + Real KPM (`0.14.0` / `0xe00`):** Replaced KernelSU-Next with **SukiSU-Nova** (`CONFIG_KSU=y`, `CONFIG_KSU_FEATURE_ADBROOT=y`, `CONFIG_KPM=y`) and patched uncompressed `Image` directly via `kptools-linux -p -k kpimg` (`0.14.0`, EL1h kernel-only `sukisu_kpm_bridge`; avoiding truncated `kpimg` inside `patch_linux` v0.14.0).
- **NoMount Built-in (`CONFIG_NOMOUNT=y`):** Integrated `maxsteeel/nomount` directly into `fs/nomount/` (`23 (786)`) for **100% mountless in-RAM VFS path redirection** (zero `/proc/mounts` or `mountinfo` traces, full ColorOS `/my_product`, `/my_region`, `/odm`, `/vendor`, `/system_ext` support, per-UID exclusion & `block_isolated`).
- **Clean Ramdisk Auto-Sanitization (`anykernel.sh`):** Automatically restores stock `init.real` → `init` (`0750`) and removes leftover `kernelsu.ko` in port ramdisks during AnyKernel3 flashing.
- **Zero-Warning, 100% KMI-Verified:** **20,062 / 20,062** `vmlinux.symvers` CRCs matched across all **377** ColorOS 17 `vendor_dlkm.img` `.ko` modules (**0** mismatches) for both Standard and Battery Saver editions.

---

## ✨ Full Feature Set (ColorOS 17 / GT 2 Pro Tuned)

- **Kernel Base:** `OnePlusOSS/android_kernel_common_oneplus_sm8450` (`oneplus/sm8450_b_16.0_oneplus_10_pro`, Linux `5.10.236`, ThinLTO Clang 12.0.6 `r416183c`)
- **Root, KPM & Stealth:**
  - **SukiSU-Nova `v3.0.0`** (`builtin`, `KSU_VERSION=30007`, `CONFIG_KPM=y`, `# CONFIG_KSU_DEBUG is not set`, `CONFIG_KSU_FEATURE_ADBROOT=y`) + **KernelPatch `0.14.0` (`kpimg` `0xe00`)**
  - **SUSFS `v2.4.0`** with `# CONFIG_KSU_SUSFS_ENABLE_LOG is not set`, `sus_path_uid_filter`, `PRIORITY_UID_FILTER`, `hide_adb_jdwp_sockets_5.10.patch`, and silenced sucompat `dmesg` logs
  - **NoMount (`CONFIG_NOMOUNT=y`)** in-RAM VFS redirection (no LKM needed)
  - **Baseband-guard (`BBG`)** in `CONFIG_LSM` (`SELinux Enforcing` preserved, nonexistent `landlock` removed for 5.10)
- **Performance, Battery & Networking:**
  - **BBRv3 + FQ (`fq`)** compiled and enabled as **boot-time defaults** (`CONFIG_DEFAULT_TCP_CONG="bbr3"`, `CONFIG_DEFAULT_NET_SCH="fq"`), plus **CAKE / PIE / FQ_PIE**
  - **Samsung SSG Multi-Queue I/O Scheduler (`ssg`)** + cgroup support backported from `SM-S908B` (`gt2pro_cos17/patches/ssg.patch`)
  - **`CONFIG_HZ_100=y`** + **`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`** + **`CONFIG_PCIEASPM_DEFAULT=y`** (Standard `v3.1`)
  - **Crash-Safe ext4 Commit Age:** Stock `JBD2_DEFAULT_MAX_COMMIT_AGE=5` seconds
  - **Android 16 `CLOSE_RANGE_CLOEXEC` Backport:** Fixes ColorOS 17 Wi-Fi Hotspot (`netd` → `dnsmasq`)
  - **21 Safe Optimization Patches** + Clean Wakelocks (500 ms global timeout patch excluded)
  - **ColorOS 17-Safe Vendor Module Debloat (`29` modules):** Blocks conflicting LKM `kernelsu`, `oplus_network*_tuning`, `oplus_security_guard*`, and QCOM CoreSight/STM debug overhead while keeping `oplus_vip_task`, `oplus_data_module`, `oplus_network_linkpower_module`, `oplus_score`, and `oplus_qr_scan`
- **Additional Features:** `NTSync`, `Droidspaces` namespaces (`USER_NS`, `PID_NS`, `SYSVIPC`, `POSIX_MQUEUE`, `MACVLAN`), `TMPFS_XATTR` / `POSIX_ACL`, `IP6_NF_NAT` / `MASQUERADE`, `TTL`/`HL` target, `IP_SET`, `gki_ptrace`, `module_overlay`, and Unicode bypass fix
- **Safe AnyKernel3 Guard:** `gt2pro_cos17/anykernel/anykernel.sh` enforces GT 2 Pro device check (`RED8ACL1`, `RMX3301`, `RMX3300`, `ferrarri`, `ferrari`), `5.10` boot-slot check, and ramdisk `init.real` / `kernelsu.ko` cleanup

---

## 🔋 Battery Saver Edition (`WildCustom-v3.1-Battery`)

Built from the exact same `WildCustom-v3.1` source with **8 KMI-safe, background-app-safe** sleep & idle power optimizations (`20,062 / 20,062` KMI CRCs matched, background apps/services/alarms/active wakelocks untouched):

| Setting | Standard `v3.1` | Battery Saver `v3.1` | Impact |
|---|---|---|---|
| `CONFIG_KFENCE_SAMPLE_INTERVAL` | `500` | `0` | Disables 500 ms periodic KFENCE timer/workqueue while keeping KMI symbol |
| `CONFIG_SUSPEND_SKIP_SYNC` | `n` | `y` | Skips redundant full-FS `ksys_sync()` on every wake/re-suspend cycle (`/sys/power/sync_on_suspend`; normal `fsync()` intact) |
| `CONFIG_DEFAULT_HUNG_TASK_TIMEOUT` | `120` | `0` | Parks `khungtaskd` instead of waking every 120s to scan tasks (keeps KMI symbol) |
| `CONFIG_WQ_WATCHDOG` | `y` | `n` | Removes periodic 30s `wq_watchdog_timer` wakeups across workqueue pools |
| `CONFIG_PM_WAKELOCKS_GC` | `n` | `y` | Garbage-collects stale inactive userspace wakelocks (>300s idle) without touching active background app wakelocks |
| `CONFIG_PCIEASPM_*` | `DEFAULT` (`y`) | `POWERSAVE` (`y`) | Enables PCIe ASPM L0s/L1 link power saving (e.g., QCA6490 Wi-Fi) |
| `CONFIG_CPU_IDLE_GOV_*` | `MENU` + `TEO` | `TEO` only | Uses ARM64 Timer-Events-Oriented (`teo`) as sole built-in cpuidle fallback alongside `qcom_lpm.ko` |
| `CONFIG_CONSOLE_LOGLEVEL_DEFAULT` | `7` | `4` | Filters verbose console printk chatter down to `WARN`/`ERR` (`4`) |

---

## 📦 Downloads & Checksums

Download flashable builds from **[GitHub Releases](https://github.com/DevEslam1/OnePlus_KernelSU_SUSFS/releases)**:

| Edition | File | Size | SHA-256 |
| --- | --- | --- | --- |
| **Standard `v3.1`** | `AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_SukiSU_KPM_SuSFS_NoMount.zip` | `19.84 MiB` (`20,806,144` bytes) | `0c8834566894ad141e5480e31597388831203deae43f25c5ed09059d8fe85a10` |
| **Battery Saver `v3.1`** | `AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_Battery_SukiSU_KPM_SuSFS_NoMount.zip` | `19.84 MiB` (`20,806,949` bytes) | `94817bd5114cf02a115f853027db9568bde2fdbe2d51873324ebe5f01da864f8` |

---

## 📋 Installation Instructions (AnyKernel3 + Companion Stack)

1. Boot into OrangeFox / TWRP (or use KernelFlasher).
2. Flash either:
   - `AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_SukiSU_KPM_SuSFS_NoMount.zip` (**Standard `v3.1`**)
   - `AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_Battery_SukiSU_KPM_SuSFS_NoMount.zip` (**Battery Saver `v3.1`**)
3. Reboot system and install **SukiSU-Nova `v3.0.0`** manager APK.
4. For mountless modules & full hiding:
   - Flash **[NoMount (`v2.3.1+`)](https://github.com/maxsteeel/nomount/releases)** as your **Metamodule** (uses built-in `CONFIG_NOMOUNT=y` directly with zero LKM), exclude banking/integrity apps in NoMount WebUI, and enable `block_isolated`.
   - Flash **SUSFS `v2.4.0`** module (`ksu_module_susfs`) for runtime rules (`sus_path_uid_filter`, `priority_uid_filter`, `avc_log_spoofing`).
   - Pair with **TrickyStore** + **PlayIntegrityFix** for `DEVICE`/`STRONG` integrity on an unlocked bootloader.

---

## 🛠️ Build Scripts & Configuration

All GT 2 Pro ColorOS 17 build scripts, patches, and verified configs are included under [`gt2pro_cos17/`](gt2pro_cos17/):
- [`gt2pro_cos17/apply_patches.sh`](gt2pro_cos17/apply_patches.sh) — wires SukiSU-Nova (`builtin` + KPM), SUSFS `v2.4.0`, NoMount, Baseband-guard, BBRv3, `CLOSE_RANGE_CLOEXEC`, `hide_adb_jdwp_sockets_5.10`, NTSync, Droidspaces, 21 optimization patches, and Samsung SSG
- [`gt2pro_cos17/build_kernel.sh`](gt2pro_cos17/build_kernel.sh) — builds Standard `WildCustom-v3.1` `Image` with Clang 12.0.6 + ThinLTO
- [`gt2pro_cos17/build_kernel_battery.sh`](gt2pro_cos17/build_kernel_battery.sh) — builds `WildCustom-v3.1-Battery` `Image` with Clang 12.0.6 + ThinLTO
- [`gt2pro_cos17/configs/wild_custom.config`](gt2pro_cos17/configs/wild_custom.config) — exact verified Standard `v3.1` `.config`
- [`gt2pro_cos17/configs/wild_custom_battery.config`](gt2pro_cos17/configs/wild_custom_battery.config) — exact verified Battery Saver `v3.1` `.config`
- [`gt2pro_cos17/BUILD_REPORT_V3.1.md`](gt2pro_cos17/BUILD_REPORT_V3.1.md) — full `v3.1` verification report (`KMI`, `KPM`, `AVB`, `SHA-256`)

---

## 🌟 Credits & Special Thanks

Full credit to the original WildKernels team and every upstream developer whose work powers this kernel:

| Project / Contribution | Developer | Link |
|---|---|---|
| **WildKernels / OnePlus_KernelSU_SUSFS** | WildKernels / fatalcoder524 (TheWildJames) | [WildKernels/OnePlus_KernelSU_SUSFS](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS) |
| **Kernel Patches** | WildKernels | [WildKernels/kernel_patches](https://github.com/WildKernels/kernel_patches) |
| **OnePlusOSS SM8450 Kernel** | OnePlusOSS | [OnePlusOSS/android_kernel_common_oneplus_sm8450](https://github.com/OnePlusOSS/android_kernel_common_oneplus_sm8450) |
| **SukiSU-Nova & KernelPatch Patch** | SukiSU-Nova / bmax121 | [SukiSU-Nova/SukiSU-Nova](https://github.com/SukiSU-Nova/SukiSU-Nova) |
| **NoMount (Mountless VFS)** | maxsteeel | [maxsteeel/nomount](https://github.com/maxsteeel/nomount) |
| **KernelSU** | tiann | [tiann/KernelSU](https://github.com/tiann/KernelSU) |
| **KernelSU-Next** | rifsxd | [KernelSU-Next/KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) |
| **SUSFS** | simonpunk | [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) |
| **SUSFS Module** | sidex15 | [sidex15](https://github.com/sidex15) |
| **Baseband Guard** | vc-teahouse | [vc-teahouse/Baseband-guard](https://github.com/vc-teahouse/Baseband-guard) |
| **Droidspaces** | ravindu644 | [ravindu644/Droidspaces-OSS](https://github.com/ravindu644/Droidspaces-OSS) |
| **Samsung SSG I/O Scheduler** | Samsung (`SM-S908B`) | Backported from `SM-S908B_12_Opensource` |
| **AnyKernel3** | osm0sis / WildKernels | [WildKernels/AnyKernel3](https://github.com/WildKernels/AnyKernel3) |
| **GT 2 Pro ColorOS 17 Port & Tuning** | Dev_Eslam (`DevEslam1`) | [DevEslam1](https://github.com/DevEslam1) |

---

## 💝 Donate

- **Fork Maintainer (Dev_Eslam):** [paypal.me/smsmlord33](https://paypal.me/smsmlord33)
- **Upstream WildKernels (fatalcoder524):** [paypal.me/fatalcoder524](https://paypal.me/fatalcoder524)
