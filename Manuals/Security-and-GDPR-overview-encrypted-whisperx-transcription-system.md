## Security and GDPR Overview: Encrypted WhisperX Transcription System

**Audience:** Privacy officers, security personnel, information governance staff, and IT administrators

**Basis:** Description of System, Maintenance Documentation, and current implementation of the encrypted WhisperX transcription workflow

**Status:** Overview of the system as currently implemented

---

## 1. Purpose and Scope

The system is a local speech-to-text transcription workflow built around five shell scripts that manage LUKS-encrypted containers.

Audio recordings (for example research interviews, focus groups, or clinical conversations) and their WhisperX transcripts are kept inside encrypted container images throughout their lifecycle:

- Container creation
- Data import
- Transcription
- Storage
- Retrieval
- Secure destruction

The purpose of this document is to describe the security and privacy properties of the system, explain how it supports GDPR compliance, and identify residual risks and operational considerations.

---

## 2. System Overview

| Component                         | Role                                                                                                                       |
| --------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| CreatePrivateContainer.sh         | Creates a new LUKS-encrypted container image (maximum size 10 GB) and initializes the required directory structure         |
| open_PrivateContainer.sh          | Displays available transcription containers, opens the selected container, and mounts it under `/tmp/<containername>`      |
| runPrivateWhisperXonAudioInput.sh | Runs WhisperX transcription and speaker diarization locally; transcripts are written back into the encrypted container     |
| close_PrivateContainer.sh         | Unmounts and closes a container, returning all stored data to an encrypted state                                           |
| close_all_PrivateContainers.sh    | Unmounts and closes all open containers, returning all stored data to their encrypted state. *For administrator use only.* |
| DeletePrivateContainer.sh         | Securely destroys a transcription container through cryptographic key destruction, overwrite, deletion, and verification   |

Each transcription project is stored inside a separate encrypted container image.

The container structure is:

```text
audio_input/
output/
```

where:

- `audio_input/` contains source recordings
- `output/` contains generated transcripts

---

## 3. Operational Context

### System Architecture

The workflow operates on a single-user workstation consisting of:

```text
Windows 10
    ↓
WSL2 Linux
    ↓
Encrypted LUKS Container
    ↓
WhisperX Transcription
```

The deployment environment has the following characteristics:

- One Windows user account.
- One WSL2 Linux account.
- Local execution of all transcription tasks.
- Local storage of recordings and transcripts.
- No shared multi-user environment.

The Windows and WSL2 environments should be viewed as a single security domain because both are controlled by the same authenticated workstation user.

---

## 4. Security Controls

### 4.1 Encryption at Rest

All recordings and generated transcripts are stored inside LUKS-encrypted container images.

Key characteristics:

- Containers remain encrypted whenever they are not mounted.
- Only encrypted image files exist on disk during normal storage.
- Container passphrases are entered interactively by the operator.
- Passphrases are never stored by the workflow scripts.
- Containers cannot be overwritten while open.
- Containers cannot be deleted while open.

This provides protection against:

- Disk theft.
- Accidental disclosure of container files.
- Exposure through backups of container images.
- Access by unauthorized users on shared storage systems.

---

### 4.2 Container Name Validation

Container names are validated before creation.

Validation rules include:

- Only alphanumeric characters, periods (`.`), underscores (`_`), and hyphens (`-`) are permitted.
- Container names may not begin with `_` or `-`.
- Container names are restricted to 255 characters.

These controls reduce the possibility of:

- Filename manipulation.
- Command-line parsing issues.
- Device mapper naming conflicts.
- Mount-point injection issues.

---

### 4.3 Local-Only Processing

The transcription workflow processes recordings entirely on the local workstation.

WhisperX, PyTorch, and PyAnnote execute within the local WSL2 environment.

The workflow does not require:

- OpenAI Whisper API
- Microsoft Azure Speech
- Google Speech-to-Text
- Amazon Transcribe

No audio recordings or generated transcripts are transmitted to external transcription providers.

---

### 4.4 Hugging Face Access

Speaker diarization requires PyAnnote models hosted by Hugging Face.

Authentication is performed using a locally stored access token:

```text
.hf_token
```

The token is read from local storage during execution.

The token is used solely for model access.

Audio recordings and generated transcripts are not uploaded to Hugging Face as part of the normal transcription workflow.

---

### 4.5 Automatic Container Closure

The transcription script automatically:

1. Opens the encrypted container.
2. Processes all recordings.
3. Stores transcript output.
4. Closes the encrypted container.

This minimizes the amount of time that recordings and transcripts remain available in decrypted form.

---

### 4.6 Secure Destruction

The system includes a dedicated destruction workflow implemented by:

```text
DeletePrivateContainer.sh
```

Deletion consists of:

1. Verification that the container exists.
2. Verification that the container is not currently open.
3. Explicit operator confirmation.
4. Reinitialization of the LUKS header using a cryptographically random key.
5. Overwriting the container image.
6. File removal.
7. Verification that deletion succeeded.

Because the encryption header is destroyed before overwrite operations begin, access to the original encrypted data becomes impossible even before file deletion is completed.

---

### 4.7 Resilient Processing

The transcription workflow is restartable.

Files that already have corresponding output files are skipped automatically.

Benefits:

- Interrupted jobs can be resumed.
- Duplicate processing is avoided.
- Containers remain mounted only for the time required to process new recordings.

---

## 5. GDPR Analysis

### 5.1 Data Minimization and Storage Limitation

The design supports the GDPR principles of data minimization and storage limitation through:

- Project-specific containers.
- Separation of projects into independent encrypted datasets.
- Optional secure destruction of completed projects.
- Storage of source recordings and transcripts within the same encrypted container.

