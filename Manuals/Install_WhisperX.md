Here’s a reliable way to install WhisperX with CUDA support on Ubuntu, based on recent guides:

1. Install system dependencies:

```bash
sudo apt update
sudo apt install -y ffmpeg cuda-toolkit-12-8
```

2. Create and activate a conda environment (recommended to avoid CUDA/pip conflicts):

```bash
conda create -n whisperx python=3.10
conda activate whisperx
```

3. Install PyTorch with CUDA 12.8 support:

```bash
conda install pytorch torchvision torchaudio pytorch-cuda=12.8 -c pytorch -c nvidia`
```

4. Install WhisperX:

```bash
pip install whisperx
```

5. Install additional dependencies for alignment and diarization:

```bash
pip install pyannote.audio
```

6. Test CUDA availability:

```python
python -c "import torch; print(torch.cuda.is\_available())"
```

This should return `True`. If not, reinstall PyTorch with the correct CUDA version [kaanlabs.com](https://kaanlabs.com/run-whisperx-on-nvidia-pascal-gpus/).

If you encounter issues with CUDA versions or PyTorch installation, let me know your exact CUDA version and I can help troubleshoot.


# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2026 R.J.J.H. van Son
