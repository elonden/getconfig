[Teams Channel](https://teams.microsoft.com/l/entity/com.microsoft.teamspace.tab.wiki/tab::adf75c16-3032-47e7-b505-e2df837d3617?context=%7B%22subEntityId%22%3A%22%7B%5C%22pageId%5C%22%3A3%2C%5C%22origin%5C%22%3A2%7D%22%2C%22channelId%22%3A%2219%3A023fca8046c648a19f992e4fb3c92904%40thread.skype%22%7D&tenantId=18791e17-6159-4f52-a8d4-de814ca8284a)

# Linux Getconfig NextGen

As the older version of GetConfig was very hard to maintain and therefore no updates had been provided for a long time a new fresh start was required.

The common stance is that the OEM support tools and escalation paths need to be used first as this is the formal path for OS support.
The issue is most when OEM OS vendors refer back to HV when a storage issue is showing up in any of the event logs and the OS vendors do not have insight in the IO data path.
The stance is still tat OS support should still come from the OS vendor especially when a propriatry unix flavour is used like HP-UX or AIX.

The older GetConfig script had some facilities to function on numerous platforms but the commands, parameters and required tool versions have been significantly changed so that much needed information was no longer obtained.

We therefore decided to restart from scratch with a new Linux version as most HV provided software will be deployed on this OS.

Initially we start off with the following plan:

* P1 REHL 7/8 /SUSE 12/15 Tier 1 plus in  UCP SAP HANA , OEL 7/8 Tier 2 plus used in UCP oracle and other solutions
* P2 Ubuntu 18.04 LTS used  in HV solutions ( I was trained on it but forget which one) 

So we can test 2 versions from current ( RHEl 6 , OEL 6, SuSE 11 Ubuntu 16.04)
No testing on  RHEl 5,SUSE 10

# Hardware

* P1 Hitachi Five FC  card, Emulex FC , QLogic FC

# Protocol

* P1 Fibre Channel
* P2 FCoE (Vodaphone & AT&T)
    (UCP 4000E uses it but  that VMware)

# Other data collections

## Potential native tools

* The native tools sosreport (RHEL,Ubuntu,OEL)  supportconfig  are not installed by default.
* So we still need to check if tools are installed and fall back to getconfig if not there
  * RHEL sosreport does not gather any fibre channel information in usable format.
  * It point to the sys-fs table but because it symbolic links nothing  gathered in the logs.
  * In order to see that data one has to use grab-proc-sys.bsh

## Use of external tools

- https://github.com/matrixzj/support_scripts/blob/master/bash/grab-proc-sys.bsh
- http://people.redhat.com/bubrown/iopseudo/

## Data collection for HV information

* HCS
* HDID
* GAD
* Hdlm
* CCI
* Ops center
* Docker/Kub  deployment

---
