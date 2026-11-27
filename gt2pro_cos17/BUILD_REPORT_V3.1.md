# WildCustom-v3.1 Build Report (Realme GT2 Pro / `ferrarri` / ColorOS 17 / Linux 5.10.236)

## 1. Release Summary & What Changed in v3.1

WildCustom-v3.1 builds on the `v3-release` baseline (`86cbc12c9`, Android12-5.10.236, SukiSU-Nova + KPM + SUSFS v2.4.0 + NoMount + Baseband-guard + Samsung SSG + BBRv3) with the following source cleanups, Android 16 compatibility fixes, and stealth updates:

1. **Git Hygiene & Release Tagging (`src/kernel_platform/common`):**
   - Removed all 22 leftover patch `*.orig` files and generated `ld-wrapper` before committing the `v3` tree (`86cbc12c9`, tagged `v3-release`).
   - Committed `v3.1` changes (`8611a369e` + `ef72d5b98`, tagged `v3.1-release`), leaving `git status` completely clean.
2. **Android 16 / ColorOS 17 `CLOSE_RANGE_CLOEXEC` Backport (`src/kernel_patches/common/close_range_cloexec.patch`):**
   - Backported `CLOSE_RANGE_CLOEXEC` (`(1U << 2)`) in `include/uapi/linux/close_range.h` and `__range_cloexec()` in `fs/file.c` for Android 16 `bionic` `posix_spawn(..., POSIX_SPAWN_CLOEXEC_DEFAULT)` (fixes Wi-Fi Hotspot `netd` -> `dnsmasq` and Android 16 services spawning with `CLOEXEC_DEFAULT`).
3. **Silenced SUSFS Sucompat `dmesg` Logspam (`src/kernel_platform/SukiSU-Nova/kernel/feature/sucompat.c`):**
   - Guarded `pr_info("susfs: mark no sucompat checks for pid: '%d', exec: '%s'\n", current->pid, filename->name);` inside `ksu_handle_execveat_init()` with `#ifdef CONFIG_KSU_SUSFS_ENABLE_LOG` so zero `susfs` lines leak into `dmesg` (verified zero `"mark no sucompat checks"` strings compiled into both `Image_v3.1_nokpm` and `Image_v3.1_battery_nokpm`).
4. **Adapted & Wired `hide_adb_jdwp_sockets` for Linux 5.10.236 + SUSFS v2.4.0 (`src/kernel_patches/common/hide_adb_jdwp_sockets_5.10.patch`):**
   - Adapted upstream `hide_adb_jdwp_sockets.patch` (written for 6.1+ `static bool` filldir actors) to Linux `5.10.236`'s `static int` `fillonedir`, `filldir`, `filldir64`, `compat_fillonedir`, and `compat_filldir` callbacks in `fs/readdir.c` using `SUSFS_FILLDIR_SKIP` (`0` for `< 6.1.0`).
   - Adapted `fs/susfs.c` (`__attribute__((hot)) bool susfs_is_inode_sus_path`) for SUSFS `v2.4.0` using RCU-safe `READ_ONCE` dereferences of `inode->i_dentry.first`, `dentry->d_parent`, and `dentry->d_name.name` to hide `/dev/socket/adbd` from app UIDs (`susfs_is_current_app_uid()`).
   - Added `SUSFS_FILLDIR_SKIP` macro and `<linux/cred.h>` / `<linux/version.h>` includes in `include/linux/susfs_def.h`.
   - Hooked `net/unix/af_unix.c` (`unix_stream_ops`, `unix_dgram_ops`, `unix_seqpacket_ops` `.bind`/`.connect`, and `unix_seq_show` for `/proc/net/unix`) to hide and block untrusted app UID access to abstract `@jdwp-control` and `/dev/socket/adbd` sockets.
   - Wired both `close_range_cloexec.patch` and `hide_adb_jdwp_sockets_5.10.patch` into `apply_patches.sh` for reproducible clean builds.
5. **Why `optimise_memcmp.patch` Was Intentionally Skipped:**
   - `src/kernel_patches/common/optimise_memcmp.patch` replaces `arch/arm64/lib/memcmp.S` (`__pi_memcmp`) with a routine whose `L(loop64)` fast path directly uses ARM64 NEON/FP vector registers (`q0`–`q5`, `v0`–`v5`, `umaxp`, `fmov`, `d0`) without calling `kernel_neon_begin()` / `kernel_neon_end()`.
   - Because `memcmp()` is a general-purpose kernel library function invoked anywhere (including non-SIMD kernel paths, softirqs/interrupts, and syscalls while userspace FP/SIMD context is live), touching `q0`–`q5` without saving/restoring NEON state silently corrupts userspace FP/SIMD registers on ARM64. Therefore `optimise_memcmp.patch` is unsafe for kernel use and was deliberately excluded.
