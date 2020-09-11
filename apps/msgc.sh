#!/bin/bash -
#===============================================================================
#
#          FILE: msgc.sh
#
#         USAGE: ./msgc.sh
#
#   DESCRIPTION: Creat the .run file from the GetConfig
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 25/06/20 15:30
#      REVISION:  ---
#===============================================================================

set -o nounset                              # Treat unset variables as an error

mkselfdir=~/Desktop/scripts/makeself
mkcommand=${mkselfdir}/makeself.sh

scriptdir=~/Desktop/scripts/GetConfig/Linux


${mkcommand}    --gzip \
                --tar-extra "--exclude=.git --exclude=apps --exclude=.vscode --exclude=getconfig.run --exclude=getconfig_diag.drawio --exclude=README.md" \
                --copy \
                --needroot \
                --sha256 \
                --nox11 \
                --nowait \
                --noprogress \
                ${scriptdir} \
                getconfig.run \
                GetConfig \
                ./getconfig.sh






