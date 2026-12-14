FROM pytorch/pytorch:2.11.0-cuda13.0-cudnn9-runtime

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

RUN apt-get update && apt-get install -y \
    --no-install-recommends \
    git curl wget ffmpeg libgl1 libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root

RUN git clone --depth 1 --branch v0.48.0 \
    https://github.com/Comfy-Org/ComfyUI.git

RUN python -m pip freeze | grep -Ei '^(torch|torchvision|torchaudio)==' \
    > /tmp/torch-constraints.txt

RUN python -m pip install \
    -c /tmp/torch-constraints.txt \
    -r /root/ComfyUI/requirements.txt \
    jupyterlab==4.4.3 \
    jupyter-server==2.16.0 \
    jupyter-server-proxy==4.6.1

COPY start.sh /usr/local/bin/latudio-start.sh

RUN chmod +x /usr/local/bin/latudio-start.sh

EXPOSE 8888

CMD ["/bin/bash", "/usr/local/bin/latudio-start.sh"]
