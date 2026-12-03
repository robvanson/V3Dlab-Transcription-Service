#!/bin/bash
# Securely delete a luks container for speech transcription
# Reencrypt the container with a random password (luksformat)
# Then overwrite, zero out, and remove the container (shred -zu)

# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2026 R.J.J.H. van Son

if [ -z "${1}" ]; then
	read -r -p "Container name [PrivateTranscriptionContainer]: " INPUT
	CONTAINERNAME="${INPUT:-PrivateTranscriptionContainer}"
else
	CONTAINERNAME="${1:-PrivateTranscriptionContainer}"
fi

CONTAINERDIR="$(dirname "$(readlink -fn "${0}")")/PrivateContainers"

# Check whether container exists
if [ ! -f "${CONTAINERDIR}/${CONTAINERNAME}.img" ]; then
   # Warn container does not exist and exit
   echo "The file ${CONTAINERDIR}/${CONTAINERNAME}.img does not exist."
	read -r -p "Hit return to stop" stop
    exit	
fi

if [ -e "/dev/mapper/${CONTAINERNAME}" ]; then 
	echo "Container ${CONTAINERNAME} is open. Please close container before overwriting it." 
	read -r -p "Hit return to stop" input
	exit;
fi

# Confirm deletion
echo "You are about to delete ${CONTAINERNAME}. This permanently destroys all information in ${CONTAINERNAME}."
echo "THIS CANNOT BE UNDONE!"
echo "Are you sure you want to permanently remove the container ${CONTAINERNAME}?"
read -r -p "Type 'yes' in CAPITAL letters: " INPUT

# Destroy and remove the container
if [ "$INPUT" = "YES" ] && [ -f "${CONTAINERDIR}/${CONTAINERNAME}.img" ]; then
	# Wipe old encryption keys
	DUMMYPASSWD="$(dd if=/dev/urandom bs=512 count=1 >& /dev/null | base64 -)"	
	echo -e "${DUMMYPASSWD}" | sudo cryptsetup -q luksFormat --batch-mode "${CONTAINERDIR}/${CONTAINERNAME}.img"
    # Overwrite, zero out, and delete container
	shred -n 3 -z "${CONTAINERDIR}/${CONTAINERNAME}.img"
	rm "${CONTAINERDIR}/${CONTAINERNAME}.img"
fi

# Check if container still exists
if [ -f "${CONTAINERDIR}/${CONTAINERNAME}.img" ]; then
   # Warn container has not been deleted 
   echo "Removing ${CONTAINERDIR}/${CONTAINERNAME}.img has failed and has NOT been deleted."
	read -r -p "Hit return to stop" stop
    exit
fi
