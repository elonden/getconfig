#!/usr/bin/env bash

# The "buildver" variable will be replaced during CI/CD build process with the short commit SHA.
BUILD=BUILDVERSION
#BUILD=$(cat ./CISHA)
GCVERSION="8.0.0-${BUILD}"
#########################################################################################################
#	HDS Global Contact Center (GSC) Universal GetConfig  Data Collection Script 			            #
#													                                                    #
#	UNIX OS Platforms Supported:									                                    #
#                        Linux Redhat / Suse 				                                            #
#													                                                    #
#	*note: All versions unless otherwise stated.							                            #
#													                                                    #
#	The output of this script is intended to be used by Hitachi Data Systems GSC personnel		        #
#	to aid in troubleshooting customer issues.							                                #
#													                                                    #
#	:LEGAL STUFF											                                            #
#	This HDS Data Collection Tool ("GetConfig") is provided AS IS, with no warranty of any kind. 	    #
#	Neither Hitachi Data Systems (HDS) nor Hitachi, Ltd. warrants or represents this tool.		        #
#	HDS and Hitachi, Ltd. disclaim all express and implied warranties , including the implied	        #
#	warranties of merchantability, fitness for a particular purpose and non-infringement. You are 	    #
#	wholly responsible for your use of this tool and the results of such use. Neither HDS nor	        #
#	Hitachi, Ltd. shall be liable for any damages, direct, indirect, incidental, special, 		        #
#	consequential or otherwise for the information, your use of the information or the result of 	    #
#	such use.											                                                #
#########################################################################################################
#       02/26/2020  erwin.vanlonden@hitachivantara.com                                                  #
#                           Removed all non Linux based code.                                           #
#       04/06/2020   delroy.blake@hitachivantara                                                        #    
#                    add linux_hba_info.sh                                                              #
#########################################################################################################

#################################################################################
#CHECK TO ENSURE ROOT IS RUNNING THE GETCONFIG
#################################################################################
if [[ ! $(id -u) == 0 ]]; then  {
    clear
    eval echo -e "Only the root user can execute the script"
    exit 1 
    }
fi

###### Turn on debug if required
if [[ -f /tmp/.setx ]]; then
 set -x
 shopt -s extdebug 
fi

###### Turn on or off shell options.
shopt -s extglob

#################################################################################
# INITIALIZE SOME GLOBAL VARIABLES
#################################################################################
HNAME=$(uname -n)
PATH=${PWD}/bin:/usr/bin:/bin:/sbin:/usr/sbin:/usr/local/bin:$PATH
WHTHT=$(tput lines)
WHTWT=$(tput cols)
WHTH=$((WHTHT - 10 ))
WHTW=$((WHTWT - 20 ))
TEMPDIR=$(mktemp -d -t hv_XXXXXXXX)
CASE_LENGTH=8
PATTERN='[0-9]{8}'
ID=0
DATETIME=$(date +%d-%b-%Y_%H-%M)
TIMEZONE=$(date +%Z)
ENCRYPT1="p1"
ENCRYPT2="p2"
ODIR="${TEMPDIR}"
TEST=$1
# All error output from commands will be logged here if they occur. This file is not used by the err function.
GCERRORS=gcerrors.txt 

# All getconfig specfic error output should be logged here via the "err" function.
# This also includes failed feedback from user etc.
GCERRLOG=${TEMPDIR}/gcerrlog.txt


#################################################################################
# USAGE FUNCTION
#################################################################################
USAGE() {
echo "
VERSION=${GCVERSION}

GetConfig is specifically designed to be non-intrusive.
It will not impact system performance as even on slow systems it only take between 2 & 10 minutes to run.
It will only take longer if you have large instanced of specific Hitachi software platforms.

##################################################################
GETCONFIG INSTRUCTIONS
##################################################################

$ ./getconfig.run <enter>


##################################################################

: LEGAL STUFF
This HDS Data Collection Tool ('GetConfig') is provided AS IS, with no warranty of any kind. Neither Hitachi Data Systems (HD
S) nor Hitachi, Ltd. warrants or represents the content of this tool. HDS and Hitachi, Ltd. disclaim all express and implied
warranties , including the implied warranties of merchantability, fitness for a particular purpose and non-infringement. You
are wholly responsible for your use of this tool and the results of such use. Neither HDS nor Hitachi, Ltd. shall be liable f
or any damages, direct, indirect, incidental, special, consequential or otherwise for the information, your use of the inform
ation or the result of such use.
##################################################################

"|more;
echo ""
exit
}

