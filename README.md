# Encrypted WhisperX Transcription Pipeline

Secure speech-to-text transcription using WhisperX within LUKS-encrypted containers. Audio recordings and transcription results remain stored inside encrypted container images and are only accessible while a container is mounted. CreatePrivateContainer.sh, open_PrivateContainer.sh, runPrivateWhisperXonAudioInput.sh, close_PrivateContainer.sh, and DeletePrivateContainer.sh together implement the complete lifecycle of a transcription project.

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright (c) 2026 R.J.J.H. van Son*

---

## Features

- LUKS-encrypted storage for audio recordings and transcripts. 【1-32ee40】【2-b10b9b】
- Local transcription using WhisperX. 【3-99e9a7】
- Speaker diarization using PyAnnote. 【3-99e9a7】
- Automatic detection and listing of available transcription containers. 【2-b10b9b】【3-99e9a7】
- Support for resumable transcription runs. Previously generated outputs are skipped automatically. 【3-99e9a7】
- Secure destruction of completed projects. 【5-b8947d】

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

- Hugging Face account with access to the required PyAnnote models. 【3-99e9a7】

### Credentials

Create a file:

```text
.hf_token
```

in the same directory as the scripts.

The file must contain a valid Hugging Face access token. The token is used for PyAnnote speaker diarization models. 【3-99e9a7】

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

【1-32ee40】【2-b10b9b】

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

The script creates an encrypted container with the following internal structure: 【1-32ee40】

```text
audio_input/
output/
```

---

### 2. Open the Container

```bash
bash open_PrivateContainer.sh Study001
```

If no name is supplied, the script displays all available containers before prompting for input. 【2-b10b9b】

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

【2-b10b9b】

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

The container is unmounted and returned to its encrypted state. 【4-b2345c】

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
5. Closes the container. 【3-99e9a7】【2-b10b9b】【4-b2345c】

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

【2-b10b9b】【3-99e9a7】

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
6. Deletes the image file. 【5-b8947d】

Deletion requires typing:

```text
YES
```

and cannot be undone. 【5-b8947d】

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

【1-32ee40】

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

【2-b10b9b】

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

Supported formats: 【3-99e9a7】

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

【4-b2345c】

---

### Delete Container

```bash
bash DeletePrivateContainer.sh Study001
```

【5-b8947d】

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

【1-32ee40】【3-99e9a7】

---

## Output Formats

| Format | Description            |
|--------|------------------------|
| srt    | SubRip subtitles       |
| txt    | Plain text             |
| vtt    | WebVTT subtitles       |
| json   | Structured JSON output |
| tsv    | Tab-separated output   |

【3-99e9a7】

---

## Security Notes

- Audio recordings remain inside an encrypted LUKS container when not actively processed. 【1-32ee40】【2-b10b9b】
- Generated transcripts are stored inside the same encrypted container. 【3-99e9a7】
- Container names are validated before creation to prevent unsafe filenames and device names. 【1-32ee40】
- Containers cannot be deleted while mounted. 【5-b8947d】
- Transcription runs are resumable because existing output files are skipped automatically. 【3-99e9a7】

---

## Troubleshooting

### Container Not Listed

Check that the container image exists:

```bash
ls -l PrivateContainers/
```

Only files with the `.img` extension are displayed by the container selection mechanism. 【2-b10b9b】【3-99e9a7】

---

### Container Does Not Exist

Verify:

```bash
ls -l PrivateContainers/
```

and confirm that the requested container name matches an existing image file. 【2-b10b9b】【3-99e9a7】【5-b8947d】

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

【3-99e9a7】

---

### Interrupted Transcription Run

Simply rerun:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

Files that already have corresponding output files will be skipped automatically. 【3-99e9a7】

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

This workflow provides encrypted storage, local transcription, secure transcript handling, and optional secure destruction of completed projects. 【1-32ee40】【2-b10b9b】【3-99e9a7】【4-b2345c】【5-b8947d】