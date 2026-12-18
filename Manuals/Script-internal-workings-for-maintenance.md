# Maintenance Documentation: Encrypted WhisperX Transcription Pipeline

This document describes the internal workings of the shell scripts that implement the encrypted transcription workflow. Its purpose is to help future maintainers understand the role of each script, the purpose of each major code block, and how the scripts interact.

The workflow consists of:

1. Creating an encrypted transcription container.
2. Opening and mounting the encrypted container.
3. Running WhisperX transcription on recordings stored in the container.
4. Closing and re-encrypting the container.
5. Securely destroying the container when it is no longer required.

All audio recordings and transcription results are intended to remain inside encrypted LUKS containers throughout their lifecycle.

---

# System Overview

Encrypted transcription projects are stored as LUKS-encrypted image files in:

```text
PrivateContainers/
```

Each transcription project corresponds to a single encrypted container:

```text
PrivateContainers/
    Study001.img
    Study002.img
    ProjectABC.img
```

When opened, a container is mounted under:

```text
/tmp/<containername>
```

with the following directory structure:

```text
audio_input/
output/
```

| Directory   | Purpose                            |
| ----------- | ---------------------------------- |
| audio_input | Audio recordings to be transcribed |
| output      | WhisperX transcription results     |

The encrypted image file remains the only persistent storage location. Source audio and generated transcripts are only accessible while a container is mounted.

---

# 1. CreatePrivateContainer.sh

## Purpose

Creates a new encrypted LUKS container image for a transcription project.

The script:

- Creates an encrypted container image file.
- Validates the requested container name.
- Initializes a LUKS encrypted volume.
- Mounts the encrypted volume.
- Creates the required directory structure.
- Closes the container so that it remains encrypted until needed.

This script normally only needs to be executed once per transcription project.

---

## Determine Script Locations

```bash
CURRENTDIR="$(dirname "$(readlink -fn "${0}")")"
```

Determines the directory containing the script.

```bash
CONTAINERDIR="$(dirname "$(readlink -fn "${0}")")/PrivateContainers"
```

Defines the storage location for encrypted container images.

```bash
mkdir -p "${CONTAINERDIR}"
```

Creates the storage directory if necessary.

---

## Obtain Container Name

The container name may be supplied as the first command-line argument or entered interactively.

Default value:

```text
PrivateTranscriptionContainer
```

---

## Validate Container Name

Before a container is created, the requested name is validated to ensure it can safely be used as:

- a filename,
- a mount point,
- a device-mapper name.

### Allowed Characters

```bash
if [[ ${CONTAINERNAME} =~ [^-a-zA-Z0-9_.] ]]
```

Permits only:

```text
a-z
A-Z
0-9
-
_
.
```

Examples of invalid names:

```text
Project A
Project/Test
Project$
```

Names containing unsupported characters are rejected before container creation begins.

### Leading Character Validation

```bash
elif [[ ${CONTAINERNAME} =~ ^[-_] ]]
```

Rejects names beginning with:

```text
-
_
```

This prevents command-line ambiguity and avoids problems when creating device mappings.

### Maximum Length Validation

```bash
elif [[ ${#CONTAINERNAME} -gt 255 ]]
```

Rejects names longer than:

```text
255 characters
```

which is compatible with common filesystem filename limits.

---

## Configure Mount Location

```bash
MOUNTPOINT="/tmp"
```

Defines the root location used for temporary container mounts.

Example:

```text
/tmp/MyProject
```

---

## Configure Container Size

Container size may be entered interactively or supplied as the second command-line argument.

Default size:

```text
1 GB
```

Maximum size:

```text
10 GB
```

The script converts gigabytes into the block count required by `dd`.

---

## Prevent Overwriting Open Containers

```bash
if [ -e "/dev/mapper/${CONTAINERNAME}" ]
```

Checks whether a container with the same name is already open.

If so, container creation is aborted.

---

## Create Container Image

```bash
dd if=/dev/zero of="${CONTAINERDIR}/${CONTAINERNAME}.img" bs=1024 count=${SIZE}
```

Creates an empty container image file.

Example:

```text
PrivateContainers/MyProject.img
```

Output from `dd` is suppressed to avoid displaying unnecessary progress information.

---

## Create Encrypted Volume

```bash
sudo luksformat "${CONTAINERDIR}/${CONTAINERNAME}.img"
```

