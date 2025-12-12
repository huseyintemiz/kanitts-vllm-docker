  Check health:
  curl http://localhost:8000/health

  Generate speech (WAV file):
  curl -X POST http://localhost:8000/v1/audio/speech \
    -H "Content-Type: application/json" \
    -d '{"input": "Hello, this is a test.", "voice": "andrew"}' \
    --output test.wav

  Generate speech (streaming SSE):
  curl -X POST http://localhost:8000/v1/audio/speech \
    -H "Content-Type: application/json" \
    -d '{"input": "Hello, this is a test.", "voice": "andrew", "stream_format": 
  "sse"}'

  With different voice (katie):
  curl -X POST http://localhost:8000/v1/audio/speech \
    -H "Content-Type: application/json" \
    -d '{"input": "Hello, this is a test.", "voice": "katie"}' \
    --output test_katie.wav





    docker compose down

    # from cache
    docker compose build
    
    #from scratch
    docker compose build --no-cache
    
    docker compose up
