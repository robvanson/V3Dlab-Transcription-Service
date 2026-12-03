#!/bin/bash

# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2026 R.J.J.H. van Son


#eval "$(~/miniforge3/bin/conda shell.bash hook)"
eval "$(~/miniconda3/bin/conda shell.bash hook)"

conda create --name whisperx python=3.10
#conda create --name whisperx python=3.9
conda activate whisperx

# Linux&Windows
conda install pytorch==2.0.0 torchaudio==2.0.0 pytorch-cuda=11.8 -c pytorch -c nvidia

# or use PyPi
#pip install torchaudio

# Mac conda
#conda install pytorch==2.0.0 torchvision==0.15.0 torchaudio==2.0.0 -c pytorch

#pip install git+https://github.com/m-bain/whisperx.git
pip install whisperx

# Get ffmpeg
conda install ffmpeg

