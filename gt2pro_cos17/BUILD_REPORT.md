# Custom WildKernels android12-5.10.236 Build Report (Realme GT2 Pro / ferrarri / ColorOS 17)

## 1. Build Identity & Source Provenance
- **Target Device / SoC:** Realme GT2 Pro (`ferrarri` / Qualcomm SM8450 `waipio`) running ColorOS 17 port
- **Kernel Uname:** `Linux version 5.10.236-android12-WildCustom (OnePlus@ubuntu-build) (Android (7416131, based on r416183c) clang version 12.0.6, LLD 12.0.6) #1 SMP PREEMPT`
- **Kernel Common Source:** `OnePlusOSS/android_kernel_common_oneplus_sm8450` branch `oneplus/sm8450_b_16.0_oneplus_10_pro` commit `8f29664f1e8fd9360ca79ededc5fe3485689613d` (Linux `5.10.236`)
- **OPlus Built-in Subtrees:** `OnePlusOSS/android_kernel_modules_and_devicetree_oneplus_sm8450` (`vendor/oplus/kernel/cpu`, `vendor/oplus/kernel/storage`, sparse-checked out from `oneplus/sm8450_b_16.0_oneplus_10_pro`)
- **WildKernels Reference:** `WildKernels/OnePlus_KernelSU_SUSFS` tag `v2.4.0-r1` (`configs/a16/OP10pro.json`, `manifests/a16/oneplus_10_pro_w.xml`) + `WildKernels/kernel_patches` (`main`)
- **KernelSU-Next:** `dev` branch, commit `3660779ea2e2fe1adb27616d8aad9ffaad717501` (`KSU_VERSION=33355`, tag `v3.4.2`)
- **SUSFS:** `simonpunk/susfs4ksu` branch `gki-android12-5.10` (`SUSFS_VERSION=v2.4.0`)
- **Baseband-guard (BBG):** `vc-teahouse/Baseband-guard` (`main`, version `48d9fdea`)
- **Samsung SSG I/O Scheduler:** Backported from Samsung SM8450 (`SM-S908B_12_Opensource`, commit `2e1d9ddbf7a1`) — self-contained `block/ssg-iosched.c`, `block/ssg-cgroup.c`, `block/ssg-cgroup.h` with zero KMI impact
- **AnyKernel3:** `WildKernels/AnyKernel3` commit `0b46673ae91aee8d60bd6ee257b4d56d3f6a0114` (`do.check_boot_version=1`)

## 2. Toolchain
- **Compiler:** Android Clang 12.0.6 (`7416131`, based on `r416183c`, exact match to ColorOS 17 port kernel) from CodeLinaro `kernelplatform/prebuilts-master/clang/host/linux-x86` (`0fc3d01a780023469b7acc18c56a9cf5099a6d6c`)
- **Linker & LTO:** `LLD 12.0.6` with `CONFIG_LTO_CLANG_THIN=y` (`LLVM=1 LLVM_IAS=1`)
- **Build Tools:** CodeLinaro `kernel/prebuilts/build-tools` (`10ab783184f77d3ea15bf666426a7138b0f62bfc`) + user-space portable Ubuntu sysroot under `/run/media/eslam/linux/rom/kernels/wild-510/tools/sysroot/` (zero sudo / zero host package changes)