6. **Version & Build Metadata Bump (`v3.1`, `KBUILD_BUILD_VERSION=4`):**
   - `build_kernel.sh`: `LOCALVERSION="-android12-WildCustom-v3.1"`, `KBUILD_BUILD_VERSION=4`
   - `build_kernel_battery.sh`: `LOCALVERSION="-android12-WildCustom-v3.1-Battery"`, `KBUILD_BUILD_VERSION=4`
   - `ak3_work/anykernel.sh`: `kernel.string=WildCustom v3.1 5.10.236 (SukiSU-Nova + KPM + SuSFS v2.4.0 + NoMount) for Realme GT 2 Pro`

---

## 2. Architecture & Source Provenance

- **Target Device / SoC:** Realme GT2 Pro (`ferrarri` / `RMX3301` / Qualcomm SM8450 `waipio`) running ColorOS 17 port
- **Kernel Common Source:** `OnePlusOSS/android_kernel_common_oneplus_sm8450` base `8f29664f1` (`clean-base`, Linux `5.10.236`) -> `v3-release` (`86cbc12c9`) -> `v3.1-release` (`ef72d5b98`)
- **Root + KPM Layer:** `SukiSU-Nova/SukiSU-Nova` (`builtin` branch, `KSU_VERSION=30007`, `CONFIG_KSU=y`, `CONFIG_KSU_FEATURE_ADBROOT=y`, `CONFIG_KPM=y`, `# CONFIG_KSU_DEBUG is not set`, `preinit/runner.elf` built & embedded) + sucompat `CONFIG_KSU_SUSFS_ENABLE_LOG` guard
- **KernelPatch / KPM Binary Layer:** `SukiSU_KernelPatch_patch` `0.14.0` (`kpimg` `version=0xe00`, `config=android,release`, `arch=arm64`, EL1h kernel-only `sukisu_kpm_bridge`), patched directly on uncompressed `Image` via `kptools-linux -p -k kpimg` (not `patch_linux` v0.14.0 whose embedded `kpimg` is truncated to 16 bytes)
- **SUSFS:** `simonpunk/susfs4ksu` (`SUSFS_VERSION=v2.4.0`, `# CONFIG_KSU_SUSFS_ENABLE_LOG is not set`, `hide_adb_jdwp_sockets_5.10.patch` applied)
- **Mountless VFS Redirection:** `NoMount` (`6849f00a342b80338fb4398765f75f014dbcd557`, `CONFIG_NOMOUNT=y`)
- **SELinux & Anti-Tamper:** `SELinux Enforcing` + `Baseband-guard` (`48d9fdea643bcb41d204541400e9d8656b97a54f`, `CONFIG_BBG=y`)
- **Performance, Networking & I/O:** `gki_ptrace.patch`, OnePlus `module_overlay`, 21 safe optimizations (`optimise_memcmp.patch` excluded; ext4 commit age kept at 5s), `CLOSE_RANGE_CLOEXEC`, `CONFIG_NTSYNC=y`, `unicode_bypass_fix_6.1-.patch`, `BBRv3` + `fq` default, `IP6_NF_NAT` + `TTL` + `IP_SET`, `TMPFS_XATTR` + `TMPFS_POSIX_ACL`, `Droidspaces`, ColorOS 17-safe `CONFIG_DEBLOAT_VENDOR_MODULES` (29 modules), Samsung `SSG` I/O scheduler, `HZ_100`, `WQ_POWER_EFFICIENT_DEFAULT`

---

## 3. Compiler, KMI, KPM & AVB Verification Summary

- **Toolchain:** Android Clang `12.0.6` (`7416131`, based on `r416183c`), `LLD 12.0.6`, `CONFIG_LTO_CLANG_THIN=y`, `CONFIG_CFI_CLANG=y`, `CONFIG_SHADOW_CALL_STACK=y`, `CONFIG_MODVERSIONS=y`
- **Compiler / CFI Warnings Audit (`build.log` & `build_battery.log`):**
  - **0** compiler/pointer-type/CFI warnings in both Standard (`409s`) and Battery (`422s`) builds (only standard `gki_defconfig` symbol reassignment notices)
- **KMI Verification (`verify_kmi.py` across all 377 `.ko` modules in `kmi_check/`):**
  - Standard `WildCustom-v3.1`: `vmlinux exported symbols: 14710 | Checked .ko modules: 377 | Matched CRCs: 20062 | Mismatches: 0`
  - Battery `WildCustom-v3.1-Battery`: `vmlinux exported symbols: 14710 | Checked .ko modules: 377 | Matched CRCs: 20062 | Mismatches: 0`
