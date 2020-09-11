#!/bin/bash -
#===============================================================================
#
#          FILE: suse.sh
#
#         USAGE: sourced by system.sh
#
#   DESCRIPTION: Collecting SUSE Linux specific information.
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 10/03/20 11:59
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via system.sh, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

OFILE=${ODIR}/suse.txt
if [[ ! -d ${ODIR} ]]; then
    mkdir ${ODIR}
fi

# errorlevel category. This is used by the errorlvl.sh functions
errcat=00
