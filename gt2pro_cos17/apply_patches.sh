#!/usr/bin/env bash
set -euo pipefail

BASE=/run/media/eslam/linux/rom/kernels/wild-510
TOOLS="$BASE/tools"
SRC="$BASE/src"

export PATH="$TOOLS/sysroot/usr/bin:$SRC/kernel_platform/prebuilts/kernel-build-tools/linux-x86/bin:$PATH"
export LD_LIBRARY_PATH="$TOOLS/sysroot/usr/lib/x86_64-linux-gnu:$TOOLS/sysroot/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}"
export GIT_EXEC_PATH="$TOOLS/sysroot/usr/lib/git-core"
export GIT_TEMPLATE_DIR="$TOOLS/sysroot/usr/share/git-core/templates"

KERNEL_PLATFORM_FOLDER="$SRC/kernel_platform"
COMMON_KERNEL_FOLDER="$KERNEL_PLATFORM_FOLDER/common"
KERNEL_PATCHES_FOLDER="$SRC/kernel_patches"
SUSFS_FOLDER="$SRC/susfs4ksu"
WILD_REPO="$SRC/wildkernels"
SSG_REF="$SRC/ssg_ref"
KSUN_FOLDER="$KERNEL_PLATFORM_FOLDER/KernelSU-Next"

OP_MODEL="OP10pro"
OP_SOC="waipio"
OP_BRANCH="wild/sm8450"
OP_OS_VERSION="A16"
ANDROID_VER="android12"
KERNEL_VER="5.10"
TKERNEL_VER="5.10.236"
KERNEL_FULL_VER="android12-5.10.236"
SUSFS_KERNEL_BRANCH="gki-android12-5.10"

# Backup original gki_defconfig
if [ ! -f "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig.orig" ]; then
  cp "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig.orig"
fi

echo "=== [1/11] Clean Up ABI Protected Exports ==="
cd "$KERNEL_PLATFORM_FOLDER"
rm -f common/android/abi_gki_protected_exports_* || true
sed -i 's/protected_modules = \[.*\]/protected_modules = []/' common/modules.bzl || true

echo "=== [2/11] Add KernelSU-Next (v3.4.2) ==="
cd "$KERNEL_PLATFORM_FOLDER"
if [ ! -d "$KSUN_FOLDER" ]; then
  curl --fail --location --proto '=https' -LSs "https://raw.githubusercontent.com/KernelSU-Next/KernelSU-Next/next/kernel/setup.sh" | bash -s "v3.4.2"
fi
cd "$KSUN_FOLDER/kernel"
COMMITS_COUNT=$(git rev-list --count HEAD)
if [ "$COMMITS_COUNT" -lt 2684 ]; then
  BASE_VERSION=10200
else
  BASE_VERSION=30000
fi
KSU_VERSION=$((COMMITS_COUNT + BASE_VERSION))
sed -i "s/DKSU_VERSION=11998/DKSU_VERSION=${KSU_VERSION}/" Makefile
if [ -f ksu.c ]; then
  sed -i 's/#if defined(CONFIG_STACKPROTECTOR) && (defined(CONFIG_ARM64) && !defined(CONFIG_STACKPROTECTOR_PER_TASK))/#if 0/' ksu.c
fi
cd "$KSUN_FOLDER"
KSU_COMMIT_SHA=$(git rev-parse HEAD)
echo "KSU_VERSION=$KSU_VERSION KSU_COMMIT_SHA=$KSU_COMMIT_SHA"
cat > "$BASE/build_meta.env" <<EOF
KSU_VERSION=$KSU_VERSION
KSU_COMMIT_SHA=$KSU_COMMIT_SHA
EOF

cat >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" <<EOF
CONFIG_KSU=y
CONFIG_KSU_KPROBES_HOOK=n
EOF

echo "=== [3/11] Apply SUSFS v2.4.0 Patches ==="
cd "$KERNEL_PLATFORM_FOLDER"
cp "$SUSFS_FOLDER/kernel_patches/fs/"* "$COMMON_KERNEL_FOLDER/fs/"
cp "$SUSFS_FOLDER/kernel_patches/include/linux/"* "$COMMON_KERNEL_FOLDER/include/linux/"
SUSVER=$(grep '#define SUSFS_VERSION' "$COMMON_KERNEL_FOLDER/include/linux/susfs.h" | awk -F'"' '{print $2}')
echo "SUSVER=$SUSVER" >> "$BASE/build_meta.env"
echo "SUSFS Version: $SUSVER"

