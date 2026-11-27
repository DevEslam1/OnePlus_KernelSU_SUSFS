#!/usr/bin/env bash
set -euo pipefail

BASE=/run/media/eslam/linux/rom/kernels/wild-510
TOOLS="$BASE/tools"
SRC="$BASE/src"
KERNEL_PLATFORM_FOLDER="$SRC/kernel_platform"
COMMON_KERNEL_FOLDER="$KERNEL_PLATFORM_FOLDER/common"
CLANG_BIN="$KERNEL_PLATFORM_FOLDER/prebuilts-master/clang/host/linux-x86/clang-r416183c/bin"
KBT_BIN="$KERNEL_PLATFORM_FOLDER/prebuilts/kernel-build-tools/linux-x86/bin"

export PATH="$CLANG_BIN:$KBT_BIN:$TOOLS/sysroot/usr/bin:$PATH"
export LD_LIBRARY_PATH="$TOOLS/sysroot/usr/lib/x86_64-linux-gnu:$TOOLS/sysroot/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}"
export GIT_EXEC_PATH="$TOOLS/sysroot/usr/lib/git-core"
export GIT_TEMPLATE_DIR="$TOOLS/sysroot/usr/share/git-core/templates"
export PKG_CONFIG_PATH="$TOOLS/sysroot/usr/lib/x86_64-linux-gnu/pkgconfig"
export BISON_PKGDATADIR="$TOOLS/sysroot/usr/share/bison"
export M4="$TOOLS/sysroot/usr/bin/m4"
export PYTHONWARNINGS="ignore:invalid escape sequence"

echo "=== Compiler Check ==="
which clang make flex bison pahole git
clang --version | head -n 2

cd "$COMMON_KERNEL_FOLDER"
: > "$COMMON_KERNEL_FOLDER/.scmversion"

WORKSPACE="$BASE"
MAP="-fdebug-prefix-map=${WORKSPACE}=."
MPMAP="-fmacro-prefix-map=${WORKSPACE}=."
FPMAP="-ffile-prefix-map=${WORKSPACE}=."

export KCFLAGS="$MAP $MPMAP $FPMAP -no-canonical-prefixes -fdiagnostics-color=never -Qunused-arguments -Wno-unused-command-line-argument -D__ANDROID_COMMON_KERNEL__ -Wno-error -pipe -O2"
export KCPPFLAGS="$MAP $MPMAP $FPMAP -DCONFIG_OPTIMIZE_INLINING"

export LLVM=1 LLVM_IAS=1
export ARCH=arm64 SUBARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export PAHOLE="$KBT_BIN/pahole"
export LD=ld.lld HOSTLD=ld.lld AR=llvm-ar NM=llvm-nm
export OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip
export CC=clang CXX=clang++
export HOSTCC=clang HOSTCXX=clang++

# Host compilation/linking flags using portable sysroot (zero host package installs)
GCC_DIR=$(ls -d "$TOOLS/sysroot/usr/lib/gcc/x86_64-linux-gnu/"* | sort -V | tail -n1)
export HOSTCFLAGS="-I$TOOLS/sysroot/usr/include -I$TOOLS/sysroot/usr/include/x86_64-linux-gnu"
export HOSTLDFLAGS="-L$TOOLS/sysroot/usr/lib/x86_64-linux-gnu -L$GCC_DIR -B$GCC_DIR -Wl,-rpath,$TOOLS/sysroot/usr/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu"
cat > "$BASE/hostcc-wrapper" <<EOF
#!/usr/bin/env bash
exec "$CLANG_BIN/clang" -Qunused-arguments --gcc-toolchain="$TOOLS/sysroot/usr" -I"$TOOLS/sysroot/usr/include" -I"$TOOLS/sysroot/usr/include/x86_64-linux-gnu" -L"$TOOLS/sysroot/usr/lib/x86_64-linux-gnu" -L"$GCC_DIR" -B"$GCC_DIR" -Wl,-rpath,/usr/lib/x86_64-linux-gnu "\$@"
EOF
chmod +x "$BASE/hostcc-wrapper"
export HOSTCC="$BASE/hostcc-wrapper"

cat > "$COMMON_KERNEL_FOLDER/ld-wrapper" <<EOF
#!/usr/bin/env bash
exec "$CLANG_BIN/ld.lld" "\$@" --thinlto-jobs=$(nproc --all)
EOF
chmod +x "$COMMON_KERNEL_FOLDER/ld-wrapper"

export KBUILD_BUILD_USER="OnePlus"
export KBUILD_BUILD_HOST="ubuntu-build"
export KBUILD_BUILD_VERSION=4
export KBUILD_BUILD_TIMESTAMP="$(date -u)"

OUT="$COMMON_KERNEL_FOLDER/out"
mkdir -p "$OUT"

echo "=== [1/4] Generating gki_defconfig (WildCustom-v3.1 Battery Saver Edition) ==="
make HOSTCC="$HOSTCC" LD="$COMMON_KERNEL_FOLDER/ld-wrapper" HOSTLD=ld.lld O="$OUT" gki_defconfig

scripts/config --file "$OUT/.config" --set-str LOCALVERSION "-android12-WildCustom-v3.1-Battery"
scripts/config --file "$OUT/.config" -d LOCALVERSION_AUTO || true
sed -i 's/scm_version="$(scm_version --short)"/scm_version=""/' scripts/setlocalversion

scripts/config --file "$OUT/.config" -e CC_OPTIMIZE_FOR_PERFORMANCE -d CC_OPTIMIZE_FOR_PERFORMANCE_O3
scripts/config --file "$OUT/.config" -e LTO_CLANG -d LTO_CLANG_NONE -e LTO_CLANG_THIN -d LTO_CLANG_FULL

