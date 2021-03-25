#!/bin/bash -
#===============================================================================
#
#          FILE: system.sh
#
#         USAGE: Sourced by getconfig
#
#   DESCRIPTION: Will collect generic system information not distro specific
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION:
#       CREATED: 10/03/20 12:10
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=${TEMPDIR}/system
OFILE=${ODIR}/sysinfo.txt
if [[ ! -d ${ODIR} ]]; then
    mkdir ${ODIR}
fi

# errorlevel category. This is used by the errorlvl.sh functions
ERRCAT=00

## Hostname (variable already set in getconfig.sh)
printf "Hostname                 : %30s \n" ${HNAME} >> ${OFILE}

## Kernel version
KVERSION=$(uname -r)
printf "Kernel version           : %30s \n" ${KVERSION}  >> ${OFILE}

## Architecture
CPUARCH=$(uname -m)
printf "CPU Architecture         : %30s \n" ${CPUARCH}  >> ${OFILE}

############################################################
# Checking Distro release.
if [[ -f /etc/os-release  ]]; then
    cat /etc/os-release                     >> ${OFILE}
fi

# Sourcing OS specific script. Add scripts per OS if required. The ID variable is sources by getconfig.sh out of "/etc/os-release"
case ${ID} in
    redhat)
    . ./redhat.sh
    ;;
    sles)
    . ./suse.sh
    ;;
esac

############################################################
# grabbing logs
if [[ -f /var/log/messages ]]; then
    cp /var/log/messages ${ODIR} 2>${GCERRLOG}
## include archived messages log in tar
tar -cvz -f ${ODIR}/messages.tar.gz /var/log/messages* >/dev/null 2>&1

fi

############################################################
# Loaded modules
if [[ ! -d ${ODIR}/modules ]]; then
    mkdir ${ODIR}/modules || err 00_01_02
    lsmod  > ${ODIR}/lsmod.txt
fi
for I in $(lsmod | grep -v "Module" | cut -f1 -d" ") ; do
    modinfo $I > ${ODIR}/modules/$I.txt 2>&1 || err 00_02_02
done

###########################################################
# sysctl
sysctl -a > ${ODIR}/sysctl.txt 2>&1 || err 00_02_02

###########################################################
# lsof
lsof -b > ${ODIR}/lsof.txt 2>&1 || err 00_02_02

###########################################################
# Copy the /etc/ directory
if [[ ! -d ${ODIR}/etc ]]; then
    mkdir ${ODIR}/etc
    cp -rp /etc/* ${ODIR}/etc >/dev/null 2>&1
fi

###########################################################
#  dmesg out
dmesg     > ${ODIR}/dmesg.txt 2>&1 || err 00_02_02

###########################################################
# dmi decode
dmidecode >> ${ODIR}/dmidecode.txt 2>&1 || err 00_02_02

###########################################################
# PCI info
lspci -v >> ${ODIR}/lspci.txt 2>&1 || err 00_02_02

###########################################################
# USB info
lsusb -vv >> ${ODIR}/lsusb.txt 2>&1 || err 00_02_02

###########################################################
# NUMA
numactl -a -s >> ${ODIR}/numa.txt 2>&1 || err 00_02_02
echo -e "\n\n ##############################################" >> ${ODIR}/numa.txt
numastat -z >> ${ODIR}/numa.txt 2>&1 || err 00_02_02
echo -e "\n\n ##############################################" >> ${ODIR}/numa.txt
numastat -n -z >> ${ODIR}/numa.txt 2>&1 || err 00_02_02
echo -e "\n\n ##############################################" >> ${ODIR}/numa.txt
numastat -m -z >> ${ODIR}/numa.txt 2>&1 || err 00_02_02

# Installed packages
if [[ ! -d ${ODIR}/rpm ]]; then
    mkdir ${ODIR}/rpm
fi

for PACK in ${PACKS[@]} ; do
    echo ${PACK}                            >> ${ODIR}/rpm.txt
    rpm -qi ${PACK}                         >> ${ODIR}/rpm/${PACK}.txt
done
