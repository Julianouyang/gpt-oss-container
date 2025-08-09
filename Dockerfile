FROM ollama/ollama:latest

# Install curl for health checks
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

# Copy initialization script
COPY scripts/init-model.sh /usr/local/bin/init-model.sh
RUN chmod +x /usr/local/bin/init-model.sh

# Create a directory for models
RUN mkdir -p /root/.ollama

# Expose the default Ollama port
EXPOSE 11434

# Set environment variables
ENV OLLAMA_HOST=0.0.0.0
ENV OLLAMA_NUM_PARALLEL=4
ENV OLLAMA_MAX_LOADED_MODELS=3

# Default command
CMD ["ollama", "serve"]
