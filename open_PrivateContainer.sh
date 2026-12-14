#!/bin/bash

CURRENTDIR="$(dirname "$(readlink -fn "${0}")")/PrivateContainers"

if [ -z "${1}" ]; then
	echo "Available containers:"
	echo "$(basename -a $(ls -1 "${CURRENTDIR}"/*.img) | sed 's/\.img//g')"

	read -r -p "Container name [PrivateTranscriptionContainer]: " input
	CONTAINERNAME="${input:-PrivateTranscriptionContainer}"
else
	CONTAINERNAME="${1:-PrivateTranscriptionContainer}"
fi

if [ ! -f "${CURRENTDIR}/${CONTAINERNAME}.img"  ]; then
   # Warn container does not exist and exit
   echo "Private Container ${CONTAINERNAME} does not exist."
	read -r -p "Hit return to stop" stop
    exit	
fi

echo "${CURRENTDIR}/${CONTAINERNAME}.img"

MOUNTPOINT="/tmp"

# Mount Point:
if  [ -f "${CURRENTDIR}/${CONTAINERNAME}.img"  ] && [ ! -d "${MOUNTPOINT}/${CONTAINERNAME}" ]; then
	sudo mkdir -p -m 777 "${MOUNTPOINT}/${CONTAINERNAME}"
fi

# Decrypt and Mount when not already mounted:
if [ -d "${MOUNTPOINT}/${CONTAINERNAME}" ] && [ ! "$(ls -A ${MOUNTPOINT}/${CONTAINERNAME})" ]; then
	sudo cryptsetup luksOpen "${CURRENTDIR}/${CONTAINERNAME}.img" "${CONTAINERNAME}"
	sudo mount -t vfat "/dev/mapper/${CONTAINERNAME}" "${MOUNTPOINT}/${CONTAINERNAME}" -o rw,user,umask=000
elif [ -d "${MOUNTPOINT}/${CONTAINERNAME}" ] && [ ! -e "/dev/mapper/${CONTAINERNAME}" ]; then
   # Warn the mount point is not a luks container and exit
   echo "Target folder ${MOUNTPOINT}/${CONTAINERNAME} is not an encrypted container. Do NOT use it."
   read -r -p "Hit return to stop" stop
   exit	
fi
