#!/bin/bash -
#===============================================================================
#
#          FILE: errorlvl.sh
#
#         USAGE: Sourced by getconfig.sh
#
#   DESCRIPTION: Definitions of errorlevels and associated actions if applicable
#
#       OPTIONS: ---
#  REQUIREMENTS: ---
#          BUGS: ---
#         NOTES: ---
#        AUTHOR: Erwin van Londen (erwin.vanlonden@hitachivantara.com),
#  ORGANIZATION: Hitachi Vantara
#       CREATED: 08/04/20 13:18
#      REVISION:  001
#===============================================================================

set -o nounset                              # Treat unset variables as an error


#===============================================================================
# errorlevel is set with three octets.
# 1st = Category, 2nd = severity and 3rd is sequence number refering  description
#
# Add new errors as required.
# Severity
#   01 = Critical   - Script cannot function. Maybe ran as non-root or important tools/packages/libraries are not installed and output will not be useable for analysis
#   02 = Severe     - Script can run but output is very limited. May still have useful information
#   03 = Warning    - Script runs but may miss a few sections
#   04 = Info       - Some helper tools are not installed. Output will mostly be in raw format.
#


# Commands in the scripts need to have the errorcode as XX_XX_XX. Optionally a second parameter may be used for additional description.

# System - starts with 00
E_00_01_00="getconfig ran as non_root. Exiting"
E_00_01_01="Invalid case number entered"
E_00_01_02="Output directory could not be created"
E_00_01_03="<ctrl-c> abort detected. Exiting"
E_00_01_04="Proceed not confirmed"
E_00_01_05="Change directory failed, Exiting"

E_00_02_01="Command not found"
E_00_02_02="Command failed. Output is limited or omitted"

# Network - starts with 01
E_01_02_00="ip command error. Maybe incorrect parameters or other issue wich may return a non-zero errorlevel"
E_01_02_01="No network adapters found"                                           # May happen if drivers are not loaded.

# Storage - Starts with 02
E_02_03_00="Command error. May limit amount of information"
E_02_03_01="No FC host found. No external storage connected or driver not loaded."
E_02_03_02="sg3utils not found. May limit amount of information"

# System - Start with 03
E_03_03_01="systool/sysfsutils package not found"


#########################################################################################
function err () {
INPUT=$1
IFS='_' read -ra ERROR <<< "${INPUT}" 

ERRORCODE=E_${INPUT}
ERRCATEGORY=${ERROR[0]}
ERRSEVERITY=${ERROR[1]}
ERRSEQUENCE=${ERROR[2]}


#### Every error with a severity level of 01-Critical will stop the script
if [[ ${ERRSEVERITY} == 01 ]]; then
    die ${ERRCATEGORY} ${ERRSEVERITY} ${ERRSEQUENCE} "${!ERRORCODE}"
else
    clear && echo -e "Error: Category : ${ERRCATEGORY} Severity : ${ERRSEVERITY} Sequence : ${ERRSEQUENCE} Description : ${!ERRORCODE} " >>  ${GCERRLOG} 
    sleep 5
fi
}