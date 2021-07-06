#!/bin/bash -
#===============================================================================
#
#          FILE: memory.sh
#
#         USAGE: ./memory.sh
#
#   DESCRIPTION: Collect memory information
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 09/03/20 13:18
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=$TEMPDIR/system
OFILE="${ODIR}"/memory.txt
if [[ ! -d "${ODIR}" ]]; then
    mkdir "${ODIR}"
fi

#############################################################################
### Memory info

proc() {
    echo "cat /proc/${1}" > "${ODIR}"/"${1}"
    cat /proc/"${1}" >> "${ODIR}"/"${1}"
    }


for i in meminfo vmstat slabinfo swaps; do
    proc $i
done


echo "free -th" > "${ODIR}"/free
free -th >> "${ODIR}"/free

if [[ -f /usr/bin/numactl ]]; then 
    numactl -s >> "${ODIR}"/numactl.txt
fi