Initializes the image file as a LUKS encrypted volume.

The operator is prompted for an encryption passphrase.

---

## Open and Mount Container

```bash
sudo cryptsetup luksOpen "${CONTAINERDIR}/${CONTAINERNAME}.img" "${CONTAINERNAME}"
```

Creates the decrypted device mapping:

```text
/dev/mapper/<containername>
```

```bash
sudo mount -t vfat
```

Mounts the volume using the VFAT filesystem.

---

## Create Standard Directory Structure

If the mount succeeds:

```bash
mkdir "${MOUNTPOINT}/${CONTAINERNAME}/audio_input"
mkdir "${MOUNTPOINT}/${CONTAINERNAME}/output"
```

creates the standard transcription workflow directories.

Result:

```text
audio_input/
output/
```

---

## Failure Handling

If mounting fails:

```bash
rm "${CONTAINERDIR}/${CONTAINERNAME}.img"
```

removes the incomplete container image.

An error message is displayed and execution stops.

---

## Close Newly Created Container

```bash
bash "${CURRENTDIR}/close_PrivateContainer.sh" "${CONTAINERNAME}"
```

Immediately closes and re-encrypts the newly created container.

---

# 2. open_PrivateContainer.sh

## Purpose

Opens an existing encrypted container and mounts it for use.

The script has been enhanced to assist operators in selecting the correct container.

---

## Display Available Containers

If no container name is supplied on the command line, the script displays all available encrypted containers before prompting for input.

Implementation:

```bash
echo "Available containers:"
echo "$(basename -a $(ls -1 "${CURRENTDIR}"/*.img) | sed 's/\.img//g')"
```

Example output:

```text
Available containers:
Study001
Study002
ProjectABC
```

This simplifies operation on systems containing multiple transcription projects.

---

## Obtain Container Name

The container may be specified as the first command-line argument or selected interactively.

Default value:

```text
PrivateTranscriptionContainer
```

---

## Verify Container Exists

```bash
if [ ! -f "${CURRENTDIR}/${CONTAINERNAME}.img" ]
```

Verifies that the requested container image exists before attempting decryption.

If the image is not found:

```text
Private Container <name> does not exist.
```

is displayed and execution terminates.

---

## Configure Mount Point

```bash
MOUNTPOINT="/tmp"
```

Specifies the root mount location.

---

## Create Mount Directory

If the image exists but the mount directory does not:

```bash
sudo mkdir -p -m 777 "${MOUNTPOINT}/${CONTAINERNAME}"
```

creates the mount directory.

---

## Open Encrypted Volume

```bash
sudo cryptsetup luksOpen "${CURRENTDIR}/${CONTAINERNAME}.img" "${CONTAINERNAME}"
```

Prompts for the passphrase and decrypts the container.

---

## Mount Filesystem

```bash
sudo mount -t vfat
```

Mounts the filesystem at:

```text
/tmp/<containername>
```

making the encrypted data available.

---

# 3. runPrivateWhisperXonAudioInput.sh

## Purpose

Processes audio recordings stored within an encrypted container using WhisperX and stores the resulting transcript files back inside the same encrypted container.

---

## Activate WhisperX Environment

```bash
eval "$(~/miniconda3/bin/conda shell.bash hook)"
```

Loads Conda into the current shell.

```bash
conda activate whisperx
```

Activates the environment containing:

- WhisperX
- PyTorch
- PyAnnote
- Speaker diarization dependencies

---

## Load Hugging Face Authentication Token

Speaker diarization requires access to PyAnnote models hosted through Hugging Face.

The script loads its token from:

```text
.hf_token
```

located in the same directory as the transcription scripts.

Implementation:

```bash
HF_TOKEN="$(cat "${CURRENTDIR}"/.hf_token | sed 's/[^a-zA-Z0-9_]*//g'"
```

Storing the token separately simplifies credential management and token rotation.

---

## Display Available Containers

If no container name is supplied, the script displays all available encrypted containers before prompting for input.

Implementation:

```bash
echo "Available containers:"
echo "$(basename -a $(ls -1 "${CURRENTDIR}"/PrivateContainers/*.img) | sed 's/\.img//g')"
```

Example output:

```text
Available containers:
Study001
Study002
ProjectABC
```

This reduces selection errors when multiple projects exist.

