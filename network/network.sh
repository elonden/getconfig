#!/bin/bash -
#===============================================================================
#
#          FILE: network.sh
#
#         USAGE: sourced by getconfig
#
#   DESCRIPTION: Uses ip command and outputs info in human readable format as well as json
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION:
#       CREATED: 09/03/20 14:06
#      REVISION:  002
#===============================================================================

set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE} ]]; then
    exit 1
fi

ODIR=$TEMPDIR/network
OFILE=${ODIR}/network.txt
if [[ ! -d ${ODIR} ]]; then
    mkdir ${ODIR}
fi

# errorlevel category. This is used by the errorlvl.sh functions
ERRCAT=01

cat <<- EOF > ${TEMPDIR}/network/README
The output of the ip subcommands are one level only
For example an "ip route" will only show the default routing table
and not routing information associated with different tables that
may be associated to different rules. Verify the "ip rule" output
if more rulesets have been created.

All output will have three formats, brief, detailed and json for
automatic parsing in backend systems.

Some older systems do not provide the tools which support all parameters.
Output will therefore be limited.
EOF

inv() {

    echo "ip ${1}" > ${ODIR}/ip_${1}.txt
    ip ${1} >> ${ODIR}/ip_${1}.txt
    ip -de ${1} >> ${ODIR}/ip_detail_${1}.txt

    #### In json output
    ip -j ${1} > ${ODIR}/ip_${1}.json

}

for i in link address route rule neigh tunnel ; do
    inv $i
done

##################################
# iptables output
for i in  mangle nat filter ; do
    iptables -L -v -t ${i}                    > ${ODIR}/iptables_${i}.txt 
done

##################################
# Get firewalld info.
firewd () {

local cmds=(state get-log-denied get-default=zone get-active-zones get-services list-all-zones get-policies)

    local cmd () {
        echo -e "\n###################\n#### $1"
        firewall-cmd --"${1}"
    }

for i in ${cmds[@]} ; do
    cmd "${i}"
done

}

firewall-cmd --state -q
if [[  $? == 252  ]]; then 
     echo "firewalld is not running" > "$ODIR}"/firewalld.txt
     return
     else
    firewd > "${ODIR}"/firewalld.txt
fi