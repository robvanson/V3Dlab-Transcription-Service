# Secure Transcription Service

## Windows Desktop User Guide

Welcome to the Secure Transcription Service.

This service allows you to securely transcribe audio recordings using local speech recognition while storing all recordings and transcription results inside encrypted containers.

You do **not** need to use Linux or enter commands manually. All tasks can be performed using the desktop shortcuts provided in this folder.

When using this service, you need to supply a name of a container, eg, the project name, a pass-phrase for the container, and the administrator password of WSL2 Linux. You will be asked for these several times.


# Available Shortcuts

| Shortcut | Purpose |
| - | - |
| Create Container | Create a new encrypted transcription container |
| Open Container | Open an existing container and access its contents |
| Run Transcription | Transcribe recordings stored in a container |
| Close Container | Close and re-encrypt an open container |
| Delete Container | Permanently delete a container and all its contents |



# Typical Workflow

```
Create Container  
        ↓  
Open Container  
        ↓  
Copy recordings into audio\_input/  
        ↓  
Close Container  
        ↓  
Run Transcription  
        ↓  
Open Container  
        ↓  
Retrieve files from output/  
        ↓  
Close Container  
        ↓  
Delete Container (optional)
```


# Create Container

Double-click **Create Container**.

You will be asked for:

- Container name

- Size (GB)

- Encryption passphrase

Remember the passphrase. It cannot be recovered.


# Open Container

Double-click **Open Container**.

You will be asked for:

- Container name

- Encryption passphrase

Windows Explorer will automatically open and show the container contents.


# Add Recordings

Copy recordings into:

```
audio\_input
```


# Run Transcription

Double-click **Run Transcription**.

You will be asked for:

- Container name

- Encryption passphrase

The system will automatically transcribe all recordings and store the results in:

```
output
```


# Retrieve Results

Open the container and copy transcript files from:

```
output
```


# Close Container

Double-click **Close Container** and enter the container name.


# Delete Container

Double-click **Delete Container**.

You will be asked for the container name and must type:

```
YES
```

to confirm permanent deletion.

