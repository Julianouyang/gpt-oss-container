# GPT-OSS-20B Ollama Container

This repository contains Docker configuration to deploy the GPT-OSS-20B model using Ollama in a containerized environment with GPU support.

## Prerequisites

- Docker with GPU support (nvidia-docker2)
- NVIDIA GPU with sufficient VRAM (GPT-OSS-20B requires ~20GB+ VRAM)
- Docker Compose v2+

### Installing Docker GPU Support

```bash
# Install nvidia-docker2
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update && sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker
```

## Quick Start

1. Clone this repository:
```bash
git clone <your-repo-url>
cd gpt-oss-container
```

2. Start the services:
```bash
docker compose up -d
```

3. Wait for the model to download (this may take 10-30 minutes depending on your internet connection):
```bash
docker compose logs -f model-init
```

4. Test the model:
```bash
curl -X POST http://localhost:8050/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-oss:20b",
    "prompt": "What is the meaning of life?",
    "stream": false
  }'
```

## Services

### Ollama Server
- **Container**: `ollama`
- **Port**: `8050` (mapped to internal port 11434)
- **GPU**: NVIDIA GPU support enabled
- **Health Check**: Checks `/api/tags` endpoint every 30 seconds

### Model Initialization
- **Container**: `ollama-model-init`
- **Purpose**: Downloads the gpt-oss:20b model on first run
- **Behavior**: Runs once and exits after model download

## Configuration

### Environment Variables

- `OLLAMA_NUM_PARALLEL=4` - Number of parallel requests
- `OLLAMA_MAX_LOADED_MODELS=3` - Maximum models to keep in memory

### GPU Configuration

The compose file is configured for NVIDIA GPUs. Modify the `deploy.resources.reservations.devices` section if needed.

## Usage Examples

### Chat Completion
```bash
curl -X POST http://localhost:8050/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-oss:20b",
    "prompt": "Explain quantum computing in simple terms",
    "stream": false
  }'
```

### Streaming Response
```bash
curl -X POST http://localhost:8050/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-oss:20b",
    "prompt": "Write a short story about AI",
    "stream": true
  }'
```

### Using Python
```python
import requests

response = requests.post('http://localhost:8050/api/generate',
    json={
        'model': 'gpt-oss:20b',
        'prompt': 'Hello, how are you?',
        'stream': False
    })

print(response.json()['response'])
```

## Monitoring

### Check Service Status
```bash
docker compose ps
```

### View Logs
```bash
# Ollama server logs
docker compose logs ollama

# Model initialization logs
docker compose logs model-init
```

### Check Available Models
```bash
curl http://localhost:8050/api/tags
```

## Troubleshooting

### Common Issues

1. **GPU Not Detected**
   - Verify nvidia-docker2 is installed
   - Check `nvidia-smi` works on host
   - Restart Docker daemon

2. **Model Download Fails**
   - Check internet connectivity
   - Verify sufficient disk space (model is ~20GB)
   - Check Ollama logs for errors

3. **Out of Memory**
   - Reduce `OLLAMA_MAX_LOADED_MODELS`
   - Ensure GPU has sufficient VRAM
   - Close other GPU applications

### Health Checks

The Ollama service includes health checks. Check status with:
```bash
docker compose ps ollama
```

## Cleanup

To stop and remove all containers:
```bash
docker compose down
```

To also remove the model data volume:
```bash
docker compose down -v
```

## API Documentation

For complete API documentation, visit: https://github.com/ollama/ollama/blob/main/docs/api.md
