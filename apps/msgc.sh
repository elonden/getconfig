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

mkselfdir=./apps
mkcommand=${mkselfdir}/makeself.sh

scriptdir=./

${mkcommand}    --gzip \
                --tar-extra "--exclude=.gitignore --exclude=.gitlab-ci.yml --exclude=apps --exclude=.vscode --exclude=getconfig.run --exclude=getconfig_diag.drawio --exclude=README.md" \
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

if [[ $? == 0 ]]; then
    echo "Success"
    else
    echo "Failed"
    exit 1
fi