- **KPM Binary Verification (`kptools-linux -l -i`):**
  - `out/Image_v3.1` (logs `kpm_patch_v3.1_std.log`, `kpm_info_v3.1_std.log`): `patched=true`, `version=0xe00`, `config=android,release`, `arch=arm64`, `Linux version 5.10.236-android12-WildCustom-v3.1 ... #4 SMP PREEMPT Fri Nov 27 10:06:38 PM UTC 2026`
  - `out/Image_v3.1_battery` (logs `kpm_patch_v3.1_battery.log`, `kpm_info_v3.1_battery.log`): `patched=true`, `version=0xe00`, `config=android,release`, `arch=arm64`, `Linux version 5.10.236-android12-WildCustom-v3.1-Battery ... #4 SMP PREEMPT Fri Nov 27 10:13:36 PM UTC 2026`
- **Ramdisk & AVB Signing (`avbtool.py verify_image` with `testkey_rsa4096.pem`):**
  - Repacked from `boot_ref/boot.img` using `boot_ref/ramdisk.clean.cpio` (stock `init` 3,263,568 bytes `0750`, no `init.real`, no `kernelsu.ko`) via `magiskboot repack`.
  - Signed with `avbtool.py add_hash_footer` (`SHA256_RSA4096`, `partition_size=201326592`, `rollback_index=0`, `os_version=12`, `security_patch=2026-06-01`) and verified (`Successfully verified footer and SHA256_RSA4096 vbmeta struct` + `Successfully verified sha256 hash`) on all 4 boot images.
- **AnyKernel3 Zips:**
  - Verified `unzip -t` OK on both zips and confirmed inner `Image` SHA-256 matches `out/Image_v3.1` and `out/Image_v3.1_battery` respectively, with `anykernel.sh` `kernel.string` updated to `WildCustom v3.1`.

---

## 4. Deliverables & SHA-256 Checksums

| File | Size (bytes) | SHA-256 |
|---|---:|---|
| `out/boot_wild_custom_v3.1.img` | 201,326,592 | `36b401df10c23f34f72dfd177577b66405a25fc0031e8c1f0e8f8fc4eb0a9fc8` |
| `out/boot_wild_custom_v3.1_battery.img` | 201,326,592 | `aba16bd2001ce065ed441ff50746029cd9b471086522401aa1c2b908ffe711e7` |
| `out/boot_wild_custom_v3.1_nokpm.img` | 201,326,592 | `79d8e740aed53ea13cb66e8696dccbcaeb6cc1c332935c8325f7fd3c5ea3804f` |
| `out/boot_wild_custom_v3.1_battery_nokpm.img` | 201,326,592 | `7fb0d7e1c8fe08fd2552ca29fdbafdabb3bed73f9aa5b26468d55e6fb564ff12` |
| `out/AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_SukiSU_KPM_SuSFS_NoMount.zip` | 20,806,144 | `0c8834566894ad141e5480e31597388831203deae43f25c5ed09059d8fe85a10` |
| `out/AK3_GT2Pro_COS17_5.10.236_WildCustom_v3.1_Battery_SukiSU_KPM_SuSFS_NoMount.zip` | 20,806,949 | `94817bd5114cf02a115f853027db9568bde2fdbe2d51873324ebe5f01da864f8` |
| `out/Image_v3.1` | 44,736,112 | `71308149aadc28e723f13bdce9e4ba8ce0d2f4c93157bd0382192a4c5f4437f5` |
| `out/Image_v3.1.gz` | 17,176,180 | `4224d68ec7170114850c70bbbf11bf9dc041ed067f7569d50af1af612ce9da13` |
| `out/Image_v3.1_nokpm` | 44,439,692 | `ff6a1b02ac772473d354b181a41a60872545632c68898e38c23a94dd54c1486e` |
| `out/Image_v3.1_battery` | 44,670,576 | `e539646db37e49cdd0b18f10be8c60ccfaa4e1922cdc39b494bf766c8eb60c9c` |
| `out/Image_v3.1_battery.gz` | 17,173,419 | `65f8062b0f119c8461bee42383a697a0262f511e8e9e32f71194c7e0c5997d63` |
| `out/Image_v3.1_battery_nokpm` | 44,374,156 | `1249b0db7d6450fbd0fa3445673f325903863fdafa685cebc97ad8abc7782a5d` |
| `out/userspace/GT2Pro_COS17_Tweaks_v1.9_NoMount.zip` | 184,135 | `70284afee81dbab738388d6463d272e07b61a09dd9f817ccf81e6ad0d2649717` |
| `out/userspace/NoMount-v2.3.1-release-785.zip` | 588,142 | `f430f0c881521dc8e3bf84d29ef8c6ac1ff86af152a44ef0735613f30bac445e` |
| `out/userspace/ksu_module_susfs_v2.4.0_official.zip` | 19,785 | `5dd1b5e30fdf7dd1c1f360a830844663f3abc67d0e9bb026c4f0bc00b133b836` |
| `out/userspace/SukiSU_Nova_v3.0.0_35000-arm64-v8a-release.apk` | 12,016,450 | `1202adb835a64d8b3df703da7884a2966f8728c131cffb29fb5f48d31d81ac85` |
