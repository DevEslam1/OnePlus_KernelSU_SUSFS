# Custom WildKernels android12-5.10.236 WildCustom-v2 Build Report (Realme GT2 Pro / ferrarri / ColorOS 17)

## 1. Build Identity & Source Provenance
- **Target Device / SoC:** Realme GT2 Pro (`ferrarri` / Qualcomm SM8450 `waipio`) running ColorOS 17 port
- **Kernel Uname:** `Linux version 5.10.236-android12-WildCustom-v2 (OnePlus@ubuntu-build) (Android (7416131, based on r416183c) clang version 12.0.6, LLD 12.0.6) #2 SMP PREEMPT`
- **Kernel Common Source:** `OnePlusOSS/android_kernel_common_oneplus_sm8450` branch `oneplus/sm8450_b_16.0_oneplus_10_pro` commit `8f29664f1e8fd9360ca79ededc5fe3485689613d` (Linux `5.10.236`)
- **OPlus Built-in Subtrees:** `OnePlusOSS/android_kernel_modules_and_devicetree_oneplus_sm8450` (`vendor/oplus/kernel/cpu`, `vendor/oplus/kernel/storage`, sparse-checked out from `oneplus/sm8450_b_16.0_oneplus_10_pro`)
- **WildKernels Reference:** `WildKernels/OnePlus_KernelSU_SUSFS` tag `v2.4.0-r1` (`configs/a16/OP10pro.json`, `manifests/a16/oneplus_10_pro_w.xml`) + `WildKernels/kernel_patches` (`main`)
- **KernelSU-Next:** `dev` branch, commit `4c706b5938665866ebe16944a481a7b91e3396af` (`KSU_VERSION=33355`, tag `v3.4.2`)
- **SUSFS:** `simonpunk/susfs4ksu` branch `gki-android12-5.10` (`SUSFS_VERSION=v2.4.0`)
- **Baseband-guard (BBG):** `vc-teahouse/Baseband-guard` (`main`, version `48d9fdea`)
- **Samsung SSG I/O Scheduler:** Backported from Samsung SM8450 (`SM-S908B_12_Opensource`, commit `2e1d9ddbf7a1`) — self-contained `block/ssg-iosched.c`, `block/ssg-cgroup.c`, `block/ssg-cgroup.h` with zero KMI impact
- **AnyKernel3:** `WildKernels/AnyKernel3` commit `0b46673ae91aee8d60bd6ee257b4d56d3f6a0114` (`do.check_boot_version=0`, explicit 5.10 GKI slot guard)

## 2. Toolchain
- **Compiler:** Android Clang 12.0.6 (`7416131`, based on `r416183c`, exact match to ColorOS 17 port kernel) from CodeLinaro `kernelplatform/prebuilts-master/clang/host/linux-x86` (`0fc3d01a780023469b7acc18c56a9cf5099a6d6c`)
- **Linker & LTO:** `LLD 12.0.6` with `CONFIG_LTO_CLANG_THIN=y` (`LLVM=1 LLVM_IAS=1`)
- **Build Tools:** CodeLinaro `kernel/prebuilts/build-tools` (`10ab783184f77d3ea15bf666426a7138b0f62bfc`) + user-space portable Ubuntu sysroot under `/run/media/eslam/linux/rom/kernels/wild-510/tools/sysroot/` (zero sudo / zero host package changes)

## 3. Deliverables & Checksums
| Artifact | Size | SHA-256 |
|---|---|---|
| `Image` | 44,570,620 bytes (42.51 MiB) | `1a2eaea8dd21d95c24eae28d629fab9d586ffa3f7fc9b57a90790a879c14f9d5` |
| `Image.gz` | 17,011,548 bytes (16.22 MiB) | `b0bac467e94a80f5df99697156c603c5f56042153896a3116e05449b4b582736` |
| `AK3_GT2Pro_COS17_5.10.236_WildCustom_v2_KSUN_SuSFS.zip` | 20,682,339 bytes (19.72 MiB) | `4792901135d496762f93ee8093764e42f23ff70f37b5c9aef201aebb2624323f` |
| `boot_wild_custom_v2.img` | 201,326,592 bytes (192.00 MiB, AVB-verified) | `5105ad0008fb51870238c7602e828d8655a00e91259ef87fbde28f78dcd48a02` |