###### If script is called by the makeself procedure a "$USER_PWD" variable is set where the files are extracted.
###### We cd into that directory

if [[ -v ${USER_PWD} ]]; then
    pushd "${USER_PWD}" || return
fi

#################################################################################
# Sourcing the errorlvl.sh
#################################################################################
. ./errorlvl.sh

#################################################################################
# die function for cleanup
#################################################################################
die() {
    ## if something goes wrong in the script exit with called error-code
    clear
        printf "Error:\nCategory : %-2s \nSeverity : %-2s \nSequence : %2s \nDescription : %-50s \n" "${1}" "${2}" "${3}" "${4}"
        if [[ ! -z "${TEMPDIR}" ]] ; then 
            if [[ -d "${TEMPDIR}" ]] ;then
            rm -rf "${TEMPDIR:?}"
            fi
        fi
    exit $1
}

#################################################################################
#Creating a list of packages that are installed as commands may rely on it
#################################################################################
#declare -a PACKS
#PACKS=$(rpm -qa | awk -F"-" '{print $1}' | sort -u )
read -a PACKS < <(rpm -qa --qf "%{NAME} ") 2>"${ODIR}"/"${GCERRORS}"

#################################################################################
# Show notice
#################################################################################
notice() {
./bin/whiptail --title "Important" --scrolltext \
    --yesno "The getconfig command will collect system information pertaining a variety of components
include CPU, memory, network, storage, applications and other parts such as history log files etc.

It may contain sensitive information like IP addresses, usernames etc.

The output can be encrypted with a gpg synchrounous encyption method before sending to Hitachi Vantara.

: LEGAL STUFF\n
This Hitachi Vantara Data Collection Tool ('GetConfig') is provided AS IS, with no warranty of any kind. Neither Hitachi Vantara 
nor Hitachi, Ltd. warrants or represents the content of this tool. Hitachi Vantara and Hitachi, Ltd. disclaim all express and implied
warranties , including the implied warranties of merchantability, fitness for a particular purpose and non-infringement. You
are wholly responsible for your use of this tool and the results of such use. Neither Hitachi Vantara nor Hitachi, Ltd. shall be liable for 
any damages, direct, indirect, incidental, special, consequential or otherwise for the information, your use of the inform
ation or the result of such use.

Do you agree to the above ?
"  ${WHTH} ${WHTW} 3>&1 1>&2 2>&3

if [[ $? == 0 ]]; then
    AGREED=yes
    else
    err 00_01_04
fi
}

#################################################################################
# Catch interupts
#################################################################################
trap '
  err 00_01_03
  ' INT QUIT TERM PIPE HUP

#################################################################################
# Message function
#################################################################################

message() {
    if [[ ${VERBOSE} == 1 ]]; then
    header=$1
    msg=$2
    echo "############# Getconfig version ${GCVERSION} #########################"
    echo "###### ${header} "
    echo "####################################################################"
    echo " ${msg} "
    else
    echo "${header}"
    fi
}


#################################################################################
# Spinner function
#################################################################################
#spinner()
# {
#    local pid=$!
#    local delay=0.75
#    local spinstr='|/-\'
#    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
#        local temp=${spinstr#?}
#        printf " [%c]  " "$spinstr"
#        local spinstr=$temp${spinstr%"$temp"}
#        sleep $delay
#        printf "\b\b\b\b\b\b"
#    done
#    printf "    \b\b\b\b"
# }

#################################################################################
# Setting some security sanity
#################################################################################
set -o nounset                              # Treat unset variables as an error
set -o history 
#set -o histexpand                           # Enable history expansion
\unalias -a                                 # Unset all existing aliases
hash -r                                     # Clear command hash
#ulimit -H -c 0 --                           # Prevent coredumps
umask 0023                                  # Set standard filepermissions to 744