## 3. Deliverables & Checksums
| Artifact | Size | SHA-256 |
|---|---|---|
| `Image` | 44,570,620 bytes (42.51 MiB) | `8c58c77f73e1a1076ebe15a39a75d1f9f4351b4d9c9986dc0a1306d21aebd10a` | `159537cfc84f0fa1318804f140f45ca15b851b749351bd41ba65e2147e64140f` | `370aef2a7139fbbf70f85c56937d876a53f4cd74410513f078ceec1460562a8e` | `5c734dc2c55d02f4d9eca3576222814918a0a07b758cbe15c2d15e350fc56619` |
| `Image.gz` | 17,011,562 bytes (16.22 MiB) | `51868a88621b42ab8ba10ed01890a8c0400ecbc2c6a06c34b8dc700a58a9c6ec` | `cc16ae53659b0eaacd38eb56aa293f7a77ff77165a63700d0b8dddd244ecb14f` | `8a02619b92c3d73c5600aba279a23f9a76eb76bfa3b4f80d1e754c85e1a92ab4` | `f8db4536ef8847683f4436da7e14fb95b66762be736b9e0f677c712e47e95b5b` |
| `AK3_GT2Pro_COS17_5.10.236_WildCustom_KSUN_SuSFS.zip` | 20,682,625 bytes (19.72 MiB) | `c94bd85758e4022a6f341627b91644a02a3712d9843f31dc76e68a3abe86b716` | `c801cc591a568a123cb4f6d88c67210a47e05d8ed878675cf9136c84a8377c53` | `7edaeb730785421aabde84113cfde36971a44025934a3c6bcf9dce69f87cdfc1` | `405e048b03eaef6622eb436e47dfd6140b4187f320eb8b62a1239e6cdf1b06a9` |
| `boot_wild_custom.img` | 201,326,592 bytes (192.00 MiB, AVB-verified) | `db140b47af876427ac9fe8238cbd4f66800e41ba93c73702e9a6b6e36565c4ad` | `0c07f4e06c184ac9d8d05cc77ab1a639fb34dde79881dc0b71d1823ee85f0121` | `05134fe11d0efce0244c8b8e82c6cdfb50b132672f22f40983f568e9bcafda05` | `6efea4c9418543c62a6f6909e67769155ca1316a842a91c47f7b175b3d274c36` |

- **`boot_wild_custom.img` Integrity:** Repacked from a workspace copy of `/run/media/eslam/linux/rom/work/out/images/boot.img` using `magiskboot`. Preserves Boot Header v4, `KERNEL_FMT=gzip`, `RAMDISK_FMT=lz4_legacy`, `RAMDISK_SZ=2092663`, `OS_VERSION=12.0.0`, `OS_PATCH_LEVEL=2026-06`, `PAGESIZE=4096`, and exact 192 MiB partition image size. Original `work/out/images/boot.img` was never modified.

## 4. KMI / Modversions Verification (`vendor_dlkm.img`)
- **Built `vmlinux.symvers`:** 14,706 exported symbols (`CONFIG_MODVERSIONS=y`)
- **Full `vendor_dlkm.img` Scan:** Checked **all 377 `.ko` modules** in `/lib/modules` of `/run/media/eslam/linux/rom/work/out/images/vendor_dlkm.img`
- **Result:** **20,062 / 20,062 vmlinux symbol CRCs matched (0 mismatches)** — 100% KMI-compatible with ColorOS 17 `vendor_dlkm.img`.

