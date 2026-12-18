# Verwelius 3Dlab Encrypted WhisperX Transcription Pipeline

Secure speech-to-text transcription using WhisperX within LUKS-encrypted containers. Audio recordings and transcription results remain stored inside encrypted container images and are only accessible while a container is mounted. 

- CreatePrivateContainer.sh 
- open_PrivateContainer.sh 
- runPrivateWhisperXonAudioInput.sh 
- close_PrivateContainer.sh
- DeletePrivateContainer.sh

together implement the complete lifecycle of a transcription project.

[GitHub](https://github.com/robvanson/V3Dlab-Transcription-Service)

---

## Features

- LUKS-encrypted storage for audio recordings and transcripts. 
- Local transcription using WhisperX. 
- Speaker diarization using PyAnnote.
- Automatic detection and listing of available transcription containers. 
- Support for resumable transcription runs. Previously generated outputs are skipped automatically. 
- Secure destruction of completed projects. 

---

## Requirements

### Operating System

- Linux
- LUKS / `cryptsetup`
- Device Mapper support

### Software

- Conda
- WhisperX environment named:

```text
whisperx
```

- Hugging Face account with access to the required PyAnnote models.

### Credentials

Create a file:

```text
.hf_token
```

in the same directory as the scripts.

The file must contain a valid Hugging Face access token. The token is used for PyAnnote speaker diarization models. 

---

## Installation Layout

```text
TranscriptionSystem/
├── CreatePrivateContainer.sh
├── open_PrivateContainer.sh
├── close_PrivateContainer.sh
├── runPrivateWhisperXonAudioInput.sh
├── DeletePrivateContainer.sh
├── .hf_token
└── PrivateContainers/
```

Encrypted project containers are stored as:

```text
PrivateContainers/
    Project001.img
    Project002.img
```

---

## Quick Start

### 1. Create an Encrypted Container

```bash
bash CreatePrivateContainer.sh
```

You will be prompted for:

- Container name
- Container size (GB)
- LUKS encryption passphrase

Example:

```text
Container name: Study001
Size (GB): 2
```

The script creates an encrypted container with the following internal structure: 

```text
audio_input/
output/
```

---

### 2. Open the Container

```bash
bash open_PrivateContainer.sh Study001
```

If no name is supplied, the script displays all available containers before prompting for input. 

Example:

```text
Available containers:
Study001
Study002
ProjectABC
```

The container is mounted at:

```text
/tmp/Study001
```

---

### 3. Add Audio Files

Copy recordings into:

```text
/tmp/Study001/audio_input/
```

Example:

```bash
cp *.wav /tmp/Study001/audio_input/
```

---

### 4. Close the Container

```bash
bash close_PrivateContainer.sh Study001
```

The container is unmounted and returned to its encrypted state. 

---

### 5. Run Transcription

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

The script automatically:

1. Opens the container.
2. Loads the Hugging Face token.
3. Processes all recordings in `audio_input`.
4. Stores transcripts in `output`.
5. Closes the container. 

---

### 6. Retrieve Results

Open the container again:

```bash
bash open_PrivateContainer.sh Study001
```

Results will be available in:

```text
/tmp/Study001/output/
```

Example:

```bash
cp /tmp/Study001/output/* ~/Transcripts/
```

---

### 7. Delete the Container (Optional)

After a project has been completed and archived:

```bash
bash DeletePrivateContainer.sh Study001
```

The script:

1. Confirms the container exists.
2. Checks that the container is not mounted.
3. Requests confirmation.
4. Rewrites the LUKS header with a random key.
5. Overwrites the container file.
6. Deletes the image file.

Deletion requires typing:

```text
YES
```

and cannot be undone. 

---

### 8. Close ALL Containers (administrator only)

```bash
bash close_all_PrivateContainers.sh
```

All open containers are unmounted and returned to their encrypted state. Running this command will interrupt all running transcriptions. This option is meant to close all containers not propperly closed. This script is only for use by administrators of the service, eg, as part of a periodic clean-up of services.

---

## Usage

### Create Container

```bash
bash CreatePrivateContainer.sh [container_name] [size_gb]
```

Examples:

```bash
bash CreatePrivateContainer.sh
bash CreatePrivateContainer.sh Study001
bash CreatePrivateContainer.sh Study001 2
```

---

### Open Container

```bash
bash open_PrivateContainer.sh [container_name]
```

Examples:

```bash
bash open_PrivateContainer.sh
bash open_PrivateContainer.sh Study001
```

---

### Run Transcription

Default output format:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

Custom output format:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001 txt
```

Supported formats: 

```text
srt
txt
vtt
json
tsv
```

---

### Close Container

```bash
bash close_PrivateContainer.sh Study001
```

---

### Delete Container

```bash
bash DeletePrivateContainer.sh Study001
```

---

## Container Structure

Mounted containers always contain:

```text
audio_input/
output/
```

### audio_input

Place recordings here before running transcription.

Example:

```text
audio_input/
├── interview01.wav
├── interview02.wav
└── interview03.wav
```

### output

Transcription results are written here.

Example:

```text
output/
├── interview01.srt
├── interview02.srt
└── interview03.srt
```

---

## Output Formats

| Format | Description            |
| ------ | ---------------------- |
| srt    | SubRip subtitles       |
| txt    | Plain text             |
| vtt    | WebVTT subtitles       |
| json   | Structured JSON output |
| tsv    | Tab-separated output   |

---

## Security Notes

- Audio recordings remain inside an encrypted LUKS container when not actively processed. 
- Generated transcripts are stored inside the same encrypted container. 
- Container names are validated before creation to prevent unsafe filenames and device names. 
- Containers cannot be deleted while mounted. 
- Transcription runs are resumable because existing output files are skipped automatically. 

---

## Troubleshooting

### Container Not Listed

Check that the container image exists:

```bash
ls -l PrivateContainers/
```

Only files with the `.img` extension are displayed by the container selection mechanism. 

---

### Container Does Not Exist

Verify:

```bash
ls -l PrivateContainers/
```

and confirm that the requested container name matches an existing image file. 

---

### Hugging Face Authentication Errors

Verify that:

```text
.hf_token
```

exists and contains a valid token.

Test authentication:

```bash
huggingface-cli whoami
```

---

### Interrupted Transcription Run

Simply rerun:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

Files that already have corresponding output files will be skipped automatically. 

---

## Workflow Overview

```text
CreatePrivateContainer.sh
        ↓
Copy recordings into audio_input/
        ↓
runPrivateWhisperXonAudioInput.sh
        ↓
WhisperX transcription
        ↓
Retrieve transcripts from output/
        ↓
DeletePrivateContainer.sh (optional)
```

This workflow provides encrypted storage, local transcription, secure transcript handling, and optional secure destruction of completed projects. 

----

### Further information:

- [Quick Startup Guide](Manuals/QuickStartupGuide.md)   
- [README Windows Desktop/WSL2 Users](Manuals/README_Windows_Desktop_Users.md)    
- [Privacy and GDPR Considerations](Manuals/Privacy-and-GDPR-Considerations.md)    
- [Security and GDPR overview encrypted WhisperX transcription system](Manuals/Security-and-GDPR-overview-encrypted-whisperx-transcription-system.md)   
- [GDPR Limitations and Caveats](Manuals/GDPR-Limitations-and-Caveats.md)    
- [Script internal workings for maintenance](Manuals/Script-internal-workings-for-maintenance.md)    
- [Install WhisperX in Bash](Manuals/Install_WhisperX.md)    

-----

*This README was generated by Copilot AI and edited by the author.*    
*All programs mentioned were designed and written by the author.*

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright © 2026 R.J.J.H. van Son*
