#!/bin/bash

if [ -z "${1}" ]; then
	read -r -p "Container name [PrivateTranscriptionContainer]: " input
	CONTAINERNAME="${input:-PrivateTranscriptionContainer}"
else
	CONTAINERNAME="${1:-PrivateTranscriptionContainer}"
fi

MOUNTPOINT="/tmp"

# Close, Unmount and Remove:
if [ -d "${MOUNTPOINT}/${CONTAINERNAME}" ] && [ -e "/dev/mapper/${CONTAINERNAME}" ]; then
	echo "Closing \"${CONTAINERNAME}\""
	sudo umount "${MOUNTPOINT}/${CONTAINERNAME}"
	sudo cryptsetup luksClose "${CONTAINERNAME}"

	# Remove Mount Point:
	sudo rmdir "${MOUNTPOINT}/${CONTAINERNAME}"
fi
