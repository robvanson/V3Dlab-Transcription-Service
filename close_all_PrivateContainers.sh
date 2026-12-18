#!/bin/bash

CURRENTDIR="$(dirname "$(readlink -fn "${0}")")"

# Iterate over all container image files and close them
for file in "${CURRENTDIR}/PrivateContainers"/*.img; do 
    if [ -f "$file" ]; then 
		CONTAINERNAME=$(basename "${file}" .img)
        bash "${CURRENTDIR}/close_PrivateContainer.sh" "${CONTAINERNAME}"
    fi 
done



