#!/bin/bash
# Create new luks container for speech transcription

# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2026 R.J.J.H. van Son


CURRENTDIR="$(dirname "$(readlink -fn "${0}")")"
CONTAINERDIR="$(dirname "$(readlink -fn "${0}")")/PrivateContainers"
mkdir -p "${CONTAINERDIR}"

if [ -z "${1}" ]; then
	read -r -p "Container name [PrivateTranscriptionContainer]: " input
	CONTAINERNAME="${input:-PrivateTranscriptionContainer}"
else
	CONTAINERNAME="${1:-PrivateTranscriptionContainer}"
fi

if [[ ${CONTAINERNAME} =~ [^-a-zA-Z0-9_.] ]]; then 
	# Warn if filename is unsafe and exit
	echo "The container name ${CONTAINERNAME} contains characters that are not allowed." 
	echo "Only use alphanumeric (a-z, A-Z, 0-9) characters and -, _"
	read -r -p "Hit return to stop" stop
	exit
elif [[ ${CONTAINERNAME} =~ ^[-_] ]]; then
	# Warn if filename is unsafe and exit
	echo "The container name ${CONTAINERNAME} starts with a character that is not allowed." 
	echo "The name must start with an alphanumeric characrter(a-z, A-Z, 0-9)"
	read -r -p "Hit return to stop" stop
	exit
elif [[ ${#CONTAINERNAME} -gt 255 ]]; then
	# Warn if filename is unsafe and exit
	echo "The container name ${CONTAINERNAME} is too long." 
	echo "The name cannot be longer than 255 characters"
	read -r -p "Hit return to stop" stop
	exit
fi

# Ensure the name of the container cannot clash with existing directories
MOUNTPOINT="/tmp"

if [ -z "${2}" ]; then
	read -r -p "Size (GB) [1]: " input
	SIZE=$((${input:-1} * 1048576))
else
	SIZE=$((${2:-1} * 1048576))
fi

if [ $SIZE -gt "$((10 * 1048576))" ]; then
	echo "$SIZE too large. Maximum is 10GB"
	read -r -p "Hit return to stop" input
	exit
fi

if [ -e "/dev/mapper/${CONTAINERNAME}" ]; then 
	echo "Container ${CONTAINERNAME} is open. Please close container before overwriting it." 
	read -r -p "Hit return to stop" input
	exit;
fi

# Create container
dd if=/dev/zero of="${CONTAINERDIR}/${CONTAINERNAME}.img" bs=1024 count=${SIZE} >& /dev/null

# Create and mount LUKS container
mkdir -p "${MOUNTPOINT}/${CONTAINERNAME}"
sudo luksformat "${CONTAINERDIR}/${CONTAINERNAME}.img" 
sudo cryptsetup luksOpen "${CONTAINERDIR}/${CONTAINERNAME}.img" "${CONTAINERNAME}"
sudo mount -t vfat "/dev/mapper/${CONTAINERNAME}" "${MOUNTPOINT}/${CONTAINERNAME}" -o rw,user,umask=000

# Add default folders if mount succeeded
if  [ -n "$(findmnt "${MOUNTPOINT}/${CONTAINERNAME}")" ];then 
	mkdir "${MOUNTPOINT}/${CONTAINERNAME}/audio_input"
	mkdir "${MOUNTPOINT}/${CONTAINERNAME}/output"
else
	rm "${CONTAINERDIR}/${CONTAINERNAME}.img"
	echo "Container ${CONTAINERNAME} not created." 
	read -r -p "Hit return to stop" input
	exit;
fi

# Close container
bash "${CURRENTDIR}/close_PrivateContainer.sh" "${CONTAINERNAME}"