cd "$KSUN_FOLDER"
patch -p1 --forward < "$SUSFS_FOLDER/kernel_patches/KernelSU/10_enable_susfs_for_ksu.patch" || true
for rej in $(find ./kernel -maxdepth 2 -name "*.rej"); do
  file=$(basename "$rej" .rej)
  echo "Patching KSUN file: $file with fix_$file.patch"
  patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/next/susfs_fix_patches/$SUSVER/fix_$file.patch"
  rm -f "$rej"
done
echo "Patching Hook Mode & KSU_TOOLKIT"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/next/susfs_fix_patches/$SUSVER/overwrite_hook_mode.patch"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/next/susfs_fix_patches/$SUSVER/ksu_toolkit.patch"

cd "$COMMON_KERNEL_FOLDER"
COMPAT_PY="$WILD_REPO/scripts/kernel_fix_patches/apply_kernel_compat.py"
COMPAT_STATE="$BASE/susfs-compat-state-android12-5.10.json"
MAIN_PATCH="$SUSFS_FOLDER/kernel_patches/50_add_susfs_in_${SUSFS_KERNEL_BRANCH}.patch"

python3 "$COMPAT_PY" --stage 1 --root "$COMMON_KERNEL_FOLDER" --kmi "android12-5.10" --sublevel "236" --soc "$OP_SOC" --state "$COMPAT_STATE"
find . -name "*.rej" -o -name "*.orig" -delete
patch --forward --batch --no-backup-if-mismatch -p1 < "$MAIN_PATCH"
python3 "$COMPAT_PY" --stage 2 --root "$COMMON_KERNEL_FOLDER" --kmi "android12-5.10" --sublevel "236" --soc "$OP_SOC" --state "$COMPAT_STATE"

cat >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" <<EOF
CONFIG_KSU_SUSFS=y
CONFIG_KSU_SUSFS_HAS_MAGIC_MOUNT=y
CONFIG_KSU_SUSFS_SUS_PATH=y
CONFIG_KSU_SUSFS_SUS_MOUNT=y
CONFIG_KSU_SUSFS_AUTO_ADD_SUS_KSU_DEFAULT_MOUNT=y
CONFIG_KSU_SUSFS_AUTO_ADD_SUS_BIND_MOUNT=y
CONFIG_KSU_SUSFS_SUS_KSTAT=y
CONFIG_KSU_SUSFS_SUS_OVERLAYFS=n
CONFIG_KSU_SUSFS_TRY_UMOUNT=y
CONFIG_KSU_SUSFS_AUTO_ADD_TRY_UMOUNT_FOR_BIND_MOUNT=y
CONFIG_KSU_SUSFS_SPOOF_UNAME=y
CONFIG_KSU_SUSFS_ENABLE_LOG=n
CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS=y
CONFIG_KSU_SUSFS_SPOOF_CMDLINE_OR_BOOTCONFIG=y
CONFIG_KSU_SUSFS_OPEN_REDIRECT=y
CONFIG_KSU_SUSFS_SUS_MAP=y
CONFIG_KSU_SUSFS_SUS_SU=n
EOF

echo "=== [4/11] Add Baseband-guard (BBG) + preserve landlock in LSM ==="
cd "$KERNEL_PLATFORM_FOLDER"
wget -qO- https://github.com/vc-teahouse/Baseband-guard/raw/main/setup.sh | bash -s main
echo "CONFIG_BBG=y" >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig"
sed -i '/^config LSM$/,/^help$/{ /^[[:space:]]*default/ { /baseband_guard/! s/selinux/selinux,baseband_guard/ } }' "$COMMON_KERNEL_FOLDER/security/Kconfig"
# Preserve landlock in CONFIG_LSM default as well
sed -i '/^config LSM$/,/^help$/{ /^[[:space:]]*default/ { /landlock/! s/"lockdown/"landlock,lockdown/ } }' "$COMMON_KERNEL_FOLDER/security/Kconfig"