# Enforce SukiSU-Nova + KPM + SUSFS v2.4.0 (no log) + NoMount + BBG
scripts/config --file "$OUT/.config" -e KSU -d KSU_DEBUG -e KSU_FEATURE_ADBROOT -e KPM
scripts/config --file "$OUT/.config" -e KSU_SUSFS -d KSU_SUSFS_ENABLE_LOG
scripts/config --file "$OUT/.config" -e NOMOUNT -e KEYS
scripts/config --file "$OUT/.config" -e BBG

# Enforce ColorOS 17 advantages + BBRv3 & FQ defaults
scripts/config --file "$OUT/.config" -e TCP_CONG_ADVANCED -e TCP_CONG_BBR -e TCP_CONG_BBR3 -d DEFAULT_CUBIC -e DEFAULT_BBR3 --set-str DEFAULT_TCP_CONG "bbr3"
scripts/config --file "$OUT/.config" -e NET_SCH_FQ -e NET_SCH_DEFAULT -d DEFAULT_PFIFO_FAST -e DEFAULT_FQ --set-str DEFAULT_NET_SCH "fq"
scripts/config --file "$OUT/.config" -e IP6_NF_NAT -e IP6_NF_TARGET_MASQUERADE
scripts/config --file "$OUT/.config" -e MQ_IOSCHED_SSG -e MQ_IOSCHED_SSG_CGROUP
scripts/config --file "$OUT/.config" -e WQ_POWER_EFFICIENT_DEFAULT
scripts/config --file "$OUT/.config" -e HZ_100 -d HZ_250
scripts/config --file "$OUT/.config" --set-str LSM "lockdown,yama,loadpin,safesetid,integrity,selinux,baseband_guard,smack,tomoyo,apparmor,bpf"

# KMI-safe, background-app-safe battery & deep-sleep optimizations
scripts/config --file "$OUT/.config" --set-val KFENCE_SAMPLE_INTERVAL 0
scripts/config --file "$OUT/.config" -e SUSPEND_SKIP_SYNC
scripts/config --file "$OUT/.config" --set-val DEFAULT_HUNG_TASK_TIMEOUT 0
scripts/config --file "$OUT/.config" -d WQ_WATCHDOG
scripts/config --file "$OUT/.config" -e PM_WAKELOCKS_GC
scripts/config --file "$OUT/.config" -d PCIEASPM_DEFAULT -e PCIEASPM_POWERSAVE -d PCIEASPM_POWER_SUPERSAVE -d PCIEASPM_PERFORMANCE
scripts/config --file "$OUT/.config" -d CPU_IDLE_GOV_MENU -e CPU_IDLE_GOV_TEO
scripts/config --file "$OUT/.config" --set-val CONSOLE_LOGLEVEL_DEFAULT 4

make HOSTCC="$HOSTCC" LD="$COMMON_KERNEL_FOLDER/ld-wrapper" HOSTLD=ld.lld O="$OUT" olddefconfig

echo "=== [2/4] Installing UAPI Headers for SukiSU Preinit Runner ==="
make HOSTCC="$HOSTCC" LD="$COMMON_KERNEL_FOLDER/ld-wrapper" HOSTLD=ld.lld O="$OUT" INSTALL_HDR_PATH="$OUT/usr" headers_install

echo "=== [3/4] Verifying Key .config Settings ==="
grep -E '^(# )?CONFIG_(KSU|KSU_DEBUG|KSU_FEATURE_ADBROOT|KPM|KSU_SUSFS|KSU_SUSFS_ENABLE_LOG|NOMOUNT|BBG|NTSYNC|TCP_CONG_BBR|TCP_CONG_BBR3|DEFAULT_BBR3|DEFAULT_TCP_CONG|NET_SCH_DEFAULT|DEFAULT_FQ|DEFAULT_NET_SCH|NET_SCH_CAKE|NET_SCH_PIE|TMPFS_XATTR|TMPFS_POSIX_ACL|IP_NF_TARGET_TTL|IP6_NF_TARGET_HL|IP6_NF_NAT|MQ_IOSCHED_SSG|MQ_IOSCHED_SSG_CGROUP|WQ_POWER_EFFICIENT_DEFAULT|HZ_100|HZ_250|HZ|LSM|LTO_CLANG_THIN|DEBLOAT_VENDOR_MODULES|LOCALVERSION|MODVERSIONS|MODULE_SIG|KALLSYMS|KALLSYMS_ALL|CFI_CLANG|KFENCE|KFENCE_SAMPLE_INTERVAL|SUSPEND_SKIP_SYNC|DETECT_HUNG_TASK|DEFAULT_HUNG_TASK_TIMEOUT|WQ_WATCHDOG|PM_WAKELOCKS_GC|PCIEASPM_DEFAULT|PCIEASPM_POWERSAVE|CPU_IDLE_GOV_MENU|CPU_IDLE_GOV_TEO|CONSOLE_LOGLEVEL_DEFAULT)(=| is not set)' "$OUT/.config"

echo "=== [4/4] Building Kernel Image (12 cores, ThinLTO) ==="
BUILD_START=$(date +%s)
make HOSTCC="$HOSTCC" LD="$COMMON_KERNEL_FOLDER/ld-wrapper" HOSTLD=ld.lld -j"$(nproc --all)" O="$OUT" KCFLAGS="$KCFLAGS" KCPPFLAGS="$KCPPFLAGS" Image 2>&1 | tee "$BASE/build_battery.log"
BUILD_END=$(date +%s)
echo "=== BUILD COMPLETED IN $((BUILD_END - BUILD_START))s ==="
ls -lh "$OUT/arch/arm64/boot/Image"
file "$OUT/arch/arm64/boot/Image"
strings "$OUT/arch/arm64/boot/Image" | grep -E 'Linux version 5\.10\.' | tail -n 3
