### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=WildCustom v3.1 5.10.236 (SukiSU-Nova + KPM + SuSFS v2.4.0 + NoMount) for Realme GT 2 Pro
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
do.check_boot_version=0
device.name1=RED8ACL1
device.name2=RMX3301
device.name3=RMX3300
device.name4=ferrarri
device.name5=ferrari
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
keycheck.timeout=10
'; } # end properties


### AnyKernel install
## boot shell variables
block=boot
is_slot_device=auto
ramdisk_compression=auto
patch_vbmeta_flag=auto
no_magisk_check=1

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh

# boot install
split_boot

# Verify target boot slot carries a 5.10 GKI kernel (protects against flashing over 6.6 test setups)
if [ -f "$SPLITIMG/kernel" ]; then
    slot_kver=$(strings "$SPLITIMG/kernel" 2>/dev/null | grep -m1 -oE 'Linux version [0-9]+\.[0-9]+' | awk '{print $3}')
    if [ -n "$slot_kver" ] && [ "$slot_kver" != "5.10" ]; then
        abort "  -> Target boot slot has Linux $slot_kver (expected 5.10). Aborting!"
    fi
fi

if [ -f "$SPLITIMG/ramdisk.cpio" ]; then
    unpack_ramdisk
    if [ -f "$RAMDISK/init.real" ]; then
        ui_print "  -> Restoring clean stock init in ramdisk..."
        mv -f "$RAMDISK/init.real" "$RAMDISK/init"
        chmod 0750 "$RAMDISK/init"
    fi
    rm -f "$RAMDISK/kernelsu.ko"
    write_boot
else
    flash_boot
fi

ui_print " "
ui_print "WildKernels Telegram Channel:"
ui_print "https://t.me/WildKernelsTG"
ui_print " "
ui_print "WildKernels Website:"
ui_print "https://wildkernels.dev"
ui_print " "
ui_print "GKI_KernelSU_SUSFS GitHub Repository:"
ui_print "https://github.com/WildKernels/GKI_KernelSU_SUSFS"
ui_print "GKI kernels with KernelSU and SUSFS."
ui_print " "
ui_print "OnePlus_KernelSU_SUSFS GitHub Repository:"
ui_print "https://github.com/WildKernels/OnePlus_KernelSU_SUSFS"
ui_print "OnePlus kernels with KernelSU and SUSFS."
ui_print " "
ui_print "Samsung_KernelSU_SUSFS GitHub Repository:"
ui_print "https://github.com/WildKernels/Samsung_KernelSU_SUSFS"
ui_print "Samsung kernels with KernelSU and SUSFS."
ui_print " "
ui_print "If you have any questions or need support, feel free to join our Telegram channel!" 
ui_print " "
ui_print "Thank you for using Wild Kernels! - TheWildJames"
ui_print " "