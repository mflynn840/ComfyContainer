FROM pytorch/pytorch:2.7.1-cuda12.6-cudnn9-runtime

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

ARG COMFYUI_REF=7c78b5641ab2d6cb7f7766a183a8a43a59de0a8b
RUN apt-get update && apt-get install -y --no-install-recommends build-essential git ffmpeg curl libgl1 libglib2.0-0 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN git clone https://github.com/Comfy-Org/ComfyUI.git /opt/ComfyUI && \
    cd /opt/ComfyUI && git checkout "${COMFYUI_REF}" && \
    pip install -r /opt/ComfyUI/requirements.txt

WORKDIR /opt/ComfyUI
EXPOSE 8188
CMD ["python", "main.py", "--listen", "0.0.0.0", "--port", "8188"]
