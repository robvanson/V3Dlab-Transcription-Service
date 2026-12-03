#!/bin/bash

# For information on WhisperX:
# https://github.com/m-bain/whisperX

# First, set up conda and whisperx
#eval "$(~/miniforge3/bin/conda shell.bash hook)"
eval "$(~/miniconda3/bin/conda shell.bash hook)"
conda activate whisperx

# Add the pyannot token needed to do the diarization
# Get token at HuggingFace:
# Use the command huggingface-cli login to create a token
CURRENTDIR="$(dirname "$(readlink -fn "${0}")")"
export HF_TOKEN="$(cat "${CURRENTDIR}"/.hf_token)"

# Check input
if [ -z "${1}" ]; then
	echo "Available containers:"
	echo "$(basename -a $(ls -1 "${CURRENTDIR}"/PrivateContainers/*.img) | sed 's/\.img//g')"

	read -r -p "Container name [PrivateTranscriptionContainer]: " input
	CONTAINERNAME="${input:-PrivateTranscriptionContainer}"
else
	CONTAINERNAME="${1:-PrivateTranscriptionContainer}"
fi

if [ ! -f "${CURRENTDIR}/PrivateContainers/${CONTAINERNAME}.img"  ]; then
   # Warn container does not exist and exit
   echo "Private Container ${CONTAINERNAME} does not exist."
	read -r -p "Hit return to stop" stop
    exit	
fi


# Mount private transcription volume
MOUNTPOINT="/tmp"
DLABTRANSCRIPTION="${MOUNTPOINT}/${CONTAINERNAME}"

cd "${CURRENTDIR}"

bash ./open_PrivateContainer.sh "${CONTAINERNAME}"

# Select the output format and input files
# TXT, SRT, VTT, JSON, TSV
OUTFORMAT=srt
if [ -n "$2" ] && [[ $2 =~ ^\(srt|txt|vtt|json|tsv\)$ ]]; then
	OUTFORMAT="${2}"
fi

FILES="${DLABTRANSCRIPTION}/audio_input/*"

for f in $FILES
do
	g=$(basename "$f")
	g=${g%.*}.${OUTFORMAT}
	if [[ ! -f  "${DLABTRANSCRIPTION}/output/$g" ]]; then
		echo `date` $f
		# Mac
		# whisperx "$f" --model large-v2 --diarize --hf_token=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 --compute_type=int8 --language=nl --no_align --output_dir=./output --output_format=${OUTFORMAT} 2> /dev/null
		# Linux
		whisperx "$f" --model large-v2 --diarize --hf_token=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 --language=nl --output_dir="${DLABTRANSCRIPTION}/output/" --output_format="${OUTFORMAT}" 2> /dev/null
		
		# Remove output
		clear
	fi
done

echo `date` Ready

bash "${CURRENTDIR}/close_PrivateContainer.sh" "${CONTAINERNAME}"

