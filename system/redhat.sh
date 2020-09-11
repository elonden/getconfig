#!/bin/bash -
#===============================================================================
#
#          FILE: redhat.sh
#
#         USAGE: sourced by system.sh
#
#   DESCRIPTION: Collecting RHEL specific information
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 10/03/20 12:04
#      REVISION: 001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=$TEMPDIR/system
OFILE=${ODIR}/sysinfo.txt
if [[ ! -d ${ODIR} ]]; then
    mkdir ${ODIR}
fi

# errorlevel category. This is used by the errorlvl.sh functions
errcat=00

# Redhat version
if [[ -f /etc/redhat-release ]]; then
    echo "Redhat Release"       >> $OFILE
    cat /etc/redhat-release     >> $OFILE
fi



