# KaniTTS-vLLM Docker Image
# High-performance TTS system with vLLM engine and CUDA GPU support

FROM nvidia/cuda:12.9.0-devel-ubuntu24.04

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Set Python to run unbuffered for better logging
ENV PYTHONUNBUFFERED=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    python3.12 \
    python3.12-venv \
    python3.12-dev \
    python3-pip \
    curl \
    git \
    ffmpeg \
    libsndfile1 \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/bin/python3.12 /usr/bin/python3 \
    && ln -sf /usr/bin/python3.12 /usr/bin/python

# Install uv for faster package management
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:$PATH"

# Set working directory
WORKDIR /app

# Copy application code
COPY . .

# Create virtual environment and install dependencies
RUN uv venv /app/.venv --python python3.12

# Activate venv for subsequent commands
ENV VIRTUAL_ENV=/app/.venv
ENV PATH="/app/.venv/bin:$PATH"

# Install Python dependencies
# Note: nemo-toolkit requires transformers==4.53 but we override to 4.57.1 for compatibility
RUN uv pip install --no-cache-dir \
    fastapi \
    uvicorn \
    numpy \
    scipy \
    pydantic

# Install nemo-toolkit with TTS support (includes audio codec)
RUN uv pip install --no-cache-dir "nemo-toolkit[tts]==2.4.0"

# Install vLLM with automatic torch backend detection
RUN uv pip install --no-cache-dir vllm --torch-backend=auto

# Override transformers version for compatibility (required fix)
RUN uv pip install --no-cache-dir "transformers==4.57.1"

# Expose the API port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=120s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Run the TTS server
CMD ["python", "server.py"]