---

## Obtain Container Name

The user may select a container interactively or provide one on the command line.

---

## Verify Container Exists

```bash
if [ ! -f "${CURRENTDIR}/PrivateContainers/${CONTAINERNAME}.img" ]
```

Verifies that the selected container exists before transcription begins.

If the requested image cannot be found, the script displays an error and exits.

---

## Open Container

The encrypted container is mounted by calling:

```bash
bash ./open_PrivateContainer.sh "${CONTAINERNAME}"
```

The mounted filesystem becomes available at:

```text
/tmp/<containername>
```

---

## Select Output Format

Default output format:

```text
srt
```

Supported formats:

| Format | Description               |
| ------ | ------------------------- |
| srt    | SubRip subtitle file      |
| txt    | Plain text                |
| vtt    | WebVTT subtitle file      |
| json   | JSON transcription output |
| tsv    | Tab-separated output      |

The format may be supplied as the second command-line argument.

---

## Locate Audio Files

Input recordings are read from:

```text
audio_input/
```

inside the mounted container.

```bash
FILES="${DLABTRANSCRIPTION}/audio_input/*"
```

---

## Determine Output Filename

For each recording:

```bash
g=$(basename "$f")
g=${g%.*}.${OUTFORMAT}
```

replaces the original extension with the selected output extension.

Example:

```text
Interview01.wav
       ↓
Interview01.srt
```

---

## Skip Previously Processed Files

```bash
if [[ ! -f "${DLABTRANSCRIPTION}/output/$g" ]]
```

Prevents recordings from being retranscribed if output already exists.

This allows interrupted transcription runs to be resumed safely.

---

## Run WhisperX

Each file is processed using WhisperX with speaker diarization enabled.

Parameters include:

| Option           | Purpose                                     |
| ---------------- | ------------------------------------------- |
| --model large-v2 | Use Whisper large-v2                        |
| --diarize        | Enable speaker diarization                  |
| --hf_token       | Authenticate access to PyAnnote models      |
| --language=nl    | Force Dutch transcription                   |
| --output_dir     | Store output inside the encrypted container |
| --output_format  | Produce selected output type                |

Generated transcripts are written to:

```text
output/
```

inside the encrypted container.

---

## Clean Console Output

After each completed transcription:

```bash
clear
```

is executed to remove WhisperX output from the terminal before the next recording is processed.

This reduces console clutter during large batch runs.

---

## Completion Message

```bash
echo `date` Ready
```

Reports successful completion of processing.

---

## Close Container

```bash
bash "${CURRENTDIR}/close_PrivateContainer.sh" "${CONTAINERNAME}"
```

Unmounts and re-encrypts the container.

This ensures all generated transcripts are returned to encrypted storage.

---

# 4. close_PrivateContainer.sh

## Purpose

Unmounts an encrypted container and removes access to its decrypted contents.

---

## Obtain Container Name

The container may be supplied as an argument or entered interactively.

---

## Verify Container State

```bash
if [ -d "${MOUNTPOINT}/${CONTAINERNAME}" ] && [ -e "/dev/mapper/${CONTAINERNAME}" ]
```

Ensures both a mount directory and device mapper entry exist before cleanup is attempted.

---

## Unmount Filesystem

```bash
sudo umount "${MOUNTPOINT}/${CONTAINERNAME}"
```

Flushes pending writes and detaches the filesystem.

---

## Close LUKS Mapping

```bash
sudo cryptsetup luksClose "${CONTAINERNAME}"
```

Removes the decrypted mapping from:

```text
/dev/mapper/
```

and restores the encrypted state of the volume.

---

## Remove Mount Point

```bash
sudo rmdir "${MOUNTPOINT}/${CONTAINERNAME}"
```

Removes the now-empty mount directory.

---

# 5. DeletePrivateContainer.sh

## Purpose

Securely destroys an encrypted transcription container and all associated data.

The script performs multiple steps intended to make recovery of encrypted content significantly more difficult.

---

## Obtain Container Name

The container may be specified as an argument or entered interactively.

---

## Verify Container Exists

```bash
if [ ! -f "${CONTAINERDIR}/${CONTAINERNAME}.img" ]
```

Ensures that the specified image file exists before deletion begins.

If not, an error is displayed and execution stops.

---

## Prevent Deletion of Open Containers