- **`boot_wild_custom_v2.img` Integrity:** Repacked from `boot_ref/boot.img` using `magiskboot` and signed with AVB `SHA256_RSA4096` (`avbtool verify_image` passed on `work/out/images/boot.img`, and synced into `ColorOS17.0.0.155_RMX3301_GT2Pro_Port.zip` as `ZIP_STORED` with verified CRC-32 `cdb99799`). Compatibility copies `boot_wild_custom.img` and `AK3_GT2Pro_COS17_5.10.236_WildCustom_KSUN_SuSFS.zip` match the `v2` checksums.

## 4. KMI / Modversions Verification (`vendor_dlkm.img`)
- **Built `vmlinux.symvers`:** 14,706 exported symbols (`CONFIG_MODVERSIONS=y`)
- **Full `vendor_dlkm.img` Scan:** Checked **all 377 `.ko` modules** in `/run/media/eslam/linux/rom/kernels/wild-510/kmi_check/`
- **Result:** **20,062 / 20,062 vmlinux symbol CRCs matched (0 mismatches)** — 100% KMI-compatible with ColorOS 17 `vendor_dlkm.img`.

## 5. Key Custom Decisions & v2 Fixes
1. **`CONFIG_LSM` Cleanup (v2):** Removed nonexistent `"landlock"` from `security/Kconfig`, `gki_defconfig`, `apply_patches.sh`, and `build_kernel.sh` (Landlock is not present in Linux 5.10). Active `CONFIG_LSM` is `"lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"`.
2. **SUSFS v2.4.0 Kconfig Cleanup & Quiet Logging (v2):** Removed legacy/nonexistent `CONFIG_KSU_SUSFS_*` symbols from `gki_defconfig` and `apply_patches.sh`, keeping only valid SUSFS v2.4.0 options with `# CONFIG_KSU_SUSFS_ENABLE_LOG is not set` to prevent dmesg ringbuffer spam.
3. **Crash-Safe ext4 Commit Age (v2):** Reverted `increase_ext4_default_commit_age.patch` (`JBD2_DEFAULT_MAX_COMMIT_AGE` restored from `30` back to `5` seconds in `include/linux/jbd2.h` and removed from `apply_patches.sh`). Also cleaned leftover patch `*.orig` files (preserving `gki_defconfig.orig`).
4. **BBRv3 + FQ Defaults & Visible IPv6 NAT:** Enabled `CONFIG_TCP_CONG_BBR3=y` (`CONFIG_DEFAULT_BBR3=y`, `CONFIG_DEFAULT_TCP_CONG="bbr3"`), `CONFIG_NET_SCH_FQ=y` (`CONFIG_DEFAULT_FQ=y`, `CONFIG_DEFAULT_NET_SCH="fq"`), and native `CONFIG_IP6_NF_NAT=y` & `CONFIG_IP6_NF_TARGET_MASQUERADE=y` without fake-stripping IKCONFIG.
5. **`CONFIG_MQ_IOSCHED_SSG=y` & `CONFIG_MQ_IOSCHED_SSG_CGROUP=y`:** Backported Samsung's 5.10 SSG multi-queue I/O scheduler + cgroup support (`block/ssg-iosched.c`, `block/ssg-cgroup.c`) and set `ssg` as default elevator without touching any KMI-tracked structs.
6. **`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y` & `CONFIG_HZ_100=y`:** Preserved from ColorOS 17 port kernel for idle power efficiency.
7. **`CONFIG_DEBLOAT_VENDOR_MODULES` Review for ColorOS 17:**
   - **Blocked (29 modules):**
     - Root/conflict prevention: `kernelsu`, `oplus_network_tuning`, `oplus_networks_tuning` (conflicts with BBR/BBRv3)
     - OPlus security/tamper telemetry guards: `oplus_security_guard`, `oplus_secure_harden`, `oplus_security_keventupload`, `oplus_secure_guard_new`, `oplus_secure_guard`
     - QCOM CoreSight/STM/debug tracing overhead (base `coresight` kept): `coresight_tpda`, `coresight_tgu`, `coresight_trace_noc`, `coresight_cti`, `coresight_qmi`, `coresight_dummy`, `coresight_remote_etm`, `coresight_tpdm`, `coresight_uetm`, `coresight_stm`, `coresight_tmc_sec`, `f_fs_ipc_log`, `qcom_iommu_debug`, `qti_battery_debug`, `rdbg`, `stm_heartbeat`, `stm_p_ost`, `stm_core`, `stm_ftrace`, `stm_console`, `spmi_pmic_arb_debug`
   - **Intentionally KEPT (unblocked vs stock WildKernels OP10pro) for ColorOS 17 stability:**
     - `oplus_vip_task`, `oplus_data_module`, `oplus_network_linkpower_module`, `oplus_score`, `oplus_qr_scan`

