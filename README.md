<div align="center">

# 🔥 WildCustom `v2` `5.10.236` — Realme GT 2 Pro (ColorOS 17 Edition)

[![KernelSU-Next](https://img.shields.io/badge/KernelSU_Next-v3.4.2-green)](https://github.com/KernelSU-Next/KernelSU-Next)
[![SUSFS](https://img.shields.io/badge/SUSFS-v2.4.0-orange?logo=gitlab)](https://gitlab.com/simonpunk/susfs4ksu)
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

## ✨ Features (ColorOS 17 / GT 2 Pro Tuned)

- **Kernel Base:** `OnePlusOSS/android_kernel_common_oneplus_sm8450` (`oneplus/sm8450_b_16.0_oneplus_10_pro`, Linux `5.10.236`, ThinLTO Clang 12.0.6 `r416183c`)
- **100% KMI Verified:** **20,062 / 20,062** `vmlinux.symvers` CRCs matched across all **377** `vendor_dlkm.img` `.ko` modules
- **Root & Hiding:**
  - **KernelSU-Next `v3.4.2`** (`KSU_VERSION=33355`, `CONFIG_KSU_KPROBES_HOOK=n`)
  - **SUSFS `v2.4.0`** with `# CONFIG_KSU_SUSFS_ENABLE_LOG is not set` (zero dmesg ringbuffer spam; includes `#else` no-op fix for `SUSFS_LOGI_RL` / `SUSFS_LOGE_RL`, cleaned to valid SUSFS v2.4.0 Kconfig options only)
  - **Baseband-guard (`BBG`)** in `CONFIG_LSM` (removed nonexistent `landlock` entry for Linux 5.10)
- **Performance, Battery & Networking:**
  - **BBRv3 + FQ (`fq`)** compiled and enabled as **boot-time defaults** (`CONFIG_DEFAULT_TCP_CONG="bbr3"`, `CONFIG_DEFAULT_NET_SCH="fq"`), plus **CAKE / PIE / FQ_PIE**
  - **Samsung SSG Multi-Queue I/O Scheduler (`ssg`)** + cgroup support backported from `SM-S908B` (`gt2pro_cos17/patches/ssg.patch`)
  - **`CONFIG_HZ_100=y`** + **`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`** + **`CONFIG_PCIEASPM_DEFAULT=y`** (Standard v2) for idle battery efficiency without wake-latency or signal penalties
  - **Crash-Safe ext4 Commit Age (`v2`):** Restored `JBD2_DEFAULT_MAX_COMMIT_AGE` to `5` seconds
  - **Android 16 / ColorOS 17 `CLOSE_RANGE_CLOEXEC` Backport:** Backported `CLOSE_RANGE_CLOEXEC` (`gt2pro_cos17/patches/close_range_cloexec.patch`) for Android 16 `bionic` `posix_spawn(..., POSIX_SPAWN_CLOEXEC_DEFAULT)` — fixes Wi-Fi Hotspot (`netd` → `dnsmasq`) and every Android 16 service spawning with `CLOEXEC_DEFAULT`
  - **Clean Wakelocks:** Removed the global 500 ms `/sys/power/wake_lock` timeout patch so genuine audio/download/sync wakelocks stay intact
  - **ColorOS 17-Safe Vendor Module Debloat (`29` modules):** Blocks conflicting LKM `kernelsu`, `oplus_network*_tuning`, `oplus_security_guard*`, and QCOM CoreSight/STM debug overhead while keeping `oplus_vip_task`, `oplus_data_module`, `oplus_network_linkpower_module`, `oplus_score`, and `oplus_qr_scan`
- **Additional Features:** `NTSync`, `Droidspaces` namespaces (`USER_NS`, `PID_NS`, `SYSVIPC`, `POSIX_MQUEUE`, `MACVLAN`), `TMPFS_XATTR` / `POSIX_ACL`, `IP6_NF_NAT` / `MASQUERADE` (visible in `/proc/config.gz`), `TTL`/`HL` target, `IP_SET`, and Unicode bypass fix
- **Safe AnyKernel3 Guard:** `gt2pro_cos17/anykernel/anykernel.sh` enforces GT 2 Pro device check (`RED8ACL1`, `RMX3301`, `RMX3300`, `ferrarri`, `ferrari`) and `5.10` boot-slot check

---

## 🔋 Battery Saver Edition (`WildCustom-v2-Battery`)

Built from the exact same `WildCustom-v2` source with **8 KMI-safe, background-app-safe** sleep & idle power optimizations (`20,062 / 20,062` KMI CRCs matched, background apps/services/alarms/active wakelocks untouched):

- `CONFIG_KFENCE_SAMPLE_INTERVAL=0`: keeps `CONFIG_KFENCE=y` for KMI while disabling the 500 ms periodic timer & guard-page workqueue
- `CONFIG_SUSPEND_SKIP_SYNC=y`: skips redundant full-FS `ksys_sync()` flushes on every locked wake/re-suspend cycle (`/sys/power/sync_on_suspend`; normal `fsync()` stays intact)
- `CONFIG_DEFAULT_HUNG_TASK_TIMEOUT=0`: keeps `CONFIG_DETECT_HUNG_TASK=y` for KMI while parking `khungtaskd` instead of scanning all tasks every 120s
- `# CONFIG_WQ_WATCHDOG is not set`: removes periodic 30s `wq_watchdog_timer` wakeups across workqueue pools
- `CONFIG_PM_WAKELOCKS_GC=y`: garbage-collects stale inactive userspace wakelocks (>300s idle) without affecting active background app wakelocks
- `CONFIG_PCIEASPM_POWERSAVE=y`: enables PCIe ASPM `POLICY_POWERSAVE` (L0s/L1 link power saving for PCIe peripherals like QCA6490 Wi-Fi)
- `CONFIG_CPU_IDLE_GOV_TEO=y` (`# CONFIG_CPU_IDLE_GOV_MENU is not set`): uses ARM64 Timer-Events-Oriented (`teo`) as sole built-in cpuidle fallback alongside `qcom_lpm.ko`
- `CONFIG_CONSOLE_LOGLEVEL_DEFAULT=4`: lowers default console printk chatter from level `7` to `WARN`/`ERR` (`4`)

---

## 📦 Downloads & Checksums

Download flashable builds from **[GitHub Releases](https://github.com/DevEslam1/OnePlus_KernelSU_SUSFS/releases)**:

| Edition | File | Size | SHA-256 |
| --- | --- | --- | --- |
| **Standard v2** | `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_KSUN_SuSFS.zip` | `19.72 MiB` (`20,682,339` bytes) | `4792901135d496762f93ee8093764e42f23ff70f37b5c9aef201aebb2624323f` |
| **Standard v2** | `boot_wild_custom_v2.img.zip` *(extracts 192 MiB AVB-verified `boot_wild_custom_v2.img`)* | `17.94 MiB` (`18,807,816` bytes) | `064d79f9e54673e8a6e3762ba462cc8a8f29ba04fa3e78b1277e650c1317faa5` |
| **Battery Saver v2** | `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_Battery_KSUN_SuSFS.zip` | `19.72 MiB` (`20,677,773` bytes) | `9f232da4e24e1170157044d24ed0187a5e7d3e0ac088fa0ac7c010b0daebee58` |
| **Battery Saver v2** | `boot_wild_custom_v2_battery.img.zip` *(extracts 192 MiB AVB-verified `boot_wild_custom_v2_battery.img`)* | `17.94 MiB` (`18,806,915` bytes) | `21f1f10c1147987d2474af8fe54c56e00e11a7e5fcbf635758f62b20b8068505` |

> Extracted 192 MiB (`201,326,592` bytes) AVB-verified `boot.img` SHA-256 checksums:
> - `boot_wild_custom_v2.img`: `5105ad0008fb51870238c7602e828d8655a00e91259ef87fbde28f78dcd48a02`
> - `boot_wild_custom_v2_battery.img`: `3bfdf3077ba897437108fcca116edd243f0885741f45b8fc151b81ea98d7acf3`

---

## 📋 Installation Instructions

### Option A: AnyKernel3 (OrangeFox / TWRP / KernelFlasher)
1. Boot into OrangeFox / TWRP (or use KernelFlasher).
2. Flash either `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_KSUN_SuSFS.zip` (Standard) or `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_Battery_KSUN_SuSFS.zip` (Battery Saver).
3. Reboot system.

### Option B: Fastboot (`boot.img`)
```bash
# Standard v2:
unzip boot_wild_custom_v2.img.zip
fastboot flash boot_a boot_wild_custom_v2.img
fastboot flash boot_b boot_wild_custom_v2.img

# Or Battery Saver v2:
unzip boot_wild_custom_v2_battery.img.zip
fastboot flash boot_a boot_wild_custom_v2_battery.img
fastboot flash boot_b boot_wild_custom_v2_battery.img

fastboot reboot
```

---

## 🛠️ Build Scripts & Configuration

All GT 2 Pro ColorOS 17 build scripts, patches, and verified configs are included under [`gt2pro_cos17/`](gt2pro_cos17/):
- [`gt2pro_cos17/apply_patches.sh`](gt2pro_cos17/apply_patches.sh) — applies KSUN `v3.4.2`, SUSFS `v2.4.0`, BBG, BBRv3, NTSync, Droidspaces, WildKernels optimization patches, and Samsung SSG
- [`gt2pro_cos17/build_kernel.sh`](gt2pro_cos17/build_kernel.sh) — builds Standard `WildCustom-v2` `Image` with Clang 12.0.6 + ThinLTO
- [`gt2pro_cos17/build_kernel_battery.sh`](gt2pro_cos17/build_kernel_battery.sh) — builds `WildCustom-v2-Battery` `Image` with Clang 12.0.6 + ThinLTO
- [`gt2pro_cos17/configs/wild_custom.config`](gt2pro_cos17/configs/wild_custom.config) — exact verified Standard `v2` `.config`
- [`gt2pro_cos17/configs/wild_custom_battery.config`](gt2pro_cos17/configs/wild_custom_battery.config) — exact verified Battery Saver `v2` `.config`
- [`gt2pro_cos17/BUILD_REPORT.md`](gt2pro_cos17/BUILD_REPORT.md) — full config diff and `vendor_dlkm` KMI scan report (Standard `v2`)
- [`gt2pro_cos17/BUILD_REPORT_BATTERY.md`](gt2pro_cos17/BUILD_REPORT_BATTERY.md) — Battery Saver config diff and `vendor_dlkm` KMI scan report

---

## 🌟 Credits & Special Thanks

Full credit to the original WildKernels team and every upstream developer whose work powers this kernel:

| Project / Contribution | Developer | Link |
|---|---|---|
| **WildKernels / OnePlus_KernelSU_SUSFS** | WildKernels / fatalcoder524 (TheWildJames) | [WildKernels/OnePlus_KernelSU_SUSFS](https://github.com/WildKernels/OnePlus_KernelSU_SUSFS) |
| **Kernel Patches** | WildKernels | [WildKernels/kernel_patches](https://github.com/WildKernels/kernel_patches) |
| **OnePlusOSS SM8450 Kernel** | OnePlusOSS | [OnePlusOSS/android_kernel_common_oneplus_sm8450](https://github.com/OnePlusOSS/android_kernel_common_oneplus_sm8450) |
| **KernelSU** | tiann | [tiann/KernelSU](https://github.com/tiann/KernelSU) |
| **KernelSU-Next** | rifsxd | [KernelSU-Next/KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) |
| **Magic-KSU** | 5ec1cff | [5ec1cff/KernelSU](https://github.com/5ec1cff/KernelSU) |
| **SUSFS** | simonpunk | [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu) |
| **SUSFS Module** | sidex15 | [sidex15](https://github.com/sidex15) |
| **Sultan Kernels** | kerneltoast | [kerneltoast](https://github.com/kerneltoast) |
| **Baseband Guard** | vc-teahouse | [vc-teahouse/Baseband-guard](https://github.com/vc-teahouse/Baseband-guard) |
| **Droidspaces** | ravindu644 | [ravindu644/Droidspaces-OSS](https://github.com/ravindu644/Droidspaces-OSS) |
| **Samsung SSG I/O Scheduler** | Samsung (`SM-S908B`) | Backported from `SM-S908B_12_Opensource` |
| **AnyKernel3** | osm0sis / WildKernels | [WildKernels/AnyKernel3](https://github.com/WildKernels/AnyKernel3) |
| **GT 2 Pro ColorOS 17 Port & Tuning** | Dev_Eslam (`DevEslam1`) | [DevEslam1](https://github.com/DevEslam1) |

---

## 💝 Donate

- **Fork Maintainer (Dev_Eslam):** [paypal.me/smsmlord33](https://paypal.me/smsmlord33)
- **Upstream WildKernels (fatalcoder524):** [paypal.me/fatalcoder524](https://paypal.me/fatalcoder524)