#################################################################################
# In interactive mode the input function requests some information.
#################################################################################
function input () {

#################################################################################
# Show notice
#################################################################################
notice

#################################################################################
# GET USER INPUT
#################################################################################
#Case number
CASE_NUMBER=$(./bin/whiptail --title "Case Number" --clear --inputbox \
    "Provide the 8 numeric Hitachi Vantara case number" 10 ${WHTW} 3>&1 1>&2 2>&3  )

if [[ ! ${CASE_NUMBER} =~ ${PATTERN} ]]; then
    err "00_01_01"
fi
clear

# Output directory
OUTDIR=$(./bin/whiptail --title "Output directory" --clear --inputbox \
    "Provide the output directory" 10 ${WHTW} "/tmp" 3>&1 1>&2 2>&3 )

if [[ ! -d ${OUTDIR} ]]; then
    mkdir ${OUTDIR} 2> /dev/null
        if [[ $? -ne 0 ]];then
            err 00_01_02 
        fi
fi
clear

# Verbose Y/N
VERBOSE=$(./bin/whiptail --title "Verbose" --clear --yesno \
    "Verbose output " 10 ${WHTW} 3>&1 1>&2 2>&3 )
if [[ $? == 0 ]]; then
    VERBOSE=1
    else
    VERBOSE=0
fi

#################################################################################
# Checking if the output needs to be encrypted or not.
#################################################################################

function checkgpgpass() {
ENCRYPT1=$(./bin/whiptail --title "Encryption password" --clear --passwordbox \
"!!  YOU NEED TO SUPPLY THIS PASSWORD TO HITACHI VANTARA WHEN UPLOADING THE FILE TO TUF !! \n
!!  The password needs to be at least 8 characters !! \n
!!  Hitachi Vantara cannot analyse this if the correct password is not supplied. !!\n" ${WHTH} ${WHTW} 3>&1 1>&2 2>&3 )
ENCRYPT2=$(./bin/whiptail --title "Encryption password repeat)" --clear --passwordbox "Repeat password \n" ${WHTH} ${WHTW}  3>&1 1>&2 2>&3 )
}

if [[ "${PACKS[@]}" =~ "gnupg2" || "${PACKS[@]}" =~ "gpg2" ]]; then 
./bin/whiptail --title "Encryption" --clear --yesno --nocancel --defaultno "The gpg package is installed. This allows the output to be encrypted. \n
The getconfig.run tool can use a symetric encryption method based on a password of at least 8 characters with a AES128 cipher algorithm.\n
Do you want to encrypt the output" ${WHTH} ${WHTW} 3>&1 1>&2 2>&3 

    if [[ $? == 0 ]]; then
       checkgpgpass
       until [[ ${ENCRYPT1} == "${ENCRYPT2}" && "${#ENCRYPT1}" -ge 8 ]] ; do
            checkgpgpass
       done
    GPGPASS=${ENCRYPT1}
    unset ENCRYPT1
    unset ENCRYPT2
    fi
fi
}
############################################################
# End input function

if [[ ${TEST} == 1 ]] ; then  
        echo "Script runs as test for deployment"
        VERBOSE=1
        CASE_NUMBER=12345678
        OUTDIR="/tmp/out"
        if [[ ! -d ${OUTDIR} ]]; then
             mkdir ${OUTDIR} 2> /dev/null
            if [[ $? -ne 0 ]];then
              err 00_01_02 
            fi
        fi 
    else
        echo "Standard input requested"
        input
        if [[ -z ${VERBOSE} ]]; then
            exit 1
        fi 
fi

############################################################
# Checking Distro release.
if [[ -f /etc/os-release  ]]; then
    . /etc/os-release
fi

############################################################
# storing version
echo "${GCVERSION}" > "${TEMPDIR}"/gcversion.txt

############################################################
### Calling system info
###########################################################

clear && (( ${VERBOSE:-} )) && message "System" "Collecting system info"
. ./system/system.sh 2>"${ODIR}"/"${GCERRORS}"
#
clear && (( ${VERBOSE:-} )) && message "CPU" "Collecting CPU info"
. ./system/cpu.sh 2>"${ODIR}"/"${GCERRORS}"
#
clear && (( ${VERBOSE:-} )) && message "Memory " "Collecting memory information"
. ./system/memory.sh 2>"${ODIR}"/"${GCERRORS}"
#
clear && (( ${VERBOSE:-} )) && message "Network" "Collecting network information"
. ./network/network.sh 2>"${ODIR}"/"${GCERRORS}"
#
clear && (( ${VERBOSE:-} )) && message "HBA" "Collecting HBA information"
. ./storage/linux_hba_info.sh 2>"${ODIR}"/"${GCERRORS}"
#
clear && (( ${VERBOSE:-} )) && message "DISKS" "Collecting disk information"
. ./storage/diskinfo.sh 2>"${ODIR}"/"${GCERRORS}"
#
##############################################################
#### Wrapping up by calling post
############################################################
clear && (( ${VERBOSE:-} )) && message "Wrapping up" "Creating getconfig"
. ./post.sh 2>"${ODIR}"/"${GCERRORS}"