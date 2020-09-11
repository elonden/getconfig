#!/bin/bash -
#===============================================================================
#
#          FILE: linux_hba_info.sh
#
#         USAGE: Sourced by getconfig.sh
#
#   DESCRIPTION: Collecting HBA information
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Delroy A Blake (delroy.blake@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 4/05/20 13:29
#      REVISION:  004
#===============================================================================
set -o nounset                              # Treat unset variables as an error

### Check if script is called via getconfig, exit otherwise
if [[ ! ${BASH_SOURCE[0]} ]]; 
then
    exit 1
fi
# setup storage dir
ODIR=${TEMPDIR}/storage
OFILE=${ODIR}/hba_info.txt

if [[ ! -d ${ODIR} ]]; 
then
    mkdir ${ODIR}
fi

main() {
MODULE=$(get_hba_module)
if [[ $? == 1 ]]; then
    return 1
fi

check_systool
unset ${ODIR}
unset ${OFILE}
}

check_systool()
{
    if [ -f /usr/bin/systool ]
    then
        systool_cmd ${MODULE}
        sysfs_cmd_host_statistics
    else
        err 03_03_01
        sysfs_cmd_fc_host
        sysfs_cmd_fc_transport
        sysfs_cmd_fc_remote_port
        sysfs_cmd_module_paramters ${MODULE}
        sysfs_cmd_host_statistics
    fi
}
get_hba_module(){
    local MODULE=$(lsmod | grep scsi_transport_fc | awk '{print $4}')
        if [ -z "${MODULE}" ]; then 
            err 02_03_01
            return 1
        else 
            echo ${MODULE}
        fi
}

systool_cmd(){
    local MODULE=$1 
    local fc_host_array=$(systool -c fc_host  | grep "Class Device" | awk -F= '{print $2}' | awk -F\" '{print $2}')
        for host in ${fc_host_array[@]}; do
        systool -c fc_host ${host} -v >> ${ODIR}/${host}.txt
        done
    systool -c fc_transport  -v  >> ${ODIR}/transport.txt
    systool -c fc_remote_ports -v >> ${ODIR}/remote_ports.txt
    systool -m ${MODULE} -v >> ${ODIR}/${MODULE}.txt 

}
sysfs_cmd_fc_host(){
   local fc_host_array=$(ls /sys/class/fc_host/)
        for host in ${fc_host_array[@]}; do
        ls -1c /sys/class/fc_host/${host}/*  2> /dev/null | xargs -I {} grep -s -H  -v "ZzZz" {} | awk -F/ '{print $6}' | awk -F: '{printf("%-30s : %s\n", $1, $2)}' | sort >> ${ODIR}/${host}.txt
        done
}
sysfs_cmd_fc_transport(){
 local   fc_transport_array=$(ls /sys/class/fc_transport/ )
        for target in ${fc_transport_array[@]}; do
        ls -1c /sys/class/fc_transport/${target}/*_*  2> /dev/null | xargs -I {} grep -s -H  -v "ZzZz" {} | awk -F/ '{print $6}' | awk -F: '{printf("%-30s : %s\n", $1, $2)}'| sort >> ${ODIR}/${target}.txt
        done
}
sysfs_cmd_fc_remote_port(){
 local  fc_rport_array=$(ls -1c /sys/class/fc_remote_ports/)
        for remote_port in ${fc_rport_array[@]}; do
        ls -1c /sys/class/fc_remote_ports/${remote_port}/*_*  | xargs -I {} grep -H -v "ZzZz" {} | awk -F/ '{print $6}' | awk -F: '{printf("%-30s : %s\n", $1, $2)}'| sort >> ${ODIR}/${remote_port}.txt
        done
}
sysfs_cmd_module_paramters(){
    local MODULE=$1 
    local attributes=$(ls -p /sys/module/${MODULE}/ | egrep -v '/$'| egrep -v uevent )
        for filename in ${attributes[@]}; do
        ls -c /sys/module/${MODULE}/${filename} |xargs -I {} grep -H -v "ZzZz" {} | awk -F/ '{print $5}'| awk -F: '{printf("%-30s : %s\n", $1, $2)}' >> ${ODIR}/${MODULE}.txt
        done 
    ls -c /sys/module/${MODULE}/parameters/* | xargs -I {} grep -H -v "ZzZz" {} | awk -F/ '{print $6}' |awk -F: '{printf("%-30s : %s\n", $1, $2)}'| sort >> ${ODIR}/${MODULE}.txt
     modinfo -p ${MODULE} |awk -F: '{printf("%-30s : %s\n", $1, $2)}' >> ${ODIR}/modinfo_${MODULE}.txt
}
sysfs_cmd_host_statistics(){
    local fc_host_array=$(ls /sys/class/fc_host/)
        for host in ${fc_host_array[@]}; do
        ls -1c /sys/class/fc_host/${host}/statistics/* |  xargs -I {} grep -s -H  -v "ZzZz" {} | awk -F/ '{print $7}' |awk -F: '{printf("%-30s : %s\n", $1, $2)}'|  sort >> ${ODIR}/${host}-stats.txt
        done
}
main "$@"