## 6. Config Diff: Built `wild_custom.config` vs ColorOS 17 `port_boot.config`
| Config | ColorOS 17 Port | WildCustom-v2 5.10.236 |
|---|---|---|
| `CONFIG_DEBLOAT_VENDOR_MODULES` | `<absent>` | `"kernelsu,oplus_security_guard,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,oplus_network_tuning,oplus_networks_tuning,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug"` |
| `CONFIG_DEFAULT_BBR` | `<absent>` | `n` |
| `CONFIG_DEFAULT_BBR3` | `<absent>` | `y` |
| `CONFIG_DEFAULT_CODEL` | `<absent>` | `n` |
| `CONFIG_DEFAULT_CUBIC` | `<absent>` | `n` |
| `CONFIG_DEFAULT_FQ` | `<absent>` | `y` |
| `CONFIG_DEFAULT_FQ_CODEL` | `<absent>` | `n` |
| `CONFIG_DEFAULT_FQ_PIE` | `<absent>` | `n` |
| `CONFIG_DEFAULT_NET_SCH` | `<absent>` | `"fq"` |
| `CONFIG_DEFAULT_PFIFO_FAST` | `<absent>` | `n` |
| `CONFIG_DEFAULT_RENO` | `<absent>` | `n` |
| `CONFIG_DEFAULT_SFQ` | `<absent>` | `n` |
| `CONFIG_DEFAULT_TCP_CONG` | `"cubic"` | `"bbr3"` |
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
| `CONFIG_KSU_SUSFS_ENABLE_LOG` | `<absent>` | `n` |
| `CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_OPEN_REDIRECT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_PRIORITY_UID_FILTER` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SPOOF_CMDLINE_OR_BOOTCONFIG` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SPOOF_UNAME` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_KSTAT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_MAP` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_MOUNT` | `<absent>` | `y` |
| `CONFIG_KSU_SUSFS_SUS_PATH` | `<absent>` | `y` |
| `CONFIG_LOCALVERSION` | `""` | `"-android12-WildCustom-v2"` |
| `CONFIG_LOCALVERSION_AUTO` | `y` | `n` |
| `CONFIG_LSM` | `"landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,smack,tomoyo,apparmor,bpf,baseband_guard"` | `"lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"` |
| `CONFIG_MACVLAN` | `n` | `y` |
| `CONFIG_MACVTAP` | `<absent>` | `n` |
| `CONFIG_MODULE_SCMVERSION` | `y` | `<absent>` |
| `CONFIG_NETFILTER_XT_MATCH_RECENT` | `n` | `y` |
| `CONFIG_NETFILTER_XT_TARGET_HL` | `n` | `y` |
| `CONFIG_NETFILTER_XT_TARGET_LOG` | `n` | `y` |
| `CONFIG_NET_SCH_CAKE` | `n` | `y` |
| `CONFIG_NET_SCH_DEFAULT` | `n` | `y` |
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
| Config | Stock WildKernels OP10pro A16 | WildCustom-v2 5.10.236 |
|---|---|---|
| `CONFIG_DEBLOAT_VENDOR_MODULES` | `"kernelsu,oplus_security_guard,oplus_qr_scan,oplus_score,oplus_vip_task,oplus_dns_cache,oplus_network_linkpower_module,oplus_data_module,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug,oplus_network_tuning,oplus_networks_tuning"` | `"kernelsu,oplus_security_guard,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,oplus_network_tuning,oplus_networks_tuning,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug"` |
| `CONFIG_HZ` | `250` | `100` |
| `CONFIG_HZ_100` | `n` | `y` |
| `CONFIG_HZ_250` | `y` | `n` |
| `CONFIG_IP6_NF_NAT` | `n` | `y` |
| `CONFIG_LOCALVERSION` | `"-android12-OP-WILD"` | `"-android12-WildCustom-v2"` |
| `CONFIG_MQ_IOSCHED_SSG` | `<absent>` | `y` |
| `CONFIG_MQ_IOSCHED_SSG_CGROUP` | `<absent>` | `y` |
| `CONFIG_TCP_CONG_ADVANCED` | `n` | `y` |
| `CONFIG_WQ_POWER_EFFICIENT_DEFAULT` | `n` | `y` |
