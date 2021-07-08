#!/bin/bash -
#===============================================================================
#
#          FILE: post.sh
#
#         USAGE: sourced by getconfig.sh 
#
#   DESCRIPTION: Pack up the output and encrypt it if possible and enabled by customer
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen, (erwin.vanlonden@hitachivantara.com)
#  ORGANIZATION:
#       CREATED: 17/04/20 14:21
#      REVISION:  --1
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

# Create tar.gz file
OFILENAME="${CASE_NUMBER}"_"${HNAME}"_"${DATETIME}".tar.gz
cd "${OUTDIR:?}" || err 00_01_05
mv "${TEMPDIR}" "${OUTDIR}"/HVGC_${HNAME} 
tar cfz "${OUTDIR}"/"${OFILENAME}" "${OUTDIR}"/HVGC_"${HNAME}" 2>/dev/null 3>&2 3>&1 1>&2
clear
#Encrypt if required.
if [[ -v GPGPASS ]]; then
    gpg -c --cipher AES256 --no-symkey-cache --passphrase "${GPGPASS}" --batch "${OUTDIR}"/"${OFILENAME}"
    sleep 2
    rm -rf "${OUTDIR:?}"/"${OFILENAME:?}"
    echo -e "Getconfig output is ${OUTDIR}/${OFILENAME}.gpg"
    echo -e "Send this to Hitachi Vantara Support via https://tuf.hitachivantara.com"
    else
    echo -e "Getconfig output is ${OUTDIR}/${OFILENAME}"
    echo -e "Send this to Hitachi Vantara Support via https://tuf.hitachivantara.com"
fi 

rm -rf "${OUTDIR:?}"/HVGC_"${HNAME:?}"
