#!/bin/bash

# Wait for Ollama server to be ready
echo "Waiting for Ollama server to be ready..."
while ! curl -f http://ollama:11434/api/tags >/dev/null 2>&1; do
    echo "Ollama server not ready, waiting 5 seconds..."
    sleep 5
done

echo "Ollama server is ready!"

# Check if gpt-oss-20b model is already available
if ollama list | grep -q "gpt-oss:20b"; then
    echo "gpt-oss-20b model is already downloaded."
else
    echo "Downloading gpt-oss:20b model..."
    ollama pull gpt-oss:20b
    echo "Model download complete!"
fi

# Verify the model is working
echo "Testing model response..."
echo "What is 2+2?" | ollama run gpt-oss:20b

echo "Model initialization complete!"
