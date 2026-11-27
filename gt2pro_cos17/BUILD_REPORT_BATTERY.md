# Custom WildKernels android12-5.10.236 WildCustom-v2-Battery Build Report (Realme GT2 Pro / ferrarri / ColorOS 17)

## 1. Build Identity & Source Provenance
- **Target Device / SoC:** Realme GT2 Pro (`ferrarri` / Qualcomm SM8450 `waipio`) running ColorOS 17 port
- **Kernel Uname:** `Linux version 5.10.236-android12-WildCustom-v2-Battery (OnePlus@ubuntu-build) (Android (7416131, based on r416183c) clang version 12.0.6, LLD 12.0.6) #2 SMP PREEMPT`
- **Build Script:** `/run/media/eslam/linux/rom/kernels/wild-510/build_kernel_battery.sh`
- **Base Edition:** Built from the identical patched `WildCustom-v2` tree (`Linux 5.10.236`, `KSU_VERSION=33355` v3.4.2, `SUSFS v2.4.0` with logging off, `BBG 48d9fdea`, `BBRv3` + `FQ` defaults, Samsung `SSG` I/O scheduler, `HZ_100`, `WQ_POWER_EFFICIENT_DEFAULT=y`, `CONFIG_LSM` without `landlock`, `JBD2_DEFAULT_MAX_COMMIT_AGE=5`, 29-module `CONFIG_DEBLOAT_VENDOR_MODULES`), keeping all standard `WildCustom-v2` artifacts untouched side-by-side.

## 2. Deliverables & Checksums
| Artifact | Size | SHA-256 |
|---|---|---|
| `Image_battery` | 44,570,620 bytes (42.51 MiB) | `2f23149f76c4de234cea01ae727d205b18e0824ae06d7cb5a1f017940c226c42` |
| `Image_battery.gz` | 17,010,738 bytes (16.22 MiB) | `9a197551753bc080cef0ee5b7d45fa89cf98a29ff65a7dd5932b775bb855c5c3` |
| `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_Battery_KSUN_SuSFS.zip` | 20,677,773 bytes (19.72 MiB) | `9f232da4e24e1170157044d24ed0187a5e7d3e0ac088fa0ac7c010b0daebee58` |
| `boot_wild_custom_v2_battery.img` | 201,326,592 bytes (192.00 MiB, AVB-verified) | `3bfdf3077ba897437108fcca116edd243f0885741f45b8fc151b81ea98d7acf3` |

- **`boot_wild_custom_v2_battery.img` Integrity:** Repacked from `boot_ref/boot.img` using `magiskboot` and signed with AVB `SHA256_RSA4096` (`avbtool verify_image` verified both the vbmeta footer and `boot` SHA-256 hash descriptor for the 19,030,016-byte image).
- **Standard `WildCustom-v2` Preservation:** `out/Image`, `out/boot_wild_custom_v2.img`, `out/AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_KSUN_SuSFS.zip`, `work/out/images/boot.img`, and `ColorOS17.0.0.155_RMX3301_GT2Pro_Port.zip` were not modified.

## 3. KMI / Modversions Verification (`vendor_dlkm.img`)
- **Built `vmlinux.symvers`:** 14,706 exported symbols (`CONFIG_MODVERSIONS=y`)
- **Full `vendor_dlkm.img` Scan:** Checked **all 377 `.ko` modules** in `/run/media/eslam/linux/rom/kernels/wild-510/kmi_check/`
- **Result:** **20,062 / 20,062 vmlinux symbol CRCs matched (0 mismatches)** — 100% KMI-compatible with ColorOS 17 `vendor_dlkm.img`.

## 4. Battery & Sleep Optimizations (`wild_custom.config` vs `wild_custom_battery.config`)
All 8 optimizations target kernel timer wakeups, idle link power, and suspend overhead while leaving app scheduling, network sockets, foreground services, alarms, and active userspace wakelocks untouched so background apps continue running normally.

| Config | `WildCustom-v2` | `WildCustom-v2-Battery` | Why It Saves Sleep/Idle Battery Safely |
|---|---|---|---|
| `CONFIG_LOCALVERSION` | `"-android12-WildCustom-v2"` | `"-android12-WildCustom-v2-Battery"` | Identifies Battery Saver edition in `uname -r` |
| `CONFIG_KFENCE_SAMPLE_INTERVAL` | `500` | `0` | Keeps `CONFIG_KFENCE=y` for KMI while disabling the 500 ms periodic KFENCE timer and guard-page workqueue |
| `CONFIG_SUSPEND_SKIP_SYNC` | `n` | `y` | Skips redundant full-FS `ksys_sync()` flushes on every locked wake/re-suspend cycle (`/sys/power/sync_on_suspend`); normal `fsync()` and periodic writeback remain active |
| `CONFIG_DEFAULT_HUNG_TASK_TIMEOUT` | `120` | `0` | Keeps `CONFIG_DETECT_HUNG_TASK=y` for KMI while parking `khungtaskd` instead of scanning all tasks every 120s |
| `CONFIG_WQ_WATCHDOG` | `y` | `n` | Eliminates the periodic 30s `wq_watchdog_timer` wakeup across workqueue pools |
| `CONFIG_PM_WAKELOCKS_GC` | `n` | `y` | Garbage-collects stale inactive userspace wakelocks (>300s idle, >100 entries) without touching active background app wakelocks |
| `CONFIG_PCIEASPM_DEFAULT` / `CONFIG_PCIEASPM_POWERSAVE` | `y` / `n` | `n` / `y` | Sets default PCIe ASPM policy to `POLICY_POWERSAVE` (L0s/L1 link power saving for PCIe peripherals such as QCA6490/WCN6855 Wi-Fi) |
| `CONFIG_CPU_IDLE_GOV_MENU` / `CONFIG_CPU_IDLE_GOV_TEO` | `y` / `y` | `n` / `y` | Uses ARM64 Timer-Events-Oriented (`teo`) as sole built-in cpuidle fallback alongside `qcom_lpm.ko` |
| `CONFIG_CONSOLE_LOGLEVEL_DEFAULT` | `7` | `4` | Filters verbose info/debug printk console chatter down to `WARN`/`ERR` (`4`) |
