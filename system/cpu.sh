#!/bin/bash -
#===============================================================================
#
#          FILE: cpu.sh
#
#         USAGE: Sourced by getconfig.sh
#
#   DESCRIPTION: Collecting CPU information
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 09/03/20 13:29
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=${TEMPDIR}/cpu
OFILE="${ODIR}"/cpuinfo.txt
if [[ ! -d "${ODIR}" ]]; then
    mkdir "${ODIR}"
fi

echo "cat /proc/cpuinfo" > "${ODIR}"/cpuinfo
cat /proc/cpuinfo >> "${ODIR}"/cpuinfo

echo "cat /proc/interrupts" > "${ODIR}"/interrupts
cat /proc/interrupts >> "${ODIR}"/interrupts

echo "cat /proc/softirqs" > "${ODIR}"/softirqs
cat /proc/softirqs >> "${ODIR}"/softirqs

echo "top -w 100 -n 5 -b" > "${ODIR}"/top
top -w 100 -n 5 -b >> "${ODIR}"/top

echo "top -w 100 -n 5 -b -i " > "${ODIR}"/topidle
top -w 100 -n 5 -b -i >> "${ODIR}"/topidle