echo "=== [5/11] Apply Other Patches (ptrace, module_overlay) ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 -F 3 --forward < "$KERNEL_PATCHES_FOLDER/gki_ptrace.patch"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/oneplus/module_overlay/0001-module-Add-module-intercept-and-overlay-mechanism-android12-5.10.patch"
if [ -d "$COMMON_KERNEL_FOLDER/kernel/module/module_overlay/" ]; then
  chmod +x ./kernel/module/module_overlay/convert_overlay.sh
elif [ -d "$COMMON_KERNEL_FOLDER/kernel/module_overlay/" ]; then
  chmod +x ./kernel/module_overlay/convert_overlay.sh
fi

echo "=== [6/11] Apply Optimisation Patches ==="
cd "$COMMON_KERNEL_FOLDER"
for p in \
  optimized_mem_operations.patch \
  file_struct_8bytes_align.patch \
  reduce_cache_pressure.patch \
  mem_opt_prefetch.patch \
  minimise_wakeup_time.patch \
  int_sqrt.patch \
  reduce_gc_thread_sleep_time.patch \
  f2fs_reduce_congestion.patch \
  reduce_freeze_timeout.patch \
  clear_page_16bytes_align.patch \
  add_limitation_scaling_min_freq.patch \
  re_write_limitation_scaling_min_freq.patch \
  adjust_cpu_scan_order.patch \
  avoid_extra_s2idle_wake_attempts.patch \
  disable_cache_hot_buddy.patch \
  f2fs_enlarge_min_fsync_blocks.patch \
  increase_ext4_default_commit_age.patch \
  increase_sk_mem_packets.patch \
  reduce_pci_pme_wakeups.patch \
  silence_irq_cpu_logspam.patch \
  silence_system_logspam.patch \
  use_unlikely_wrap_cpufreq.patch; do
  echo "  -> $p"
  patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/$p"
done

echo "=== [7/11] Apply NTSync Patch ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/ntsync/ntsync_compat_android12-5.10.patch"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/ntsync/ntsync_base.patch"
echo "CONFIG_NTSYNC=y" >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig"

echo "=== [8/11] Apply Unicode Fix Patch ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/unicode_bypass_fix_6.1-.patch"

echo "=== [9/11] Apply BBRv3 & Network / Tmpfs / TTL / IP_SET Configs ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/bbrv3/0001-net-tcp-backport-BBRv3-to-android12-5.10.patch"
if ! grep -qF 'int proc_dou8vec_minmax(' ./include/linux/sysctl.h; then
  patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/bbrv3/sysctl_add_proc_dou8vec_minmax.patch"
  patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/bbrv3/sysctl_fix_data-races_in_proc_dou8vec_minmax.patch"
fi

cat >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" <<EOF
CONFIG_TMPFS_XATTR=y
CONFIG_TMPFS_POSIX_ACL=y
CONFIG_TCP_CONG_ADVANCED=y
CONFIG_TCP_CONG_BBR=y
CONFIG_TCP_CONG_BBR3=y
# CONFIG_DEFAULT_CUBIC is not set
CONFIG_DEFAULT_BBR3=y
CONFIG_DEFAULT_TCP_CONG="bbr3"
CONFIG_NET_SCH_FQ=y
CONFIG_NET_SCH_DEFAULT=y
CONFIG_DEFAULT_FQ=y
CONFIG_DEFAULT_NET_SCH="fq"
CONFIG_NET_SCH_FQ_CODEL=y
CONFIG_NET_SCH_CAKE=y
CONFIG_NET_SCH_PIE=y
CONFIG_NET_SCH_FQ_PIE=y
CONFIG_IP_NF_TARGET_TTL=y
CONFIG_IP6_NF_TARGET_HL=y
CONFIG_IP6_NF_MATCH_HL=y
CONFIG_BPF_STREAM_PARSER=y
CONFIG_IP_SET=y
CONFIG_IP_SET_MAX=65534
CONFIG_IP_SET_BITMAP_IP=y
CONFIG_IP_SET_BITMAP_IPMAC=y
CONFIG_IP_SET_BITMAP_PORT=y
CONFIG_IP_SET_HASH_IP=y
CONFIG_IP_SET_HASH_IPMARK=y
CONFIG_IP_SET_HASH_IPPORT=y
CONFIG_IP_SET_HASH_IPPORTIP=y
CONFIG_IP_SET_HASH_IPPORTNET=y
CONFIG_IP_SET_HASH_IPMAC=y
CONFIG_IP_SET_HASH_MAC=y
CONFIG_IP_SET_HASH_NETPORTNET=y
CONFIG_IP_SET_HASH_NET=y
CONFIG_IP_SET_HASH_NETNET=y
CONFIG_IP_SET_HASH_NETPORT=y
CONFIG_IP_SET_HASH_NETIFACE=y
CONFIG_IP_SET_LIST_SET=y
CONFIG_NETFILTER_XT_MATCH_ADDRTYPE=y
CONFIG_NETFILTER_XT_SET=y
CONFIG_IP6_NF_NAT=y
CONFIG_IP6_NF_TARGET_MASQUERADE=y
EOF

