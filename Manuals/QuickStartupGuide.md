# Quick Start Guide

# Encrypted WhisperX Transcription Pipeline

This guide provides the minimum steps required to create an encrypted container, transcribe recordings, retrieve results, and securely remove the container when the project is complete.

---

# Prerequisites

Before using the system, ensure that:

- Linux LUKS encryption tools (`cryptsetup`) are installed.
- WhisperX has been installed in the Conda environment `whisperx`.
- A valid Hugging Face token has been stored in:

```text
.hf_token
```

in the same directory as the transcription scripts.

- The following scripts are present:

```text
CreatePrivateContainer.sh
open_PrivateContainer.sh
close_PrivateContainer.sh
runPrivateWhisperXonAudioInput.sh
DeletePrivateContainer.sh
```

---

# Step 1: Create a New Transcription Container

Create a new encrypted container:

```bash
bash CreatePrivateContainer.sh
```

You will be prompted for:

```text
Container name
```

and:

```text
Size (GB)
```

Example:

```text
Container name: Study001
Size (GB): 2
```

You will then be asked to create a LUKS passphrase. Remember this passphrase. It will be required whenever the container is opened.

---

# Step 2: Copy Audio Files into the Container

Open the container:

```bash
bash open_PrivateContainer.sh Study001
```

The script will ask for the container passphrase and mount the container at:

```text
/tmp/Study001
```

Copy recordings into:

```text
/tmp/Study001/audio_input/
```

Example:

```bash
cp *.wav /tmp/Study001/audio_input/
```

Supported audio formats depend on WhisperX and ffmpeg but commonly include:

```text
wav
mp3
m4a
flac
ogg
mp4
```

---

# Step 3: Close the Container

After all recordings have been copied:

```bash
bash close_PrivateContainer.sh Study001
```

This:

- unmounts the filesystem,
- removes the device mapping,
- returns the container to its encrypted state.

---

# Step 4: Run Transcription

Start transcription:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

The script will:

1. Open the encrypted container.
2. Process all recordings in `audio_input`.
3. Generate transcripts.
4. Store results in `output`.
5. Close the container automatically.

---

## Selecting a Different Output Format

Default output format:

```text
srt
```

Supported formats:

```text
srt
txt
vtt
json
tsv
```

Example:

```bash
bash runPrivateWhisperXonAudioInput.sh Study001 txt
```

This creates plain-text transcripts instead of subtitle files.

---

# Step 5: Retrieve Transcription Results

Reopen the container:

```bash
bash open_PrivateContainer.sh Study001
```

Results will be located in:

```text
/tmp/Study001/output/
```

Example:

```bash
ls /tmp/Study001/output
```

Copy the results to their final destination:

```bash
cp /tmp/Study001/output/* ~/Transcripts/
```

---

# Step 6: Close the Container

After retrieving the results:

```bash
bash close_PrivateContainer.sh Study001
```

The data is once again stored only in encrypted form.

---

# Step 7: Securely Delete the Container (Optional)

When the project is complete and the recordings are no longer required:

```bash
bash DeletePrivateContainer.sh Study001
```

The script will:

1. Verify the container exists.
2. Verify the container is not currently open.
3. Ask for confirmation.
4. Destroy the encryption metadata.
5. Overwrite the container image.
6. Delete the container file.

You must type:

```text
YES
```

to confirm deletion.

---

# Typical Workflow

```text
CreatePrivateContainer.sh
        ↓
Open container
        ↓
Copy recordings into audio_input/
        ↓
Close container
        ↓
Run transcription
        ↓
Open container
        ↓
Retrieve files from output/
        ↓
Close container
        ↓
Delete container (optional)
```

---

# Useful Commands

## List Available Containers

```bash
ls PrivateContainers/*.img
```

## Open a Container

```bash
bash open_PrivateContainer.sh Study001
```

## Close a Container

```bash
bash close_PrivateContainer.sh Study001
```

## Run Transcription

```bash
bash runPrivateWhisperXonAudioInput.sh Study001
```

## Run Transcription With Text Output

```bash
bash runPrivateWhisperXonAudioInput.sh Study001 txt
```

## Delete a Container

```bash
bash DeletePrivateContainer.sh Study001
```

---

This completes the full lifecycle of an encrypted transcription project, from container creation through transcription and optional secure disposal.