## 5. Key Custom Decisions (Port Advantages Preserved)
1. **`CONFIG_IP6_NF_NAT=y` & `CONFIG_IP6_NF_TARGET_MASQUERADE=y`:** Enabled natively AND **not** hidden via `fake_config.patch` (unlike stock WildKernels which fake-stripped `CONFIG_IP6_NF_NAT` from `/proc/config.gz`), matching the ColorOS 17 port's visible IKCONFIG.
2. **`CONFIG_MQ_IOSCHED_SSG=y` & `CONFIG_MQ_IOSCHED_SSG_CGROUP=y`:** Backported Samsung's 5.10 SSG multi-queue I/O scheduler + cgroup support (`block/ssg-iosched.c`, `block/ssg-cgroup.c`) and set `ssg` as default elevator without touching any KMI-tracked structs.
3. **`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`:** Preserved from ColorOS 17 port for idle power efficiency.
4. **`landlock` + `baseband_guard` in `CONFIG_LSM`:** Set `CONFIG_LSM="landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"` so both Landlock sandboxing and Baseband-guard LSM are active.
5. **`CONFIG_HZ_100=y` (vs stock WildKernels `HZ_250`):** Kept `CONFIG_HZ_100=y` (`CONFIG_HZ=100`) matching the ColorOS 17 port kernel's power efficiency. None of the WildKernels patches (KSUN, SUSFS, BBRv3, CAKE/PIE, NTSync, Droidspaces, BBG, SSG) require `HZ_250`.
6. **`CONFIG_DEBLOAT_VENDOR_MODULES` Review for ColorOS 17:**
   - **Blocked (29 modules):**
     - Root/conflict prevention: `kernelsu`, `oplus_network_tuning`, `oplus_networks_tuning` (conflicts with BBR/BBRv3)
     - OPlus security/tamper telemetry guards: `oplus_security_guard`, `oplus_secure_harden`, `oplus_security_keventupload`, `oplus_secure_guard_new`, `oplus_secure_guard`
     - QCOM CoreSight/STM/debug tracing overhead (base `coresight` kept): `coresight_tpda`, `coresight_tgu`, `coresight_trace_noc`, `coresight_cti`, `coresight_qmi`, `coresight_dummy`, `coresight_remote_etm`, `coresight_tpdm`, `coresight_uetm`, `coresight_stm`, `coresight_tmc_sec`, `f_fs_ipc_log`, `qcom_iommu_debug`, `qti_battery_debug`, `rdbg`, `stm_heartbeat`, `stm_p_ost`, `stm_core`, `stm_ftrace`, `stm_console`, `spmi_pmic_arb_debug`
   - **Intentionally KEPT (unblocked vs stock WildKernels OP10pro) for ColorOS 17 stability:**
     - `oplus_vip_task` (ColorOS UI/task priority scheduling)
     - `oplus_data_module` (ColorOS mobile data / netlink helper)
     - `oplus_network_linkpower_module` (Wi-Fi/cellular link power management)
     - `oplus_score` (Wi-Fi/network quality scoring)
     - `oplus_qr_scan` (OPlus QR/camera helper)
     - *(Note: `oplus_dns_cache` is not present in this ROM's `vendor_dlkm.img`)*

## 6. Config Diff: Built `wild_custom.config` vs ColorOS 17 `port_boot.config`
| Config | ColorOS 17 Port | WildCustom 5.10.236 |
|---|---|---|
| `CONFIG_DEBLOAT_VENDOR_MODULES` | `<absent>` | `"kernelsu,oplus_security_guard,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,oplus_network_tuning,oplus_networks_tuning,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug"` |
| `CONFIG_DEFAULT_BBR` | `<absent>` | `n` |
| `CONFIG_DEFAULT_BBR3` | `<absent>` | `n` |
| `CONFIG_DEFAULT_CUBIC` | `<absent>` | `y` |
| `CONFIG_DEFAULT_RENO` | `<absent>` | `n` |
| `CONFIG_DEVTMPFS` | `n` | `y` |
| `CONFIG_DEVTMPFS_MOUNT` | `<absent>` | `n` |
| `CONFIG_FRAME_WARN` | `2048` | `0` |
| `CONFIG_IP6_NF_MATCH_HL` | `n` | `y` |
| `CONFIG_IP6_NF_TARGET_HL` | `n` | `y` |
| `CONFIG_IPC_NS` | `<absent>` | `y` |
| `CONFIG_IP_NF_TARGET_TTL` | `n` | `y` |
| `CONFIG_KSU` | `<absent>` | `y` |
| `CONFIG_KSU_DEBUG` | `<absent>` | `n` |
| `CONFIG_KSU_DISABLE_MANAGER` | `<absent>` | `n` |
| `CONFIG_KSU_DISABLE_POLICY` | `<absent>` | `n` |
| `CONFIG_KSU_SUSFS` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_ENABLE_LOG` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_OPEN_REDIRECT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_PRIORITY_UID_FILTER` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SPOOF_CMDLINE_OR_BOOTCONFIG` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SPOOF_UNAME` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_KSTAT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_MAP` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_MOUNT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_PATH` | `<absent>` | `y` |
| `CONFIG_LOCALVERSION` | `""` | `"-android12-WildCustom"` |
| `CONFIG_LOCALVERSION_AUTO` | `y` | `n` |
| `CONFIG_LSM` | `"landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,smack,tomoyo,apparmor,bpf,baseband_guard"` | `"landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"` |
| `CONFIG_MACVLAN` | `n` | `y` |
| `CONFIG_MACVTAP` | `<absent>` | `n` |
| `CONFIG_MODULE_SCMVERSION` | `y` | `<absent>` |
| `CONFIG_NETFILTER_XT_MATCH_RECENT` | `n` | `y` |
| `CONFIG_NETFILTER_XT_TARGET_HL` | `n` | `y` |
| `CONFIG_NETFILTER_XT_TARGET_LOG` | `n` | `y` |
| `CONFIG_NET_SCH_CAKE` | `n` | `y` |
| `CONFIG_NET_SCH_FQ_PIE` | `<absent>` | `y` |
| `CONFIG_NET_SCH_PIE` | `n` | `y` |
| `CONFIG_NF_LOG_COMMON` | `<absent>` | `y` |
| `CONFIG_NF_LOG_IPV4` | `n` | `y` |
| `CONFIG_NF_LOG_IPV6` | `n` | `y` |
| `CONFIG_NTSYNC` | `<absent>` | `y` |
| `CONFIG_PID_NS` | `n` | `y` |
| `CONFIG_POSIX_MQUEUE` | `n` | `y` |
| `CONFIG_POSIX_MQUEUE_SYSCTL` | `<absent>` | `y` |
| `CONFIG_SYSVIPC` | `n` | `y` |
| `CONFIG_SYSVIPC_COMPAT` | `<absent>` | `y` |
| `CONFIG_SYSVIPC_SYSCTL` | `<absent>` | `y` |
| `CONFIG_TCP_CONG_ADVANCED` | `n` | `y` |
| `CONFIG_TCP_CONG_BBR` | `<absent>` | `y` |
| `CONFIG_TCP_CONG_BBR3` | `<absent>` | `y` |
| `CONFIG_TCP_CONG_BIC` | `<absent>` | `m` |
| `CONFIG_TCP_CONG_CDG` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_DCTCP` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_HSTCP` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_HTCP` | `<absent>` | `m` |
| `CONFIG_TCP_CONG_HYBLA` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_ILLINOIS` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_LP` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_NV` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_SCALABLE` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_VEGAS` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_VENO` | `<absent>` | `n` |
| `CONFIG_TCP_CONG_WESTWOOD` | `<absent>` | `m` |
| `CONFIG_TCP_CONG_YEAH` | `<absent>` | `n` |
| `CONFIG_TMPFS_POSIX_ACL` | `n` | `y` |
| `CONFIG_TMPFS_XATTR` | `n` | `y` |
| `CONFIG_USER_NS` | `n` | `y` |

## 7. Config Diff: Built `wild_custom.config` vs Stock WildKernels `op10pro_a16_5.10.236.zip.config`
| Config | Stock WildKernels OP10pro A16 | WildCustom 5.10.236 |
|---|---|---|
| `CONFIG_DEBLOAT_VENDOR_MODULES` | `"kernelsu,oplus_security_guard,oplus_qr_scan,oplus_score,oplus_vip_task,oplus_dns_cache,oplus_network_linkpower_module,oplus_data_module,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug,oplus_network_tuning,oplus_networks_tuning"` | `"kernelsu,oplus_security_guard,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,oplus_network_tuning,oplus_networks_tuning,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug"` |
| `CONFIG_HZ` | `250` | `100` |
| `CONFIG_HZ_100` | `n` | `y` |
| `CONFIG_HZ_250` | `y` | `n` |
| `CONFIG_IP6_NF_NAT` | `n` | `y` |
| `CONFIG_LOCALVERSION` | `"-android12-OP-WILD"` | `"-android12-WildCustom"` |
| `CONFIG_LSM` | `"lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"` | `"landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"` |
| `CONFIG_MQ_IOSCHED_SSG` | `<absent>` | `y` |
| `CONFIG_MQ_IOSCHED_SSG_CGROUP` | `<absent>` | `y` |
| `CONFIG_TCP_CONG_ADVANCED` | `n` | `y` |
| `CONFIG_WQ_POWER_EFFICIENT_DEFAULT` | `n` | `y` |