echo "=== [10/11] Apply Droidspaces & Conditional Vendor Module Blacklist ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/droidspaces/fix_sysvipc_kabi_bypass_a16-6.12_below.patch"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/droidspaces/fix_abi_padding_for_posix_mqueue.patch"
patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/droidspaces/0001-Return-ghost-task-if-task-is-null-and-is-requested-b.patch"

patch -p1 --forward < "$KERNEL_PATCHES_FOLDER/common/vendor_modules/0001-Support-conditional-vendor-modules-blacklisting-5.15-and-below.patch"

# ColorOS 17-safe vendor module blacklist:
# Blocks conflicting kernelsu LKM, Oplus security/guard telemetry, BBR-conflicting oplus_network(s)_tuning, and QCOM debug/coresight/stm bloat.
# Intentionally KEEPS ColorOS 17 functional modules: oplus_vip_task, oplus_data_module, oplus_network_linkpower_module, oplus_score, oplus_qr_scan.
DEBLOAT_LIST="kernelsu,oplus_security_guard,oplus_secure_harden,oplus_security_keventupload,oplus_secure_guard_new,oplus_secure_guard,oplus_network_tuning,oplus_networks_tuning,coresight_tpda,coresight_tgu,coresight_trace_noc,coresight_cti,coresight_qmi,coresight_dummy,coresight_remote_etm,coresight_tpdm,coresight_uetm,coresight_stm,coresight_tmc_sec,f_fs_ipc_log,qcom_iommu_debug,qti_battery_debug,rdbg,stm_heartbeat,stm_p_ost,stm_core,stm_ftrace,stm_console,spmi_pmic_arb_debug"

cat >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" <<EOF
CONFIG_SYSVIPC=y
CONFIG_DEVTMPFS=y
CONFIG_PID_NS=y
CONFIG_POSIX_MQUEUE=y
CONFIG_NETFILTER_XT_TARGET_REJECT=y
CONFIG_NETFILTER_XT_TARGET_LOG=y
CONFIG_NETFILTER_XT_MATCH_RECENT=y
CONFIG_USER_NS=y
CONFIG_MACVLAN=y
CONFIG_DEBLOAT_VENDOR_MODULES="${DEBLOAT_LIST}"
EOF

echo "=== [11/11] Apply Samsung SSG I/O Scheduler & Preserve ColorOS 17 Port Advantages ==="
cd "$COMMON_KERNEL_FOLDER"
patch -p1 --forward < "$SSG_REF/ssg.patch"

cat >> "$COMMON_KERNEL_FOLDER/arch/arm64/configs/gki_defconfig" <<EOF
CONFIG_MQ_IOSCHED_SSG=y
CONFIG_MQ_IOSCHED_SSG_CGROUP=y
CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y
CONFIG_HZ_100=y
# CONFIG_HZ_250 is not set
CONFIG_LSM="landlock,lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"
CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y
CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE_O3=n
CONFIG_OPTIMIZE_INLINING=y
CONFIG_FRAME_WARN=0
CONFIG_TRACEPOINTS=y
EOF

echo "=== ALL PATCHES APPLIED SUCCESSFULLY ==="
