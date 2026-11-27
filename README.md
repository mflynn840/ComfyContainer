# ComfyContainer

ComfyUI is a local, node-based interface for running image-generation workflows. You connect nodes for loading a model, entering prompts, sampling, and saving images. The graph can be edited visually and saved as a reusable workflow. This project runs the UI in Docker, uses an NVIDIA GPU when Docker has NVIDIA Container Toolkit configured, and keeps models, workflows, inputs, and outputs in this folder.

## First start

Requirements: Docker Engine with Compose v2. For practical generation, use an NVIDIA GPU with current drivers and NVIDIA Container Toolkit configured for Docker. The starter checkpoints use about 11 GB of disk space. Downloading them and building the first image may take a while. A CPU smoke-test mode is also available, but it is much slower.

From this directory:

```bash
./install.sh
```

The installer downloads the starter models listed in [`models.tsv`](models.tsv), builds the pinned ComfyUI image, and starts the container. Open **http://localhost:8188**. On subsequent starts use `./run.sh`.

## Generate your first image

1. In ComfyUI, open [`workflows/sdxl-text-to-image.json`](workflows/sdxl-text-to-image.json) with **Workflows → Open** (or drag it into the canvas) and choose `sd_xl_base_1.0.safetensors` in the checkpoint loader.
2. Enter a positive prompt and, optionally, a negative prompt.
3. Click **Queue**. The generated image appears in the preview and is saved under `output/`.
4. Try `v1-5-pruned-emaonly.safetensors` in the checkpoint loader for the smaller SD 1.5 model.

The `workflows/` directory also contains API-format examples for image-to-image, inpainting, and upscaling. Those can be submitted to ComfyUI's `/prompt` API after adding the referenced input image and any required upscaler model. The SDXL graph is the ready-to-open visual workflow.

Use `./run.sh logs` to follow startup or generation logs, `./run.sh status` to check health, `./run.sh shell` for a container shell, `./run.sh stop` to stop the container, and `./run.sh start` to resume it. Images are in `output/`; downloaded weights are in `models/checkpoints/`. Add other compatible model files under `models/` in the appropriate ComfyUI subfolder and refresh the model list or restart the container.

## Commands

`./run.sh cpu` starts a CPU-only profile for testing. `./run.sh update` pulls updated base packages and rebuilds; `./run.sh rebuild` forces a clean image rebuild. `./run.sh models flux` downloads the optional FLUX Schnell profile (large, and subject to its model license). `./run.sh clean-output` removes generated files from `output/` only. Set `NO_BROWSER=1` in `.env` when running on a headless machine.

## Configuration and model use

`models.tsv` and `models-flux.tsv` are editable, tab-separated model manifests. `install.sh` skips files already present and can resume partial downloads. Review each model's license and terms before use; the included weights are distributed under their respective model licenses. ComfyUI is published under its own license, separate from model licenses.

The UI is exposed only on the local host port configured by `COMFYUI_PORT` in `.env` (default `8188`). Do not expose it to an untrusted network without adding appropriate access controls.

## Version-control boundaries

The repository keeps the Docker setup, scripts, manifests, and workflows. `.gitignore` excludes `.env`, downloaded model weights, uploaded inputs, generated outputs, logs, caches, and editor state. `.dockerignore` excludes the same runtime data from image builds. The `.gitkeep` files preserve the empty runtime directories in a fresh checkout.

## Troubleshooting

If the container exits immediately, run `./run.sh logs`; CUDA or insufficient VRAM is the usual cause. If Docker reports that the NVIDIA runtime is unavailable, install NVIDIA Container Toolkit or use `./run.sh cpu` to verify the UI itself. If a workflow says a checkpoint is missing, confirm the filename under `models/checkpoints/` exactly matches the loader value and restart with `./run.sh restart`. The health check is available through `./run.sh status`.