The maximum container size of 10 GB also places an upper bound on project data volume.

---

### 5.2 Integrity and Confidentiality

The system implements several technical measures supporting GDPR Articles 5(1)(f) and 32:

- Encryption at rest through LUKS.
- Local processing of recordings.
- Explicit lifecycle management through controlled open/close operations.
- Input validation.
- Secure deletion capability.

These measures are particularly relevant for:

- Research interviews.
- Clinical recordings.
- Focus groups.
- Other recordings containing personal or special-category data.

---

### 5.3 Lawful Basis

The system provides technical safeguards only.

The workflow does not itself establish:

- A lawful basis for processing.
- Consent management.
- Research ethics approval.
- Participant information management.
- Record of Processing Activities (ROPA).

These remain responsibilities of the data controller and the project team.

---

### 5.4 Data Subject Rights

The system supports secure deletion but does not directly implement:

- Access request procedures.
- Rectification procedures.
- Data portability procedures.
- Restriction-of-processing procedures.

Organizational processes remain necessary to address these rights.

---

### 5.5 International Data Transfers

Under normal operation:

- Audio recordings remain on the local workstation.
- Transcripts remain on the local workstation.
- No personal data is transferred to external transcription services.

The only external dependency is retrieval of PyAnnote models from Hugging Face.

No audio recordings are transmitted as part of this process.

---

## 6. GDPR Limitations and Caveats

### Encryption Is Not Anonymisation

The recordings and transcripts remain personal data.

Encryption protects confidentiality but does not remove GDPR obligations.

When a container is opened:

- Voices remain identifiable.
- Speakers may remain identifiable.
- Transcripts may contain names and contextual information.

The data therefore remains subject to GDPR.

---

### The Logged-In User Has Full Access

The design assumes a trusted operator.

Once:

- Windows is unlocked,
- WSL2 is accessible,
- and the container has been opened,

the workstation user has access to the decrypted recordings and transcripts.

This is expected behaviour and consistent with the intended single-user operating model.

---

### Windows and WSL2 Are Not Separate Security Domains

Although transcription occurs inside WSL2, both Windows and WSL2 are controlled by the same user account.

A compromise of the Windows workstation may expose information processed within WSL2.

The effective security boundary is therefore the workstation itself.

---

### Containers Are Decrypted During Processing

While mounted:

```text
/tmp/<containername>
```

contains plaintext recordings and transcripts.

The workflow reduces this exposure by automatically closing containers after processing, but exposure during active transcription cannot be eliminated.

---

### Exported Data Is Outside Container Protection

Once transcripts are copied outside the encrypted container, they are no longer protected by the container's encryption.

Additional controls may be required for:

- Local folders.
- OneDrive.
- SharePoint.
- Institutional network storage.
- Research repositories.

---

### Backup Copies Require Separate Consideration

Deleting a container only removes:

```text
PrivateContainers/<container>.img
```

It does not affect:

- Backup systems.
- OneDrive version history.
- SharePoint versions.
- Exported transcripts.
- Email attachments.

Retention and deletion procedures must address these locations separately.

---

### No Built-In Audit Logging

The workflow produces console output only.

It does not currently maintain:

- Access logs.
- Deletion logs.
- Operator activity records.
- Project audit trails.

Where accountability or auditability is required, logging should be implemented outside this system.

---

## 7. Deployment-Specific Considerations

### VFAT Filesystem

Containers are mounted using VFAT with permissive mount options.

The design decision was made to facilitate movement of data between:

- Windows 10
- WSL2 Linux

within a single-user environment.

In shared multi-user environments, a filesystem supporting UNIX file permissions would provide stronger access controls. In multi-user environment a virtualized solution running the transcription service inside Linux Containers would likely be preferable.

---

### Mount Location

Containers are mounted under:

```text
/tmp/<containername>
```

The deployment context is a single-user workstation.

Consequently, the privacy exposure associated with use of `/tmp` is significantly reduced compared with a shared Linux server.

---

### Single-Pass Overwrite

Deletion uses:

```text
shred -n 1 -z
```

combined with prior destruction of the LUKS header.

For traditional magnetic hard disks, this is considered appropriate.

The primary security mechanism remains cryptographic destruction of the encryption keys rather than physical overwrite alone.

---

### No Key Recovery

The system intentionally provides no key escrow or recovery mechanism.

Consequences:

- Forgotten passphrases result in permanent loss of access.
- Secure deletion is irreversible.
- Backup and retention remain project responsibilities.

---

## 8. Summary Assessment

The system implements a layered approach to confidentiality and data protection:

- LUKS encryption at rest.
- Local-only transcription processing.
- Controlled container lifecycle management.
- Container name validation.
- Automatic re-encryption after processing.
- Cryptographically secure destruction of project containers.

For GDPR purposes, the architecture directly supports:

- Integrity and confidentiality (Article 5(1)(f)).
- Security of processing (Article 32).
- Storage limitation (Article 5(1)(e)).
- Erasure and data disposal processes (Article 17).

The most important residual considerations are:

1. Decrypted exposure while a container is mounted.
2. Lack of built-in audit logging.
3. Dependence on workstation security.
4. Management of exported transcripts outside encrypted containers.
5. Organizational responsibilities regarding lawful basis, retention, and data-subject rights.

Within its intended deployment model of a single-user Windows 10 workstation running a single-user WSL2 Linux environment, the system provides a strong privacy and security posture for local transcription of sensitive recordings while remaining operationally simple for research projects.

----

*This document was generated by Copilot AI and edited by the author.*    
*All programs mentioned were designed and written by the author.*

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright © 2026 R.J.J.H. van Son*
