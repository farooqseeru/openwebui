export CORS_ALLOW_ORIGIN="http://localhost:5173;http://localhost:8080"

# Qdrant Vector Database Configuration
export VECTOR_DB="qdrant"
export QDRANT_URI="http://localhost:6333"

PORT="${PORT:-8080}"
uvicorn open_webui.main:app --port $PORT --host 0.0.0.0 --forwarded-allow-ips '*' --reload
