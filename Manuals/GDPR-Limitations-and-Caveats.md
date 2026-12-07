# GDPR Limitations and Caveats

The security and privacy measures implemented by this transcription pipeline substantially reduce the risk of unauthorized disclosure of personal data, but they do not by themselves guarantee GDPR compliance. GDPR compliance depends not only on technical safeguards but also on governance, legal basis, operational procedures, and organizational controls.

The following limitations and caveats should be considered.

## The System Does Not Establish a Legal Basis for Processing

The transcription platform is a technical tool. It does not provide a lawful basis for processing personal data under GDPR Article 6, nor does it address additional requirements for special category data under Article 9.

The data controller remains responsible for establishing and documenting an appropriate legal basis, for example:

- Explicit consent.

- Scientific or historical research purposes.

- Performance of a contract.

- Legitimate interests.

- Public interest tasks.

The existence of encrypted storage does not remove these obligations.

## Encryption Does Not Constitute Anonymisation

Recordings and transcripts stored in encrypted containers remain personal data.

The LUKS encryption mechanism is a security measure, not an anonymisation technique.

As soon as a container is opened:

- voices remain identifiable,

- names may remain present,

- transcripts may contain directly identifiable information,

- transcripts may contain indirectly identifying contextual information.

Consequently, GDPR obligations continue to apply even when recordings are stored in encrypted form.

## The Logged-In User Has Full Access

The security model assumes a single-user workstation.

Once:

- the Windows account is unlocked,

- the Linux environment is accessible,

- and a container has been opened,

the operator has access to all recordings and transcripts stored within that container.

The system protects primarily against:

- disk theft,

- accidental file disclosure,

- unauthorized access by other users,

- exposure through backups.

It does not protect against misuse by the authorized workstation user.

This means the system should not be viewed as a substitute for:

- user training,

- confidentiality agreements,

- organizational policies,

- access governance.

- Windows and WSL2 Do Not Form Separate Security Domains

## Architecture

The architecture uses:

Windows 10
        ↓
WSL2 Linux

on the same workstation.

Although encryption and transcription occur within WSL2, both environments are controlled by the same Windows user account.

Consequently:

- WSL2 should not be considered an isolated processing environment;

- compromise of the Windows account may expose data processed within WSL2;

- malware executing under the Windows user context may potentially gain access to mounted transcription containers.

The effective security boundary is therefore the workstation itself, not the boundary between Windows and WSL2.

## Data Is Exposed While Containers Are Mounted

During processing, containers are mounted in plaintext form:

/tmp/<containername>

for WhisperX processing.

During this period:

- recordings are accessible to processes running under the workstation user account;

- transcripts are accessible as they are generated;

- encryption at rest is temporarily suspended.

The system minimizes this exposure by automatically closing containers after transcription completes, but it cannot eliminate exposure during active processing.

## The System Does Not Provide Comprehensive Audit Logging

The scripts do not currently maintain an audit trail documenting:

- who accessed a container,

- when a container was opened,

- when data was exported,

- when transcripts were viewed,

- when data was deleted,

- which files were transcribed.

Organizations operating under strict audit requirements may need supplementary controls or operational procedures.

## The System Does Not Implement Role-Based Access Control

The current implementation assumes a single operator.

The system does not provide:

- user separation,

- role-based access control,

- approval workflows,

- delegated permissions,

- multi-user authorization.

If deployed in a multi-user environment, additional controls would be required.

## Data Export Falls Outside Container Protection

Once transcripts are copied from:

`output/`

to another location, they are no longer protected by the encrypted container unless that destination is itself encrypted.

Examples include:

- network drives,

- email attachments,

- SharePoint libraries,

- research data repositories,

- unencrypted local folders.

Appropriate controls remain necessary after export.

## Backup Copies Must Be Considered Separately

The deletion workflow securely destroys the container image used by the transcription system.

However, deletion does not affect:

- workstation backups,

- OneDrive synchronization history,

- SharePoint copies,

- institutional backup systems,

- exported transcripts stored elsewhere.

Data retention and deletion policies must consider all copies of the data, not only the original encrypted container.

## Metadata Remains Potentially Sensitive

Even where transcript contents are pseudonymised, metadata may still contain personal information.

Examples include:

- project names,

- filenames,

- participant identifiers,

- folder structures,

- timestamps.

Such information may still qualify as personal data under GDPR and should be treated accordingly.

## Accuracy and Data Subject Rights Remain the Controller's Responsibility

WhisperX generates automated transcriptions.

The system does not guarantee:

- transcription accuracy,

- speaker identification accuracy,

- correct diarization,

- correct attribution of statements.

Where transcripts are used for research, legal, or clinical purposes, appropriate validation procedures should be established.

Similarly, the platform does not itself implement mechanisms supporting:

- access requests,

- rectification,

- erasure requests,

- portability requests,

- objection handling.

These remain responsibilities of the data controller.

## Cross-Border and Third-Party Considerations

The transcription process itself runs locally. Audio recordings are not uploaded to cloud transcription services during normal operation.

However, the solution depends on access to Hugging Face hosted PyAnnote models for speaker diarization.

Organizations conducting DPIAs (Data Protection Impact Assessments) should evaluate:

- whether external model access constitutes an organizational concern;

- network connectivity policies;

- software supply chain requirements;

- institutional information security requirements.

## Summary

The system implements several strong GDPR-supporting technical measures:

- Local transcription processing.

- Encryption at rest using LUKS.

- Secure container destruction.

- Automatic re-encryption after processing.

- Storage of transcripts within encrypted containers.

However, these safeguards should be viewed as risk-reduction measures rather than proof of GDPR compliance. Compliance remains dependent on:

- an appropriate legal basis for processing,

- data governance procedures,

- retention policies,

- access management,

- organizational security controls,

- fulfilment of data-subject rights,

- researcher and operator training.

The most important practical caveat is that, within the described single-user Windows 10 / WSL2 deployment, the workstation user is the effective trust boundary. Once that user has access to the workstation and opens a container, the recordings and transcripts are available in plaintext for processing.

----

*This document was generated by Copilot AI and edited by the author.*    
*All programs mentioned were designed and written by the author.*

*SPDX-License-Identifier: AGPL-3.0-or-later
Copyright © 2026 R.J.J.H. van Son*
