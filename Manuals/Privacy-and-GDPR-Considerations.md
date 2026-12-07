# Privacy and GDPR Considerations Overview

The encrypted WhisperX transcription pipeline was designed to minimize exposure of sensitive audio recordings and transcription data during processing. Audio recordings are stored inside encrypted LUKS container images, processed locally using WhisperX, and all transcription outputs are written back into the same encrypted container. The workflow does not require uploading audio recordings to third-party transcription services.

The system operates on a single-user workstation consisting of:

- A single-user installation of Microsoft Windows 10.

- A single-user installation of WSL2 Linux.

- Local execution of the transcription pipeline.

- Local storage of both source audio and transcription output.

- GDPR-Relevant Design Features

- Data Remains Under Local Control

The transcription workflow does not require transmission of audio recordings to external speech-to-text providers such as:

OpenAI Whisper API
Microsoft Azure Speech Services
Google Speech-to-Text
Amazon Transcribe

Instead, WhisperX runs locally within the WSL2 environment and processes recordings stored on the local workstation. Audio recordings therefore remain under the control of the data controller throughout the transcription process.

This supports compliance with the GDPR principles of:

- Data minimisation (Article 5(1)(c))

- Integrity and confidentiality (Article 5(1)(f))

- Privacy by design (Article 25)

- Encryption at Rest

All project data is stored inside LUKS-encrypted container images. These containers are protected by a user-defined passphrase and remain encrypted whenever they are not actively being processed.

Encryption protects:

- Audio recordings.

- Generated transcripts.

The encrypted storage mechanism contributes to compliance with GDPR Article 32, which requires appropriate technical measures to protect personal data.

## Automatic Re-Encryption After Processing

The transcription script automatically:

- Opens the encrypted container.

- Performs transcription.

- Stores transcription output.

- Closes the encrypted container.

As a result, recordings and transcripts spend minimal time in an accessible state.

## Secure Disposal of Project Data

The system includes a dedicated container destruction script.

Before deletion:

- The encrypted volume must be closed.

- The operator must explicitly confirm deletion.

Deletion consists of:

- Replacing the LUKS header with a randomly generated encryption key.

- Overwriting the container image.

- Removing the image file.

This supports GDPR requirements relating to data retention management and secure disposal of personal data when it is no longer required.

## Windows and WSL2 Data Exposure Practical Security Model

The system runs on:

Windows 10 (single account)
        ↓
WSL2 Linux (single account)

Both environments are controlled by the same user.

From a GDPR perspective, this means:

Windows and WSL2 should not be regarded as separate security domains.
The same user has access to both environments.
Any file accessible within the mounted container is effectively accessible through the workstation account running the process.

The design therefore protects against:

- Theft of container image files.

- Accidental disclosure through copying files.

- Access by other users on a shared system.

- Loss of backup media.

However, it does not protect against the logged-in workstation user, when that user possesses the LUKS passphrase and operates the transcription system.

This is expected behaviour and consistent with the intended operational model.

## Temporary Exposure During Processing

During transcription the encrypted container is mounted under:

`/tmp/<containername>`

Inside WSL2 the audio files and transcripts are available in plaintext while the container remains mounted.

Because:

- Windows contains only a single user account,

- WSL2 contains only a single Linux account,

there are no additional local users who could normally access the mounted data.

Consequently, the privacy risk associated with temporary decryption is limited largely to:

- Malware running under the workstation account.

- Remote compromise of the workstation.

- Physical access to the already-unlocked workstation.

These risks are generally outside the scope of this transcription application and must be mitigated through normal endpoint security measures.

## External Services

### Hugging Face Access

Speaker diarization requires authentication against Hugging Face in order to access PyAnnote models. The system retrieves a token from a local .hf_token file.

The token is used solely to obtain model access.

The audio recordings themselves are processed locally by WhisperX. The transcription pipeline does not upload recordings or transcripts to Hugging Face as part of its normal operation.

## Residual Risks

The following risks remain despite the implemented safeguards:

| Risk                                              | Mitigation                                                          |
| ------------------------------------------------- | ------------------------------------------------------------------- |
| Compromise of the Windows workstation account     | Operating-system security, endpoint protection, patching            |
| Malware running under the logged-in account       | Endpoint detection and antivirus protection                         |
| Exposure while a container is mounted             | Minimise processing time and close containers immediately after use |
| Weak LUKS passphrases                             | Use long, randomly generated passphrases                            |
| Accidental export of transcripts after processing | User procedures and access controls                                 |

## GDPR Assessment

| GDPR Consideration                                        | Assessment                                             |
| --------------------------------------------------------- | ------------------------------------------------------ |
| Data processed locally                                    | Yes                                                    |
| Data encrypted at rest                                    | Yes                                                    |
| Secure deletion available                                 | Yes                                                    |
| Data minimisation                                         | Yes                                                    |
| Third-party transcription provider required               | No                                                     |
| Automatic re-encryption after processing                  | Yes                                                    |
| Controlled access through passphrase-protected containers | Yes                                                    |
| Separation between source audio and transcript storage    | No (both stored in same encrypted container by design) |

Overall, the architecture aligns well with the GDPR principles of confidentiality, integrity, data minimisation, and privacy by design for a single-user research workstation. The primary remaining security boundary is the workstation account itself: once a user has logged into Windows and opened a transcription container, that user has access to both the recordings and the resulting transcripts. Within the stated deployment model of a single-user Microsoft Windows 10 workstation with a single-user WSL2 Linux environment, this is generally an acceptable and expected risk profile.

----

*This document was generated by Copilot AI and edited by the author.*    
*All programs mentioned were designed and written by the author.*

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright © 2026 R.J.J.H. van Son*
