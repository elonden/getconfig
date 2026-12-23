#!/bin/bash -
#===============================================================================
#
#          FILE: DISKinfo.sh
#
#         USAGE: sourced by getconfig.sh
#
#   DESCRIPTION: Collecting raw DISK information.
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 08/04/20 16:09
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=${TEMPDIR}/storage
OFILE=${ODIR}/disks.txt
if [[ ! -d ${ODIR} ]]; then
    mkdir ${ODIR}
fi

declare -a DISKS
declare -a DEVS
DISKS=$( ls /dev/sd* )
DEVS=$(ls /sys/class/block/ )

# errorlevel category. This is used by the errorlvl.sh functions
ERRCAT=02

# When sg3utils package is installed use that on RH system
sgcollection () {
for DISK in ${DISKS[@]}; do 
    echo -e "################################################"                              >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    printf "Disk : %s" ${DISK}                                                              >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    echo -e "\n\n ##  sq_inq -i -v  ############################################## \n\n"    >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    sg_inq -i -v ${DISK}                                                                    >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    echo -e "\n\n ##  sg_vpd -a -l  ############################################## \n\n"    >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    sg_vpd -a -l -v ${DISK}                                                                 >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
    echo "################################################"                                 >> ${ODIR}/${DISK#\/dev\/}.txt 2>&1
done
}

blockinv () {
for DEV in ${DEVS[@]}; do
    pushd /sys/class/block/${DEV} || return                                                    2>/dev/null
    for i in $(find . -maxdepth 2 -type f) ; do                                              2>/dev/null
        printf "%-40s :  " "$(basename ${i})"                                                 >> "${ODIR}"/"${DEV}".txt 2>&1
        cat "${i}"                                                                            >> "${ODIR}"/"${DEV}".txt 2>&1
    done
    popd || return                                                                            2>/dev/null
    done
}


# When sysstat is installed collect some DISK statistics
iostats () {
    echo "################################################"                              >> ${ODIR}/iostat.txt 2>&1
    echo "iostat -d -x 5 5 "                                                             >> ${ODIR}/iostat.txt 2>&1
    iostat -d -x 5 5                                                                     >> ${ODIR}/iostat.txt 2>&1
    echo "################################################"                              >> ${ODIR}/iostat.txt 2>&1

    echo "################################################"                              >> ${ODIR}/sar.txt 2>&1
    echo "sar -b -d 5 5 "                                                                >> ${ODIR}/sar.txt 2>&1
    sar -b -d 5 5                                                                        >> ${ODIR}/sar.txt 2>&1
    echo "################################################"                              >> ${ODIR}/sar.txt 2>&1
}

########################################################
# lsblk output
echo -e "#### lsblk -m -t -f    #######################"                                  >> ${OFILE} 2>&1
lsblk -m -t -f                                                                            >> ${OFILE} 2>&1

# lsscsi output in a few formats going to the same file
echo -e "#### lsscsi -p -P -x -s #######################"                                 >> ${OFILE} 2>&1
lsscsi -p -P -x -s                                                                        >> ${OFILE} 2>&1
echo -e "\n\n\n #### lsscsi -l          #######################"                          >> ${OFILE} 2>&1
lsscsi -l                                                                                 >> ${OFILE} 2>&1

# Multipath output (if applicable) per raw device
for DISK in ${DISKS[@]}; do
  multipath -ll  ${DISK}                                                                  >> ${ODIR}"/"${DISK#\/dev\/}.mpath.txt 2>&1
done

# Multipath configuration that is active
if [[ -f /usr/sbin/mpathconf ]]; then
    mpathconf                                                                             >> ${ODIR}"/"mpathconfig.txt 2>&1
    multipathd show config                                                                >> ${ODIR}"/"mpathconfig.txt 2>&1
fi


########################################################
# Device Mapper configuration
pvdisplay                                                                                 >> ${ODIR}"/"pvdisplay.txt 2>&1
vgdisplay                                                                                 >> ${ODIR}"/"vgdisplay.txt 2>&1
lvdisplay                                                                                 >> ${ODIR}"/"lvdisplay.txt 2>&1


########################################################
## Execute functions

if [[ "${PACKS[@]}" =~ sg3_utils && (( "${ID}" == centos || "${ID}" == fedora || "${ID}" == opensuse-tumbleweed || "${ID}" == rhel )) ]]; then
    sgcollection
fi

if [[ "${PACKS[@]}" =~ sysstat ]]; then
    iostats
fi




#blockinv


# Additional commands to be implemented
# blockdev --help
#
#Usage:
# blockdev [-v|-q] commands devices
# blockdev --report [devices]
# blockdev -h|-V
#
#Call block device ioctls from the command line.
#
#Options:
# -q             quiet mode
# -v             verbose mode
#     --report   print report for specified (or all) devices
#
# -h, --help     display this help
# -V, --version  display version
#
#Available commands:
# --getsz                   get size in 512-byte sectors
# --setro                   set read-only
# --setrw                   set read-write
# --getro                   get read-only
# --getdiscardzeroes        get discard zeroes support status
# --getss                   get logical block (sector) size
# --getpbsz                 get physical block (sector) size
# --getiomin                get minimum I/O size
# --getioopt                get optimal I/O size
# --getalignoff             get alignment offset in bytes
# --getmaxsect              get max sectors per request
# --getbsz                  get blocksize
# --setbsz <bytes>          set blocksize on file descriptor opening the block device
# --getsize                 get 32-bit sector count (deprecated, use --getsz)
# --getsize64               get size in bytes
# --setra <sectors>         set readahead
# --getra                   get readahead
# --setfra <sectors>        set filesystem readahead
# --getfra                  get filesystem readahead
# --flushbufs               flush buffers
# --rereadpt                reread partition table


#cpupower --help
#Usage:	cpupower [-d|--debug] [-c|--cpu cpulist ] <command> [<args>]
#Supported commands are:
#	frequency-info
#	frequency-set
#	idle-info
#	idle-set
#	set
#	info
#	monitor
#	help
#
#Not all commands can make use of the -c cpulist option.
#
#Use 'cpupower help <command>' for getting help for above commands.