```bash
if [ -e "/dev/mapper/${CONTAINERNAME}" ]
```

Checks whether the container is currently open.

If the container remains mounted, deletion is refused and the operator is instructed to close it first.

This prevents accidental destruction of active transcription projects.

---

## Confirm Deletion

The script displays the following warnings:

```text
You are about to delete <container>.
This permanently destroys all information in <container>.
THIS CANNOT BE UNDONE!
```

The operator must explicitly enter:

```text
YES
```

before deletion proceeds.

---

## Generate Temporary Encryption Key

```bash
DUMMYPASSWD="$(dd if=/dev/urandom bs=512 count=1 | base64 -)"
```

Generates a cryptographically strong random password.

---

## Destroy Existing Encryption Metadata

```bash
echo -e "${DUMMYPASSWD}" | sudo cryptsetup -q luksFormat --batch-mode "${CONTAINERDIR}/${CONTAINERNAME}.img"
```

Reinitializes the LUKS header with a random password, thereby destroying access to the original encryption keys.

---

## Overwrite Container File

```bash
shred -n 1 -z "${CONTAINERDIR}/${CONTAINERNAME}.img"
```

Performs:

1. One overwrite pass using random data.
2. One overwrite pass using zeros.

---

## Remove Container File

```bash
rm "${CONTAINERDIR}/${CONTAINERNAME}.img"
```

Deletes the image file from disk.

---

## Verify Deletion

```bash
if [ -f "${CONTAINERDIR}/${CONTAINERNAME}.img" ]
```

Performs a final verification check.

If the image still exists, an error message is displayed and execution stops.

---

# 6. close_all_PrivateContainers.sh

## Purpose

Unmounts all open encrypted containers and removes access to their decrypted contents. `close_all_PrivateContainers.sh` will iterate the `close_PrivateContainer.sh` script over all existing containers. This will interrupt all running transcriptions and is for use by administrators only.

---

# Troubleshooting

## Container Not Listed

### Symptoms

A container is expected to exist but does not appear in the available container list.

### Possible Causes

- The container was deleted.
- The container image was moved out of the `PrivateContainers` directory.
- The image file does not use the `.img` extension.
- The container was never created successfully.

### Resolution

Inspect the container storage directory:

```bash
ls -l PrivateContainers/
```

Expected files:

```text
Study001.img
ProjectABC.img
```

Only `.img` files located in `PrivateContainers` are displayed by the container selection mechanisms.

---

## Container Does Not Exist

### Symptoms

```text
Private Container <name> does not exist.
```

### Resolution

Verify:

```bash
ls -l PrivateContainers/
```

and confirm that the requested container name exactly matches an existing `.img` file.

---

## WhisperX Authentication Errors

### Symptoms

```text
Authentication failed
```

or

```text
Access denied
```

### Resolution

Verify that:

```text
.hf_token
```

exists in the script directory and contains a valid Hugging Face token.

Test authentication using:

```bash
huggingface-cli whoami
```

---

## Container Cannot Be Deleted

### Symptoms

```text
Container <name> is open.
Please close container before overwriting it.
```

### Resolution

First close the container:

```bash
bash close_PrivateContainer.sh <container>
```

Then rerun:

```bash
bash DeletePrivateContainer.sh <container>
```

---

## Recovery After Interrupted Transcription

### Resolution

Re-run:

```bash
bash runPrivateWhisperXonAudioInput.sh <container>
```

Files that already have corresponding output in:

```text
output/
```

will automatically be skipped, allowing processing to continue where it stopped.

---

# End-to-End Workflow

```text
CreatePrivateContainer.sh
        ↓
Create encrypted container
        ↓
Copy recordings into audio_input/
        ↓
runPrivateWhisperXonAudioInput.sh
        ↓
Display available containers
        ↓
Open selected container
        ↓
Run WhisperX transcription
        ↓
Store transcripts in output/
        ↓
close_PrivateContainer.sh
        ↓
Retrieve transcription results
        ↓
DeletePrivateContainer.sh (optional)
        ↓
Securely destroy container
```

All source recordings and generated transcript files remain inside encrypted LUKS containers except during the period in which a container is mounted for processing.

----

*This document was generated by Copilot AI and edited by the author.*    
*All programs mentioned were designed and written by the author.*

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright © 2026 R.J.J.H. van Son*
