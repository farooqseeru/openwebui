# MoHRE LegalAI - Vector Database Setup Guide

## Self-Hosted Vector Database Options

This guide covers **self-hosted only** vector databases for MoHRE LegalAI.

---

## 🌟 Option 1: Qdrant (RECOMMENDED)

### Why Qdrant?
- ✅ Production-ready and highly scalable
- ✅ Built-in Web UI for management
- ✅ Excellent performance with HNSW algorithm
- ✅ Easy Docker deployment
- ✅ Perfect for enterprise use

### Setup Steps:

#### 1. Start Qdrant Server

**Using the provided docker-compose file:**
```bash
cd /Users/farooqseeru/OPENWEB_UI_Custom/open-webui
docker-compose -f docker-compose.qdrant.yml up -d
```

**Or manually with Docker:**
```bash
docker run -d \
  --name mohre-qdrant \
  -p 6333:6333 \
  -p 6334:6334 \
  -v $(pwd)/qdrant_data:/qdrant/storage \
  qdrant/qdrant:latest
```

#### 2. Verify Qdrant is Running
```bash
# Check status
curl http://localhost:6333/

# Should return: {"title":"qdrant - vector search engine","version":"..."}

# Access Web UI
open http://localhost:6333/dashboard
```

#### 3. Configure Open WebUI

**Option A: Using environment variables in backend/dev.sh**
```bash
# Add these lines
export VECTOR_DB="qdrant"
export QDRANT_URL="http://localhost:6333"
```

**Option B: Using .env file (if you have one)**
```bash
VECTOR_DB=qdrant
QDRANT_URL=http://localhost:6333
```

#### 4. Restart Backend
```bash
cd backend
./dev.sh
```

### Management:
- **Web UI**: http://localhost:6333/dashboard
- **API Docs**: http://localhost:6333/docs
- **Data Location**: `./qdrant_data/` directory

---

## 🐘 Option 2: PGVector (PostgreSQL)

### Why PGVector?
- ✅ Leverage existing PostgreSQL infrastructure
- ✅ ACID compliance
- ✅ Familiar SQL interface
- ✅ Great for PostgreSQL users

### Setup Steps:

#### 1. Start PostgreSQL with PGVector

**Using Docker:**
```bash
docker run -d \
  --name mohre-postgres \
  -e POSTGRES_PASSWORD=mohre_secure_password \
  -e POSTGRES_DB=mohre_vectordb \
  -p 5432:5432 \
  -v $(pwd)/pgvector_data:/var/lib/postgresql/data \
  ankane/pgvector:latest
```

**Docker Compose (create docker-compose.pgvector.yml):**
```yaml
version: '3.8'

services:
  postgres:
    image: ankane/pgvector:latest
    container_name: mohre-postgres
    environment:
      POSTGRES_DB: mohre_vectordb
      POSTGRES_USER: mohre_user
      POSTGRES_PASSWORD: mohre_secure_password
    ports:
      - "5432:5432"
    volumes:
      - ./pgvector_data:/var/lib/postgresql/data
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U mohre_user -d mohre_vectordb"]
      interval: 10s
      timeout: 5s
      retries: 5
```

#### 2. Verify PostgreSQL is Running
```bash
# Test connection
docker exec -it mohre-postgres psql -U mohre_user -d mohre_vectordb -c "SELECT version();"
```

#### 3. Configure Open WebUI
```bash
export VECTOR_DB="pgvector"
export PGVECTOR_DB_URL="postgresql://mohre_user:mohre_secure_password@localhost:5432/mohre_vectordb"
```

#### 4. Restart Backend

### Management:
```bash
# Connect to database
docker exec -it mohre-postgres psql -U mohre_user -d mohre_vectordb

# View collections
\dt

# Query vectors
SELECT * FROM embeddings LIMIT 10;
```

---

## 🔮 Option 3: ChromaDB HTTP Server

### Why ChromaDB Server?
- ✅ Easy upgrade from embedded mode
- ✅ Lightweight and simple
- ✅ Your existing data is compatible
- ✅ No data migration needed

### Setup Steps:

#### 1. Install and Start ChromaDB Server

**Option A: Using Python**
```bash
# Install
pip install chromadb

# Start server
chroma run --host 0.0.0.0 --port 8000 --path ./chroma_data
```

**Option B: Using Docker**
```bash
docker run -d \
  --name mohre-chromadb \
  -p 8000:8000 \
  -v $(pwd)/chroma_data:/chroma/chroma \
  chromadb/chroma:latest
```

**Docker Compose (create docker-compose.chromadb.yml):**
```yaml
version: '3.8'

services:
  chromadb:
    image: chromadb/chroma:latest
    container_name: mohre-chromadb
    ports:
      - "8000:8000"
    volumes:
      - ./chroma_data:/chroma/chroma
    environment:
      - IS_PERSISTENT=TRUE
      - ANONYMIZED_TELEMETRY=FALSE
    restart: unless-stopped
```

#### 2. Migrate Existing Data (Optional)
```bash
# Copy your existing ChromaDB data
cp -r backend/data/vector_db/* ./chroma_data/
```

#### 3. Configure Open WebUI
```bash
export VECTOR_DB="chroma"
export CHROMA_HTTP_HOST="localhost"
export CHROMA_HTTP_PORT="8000"
export CHROMA_HTTP_SSL="false"
```

#### 4. Restart Backend

---

## ⚙️ Configuration Reference

### Environment Variables by Database

#### Qdrant:
```bash
VECTOR_DB=qdrant
QDRANT_URL=http://localhost:6333
```

#### PGVector:
```bash
VECTOR_DB=pgvector
PGVECTOR_DB_URL=postgresql://user:password@localhost:5432/dbname
PGVECTOR_POOL_MIN=1
PGVECTOR_POOL_MAX=20
```

#### ChromaDB Server:
```bash
VECTOR_DB=chroma
CHROMA_HTTP_HOST=localhost
CHROMA_HTTP_PORT=8000
CHROMA_HTTP_SSL=false
```

#### Milvus (Advanced):
```bash
VECTOR_DB=milvus
MILVUS_URI=http://localhost:19530
MILVUS_DB=mohre_legalai
MILVUS_INDEX_TYPE=HNSW
MILVUS_METRIC_TYPE=COSINE
```

---

## 🔄 Migration Guide

### From Embedded ChromaDB to Qdrant

```bash
# 1. Backup current data
cp -r backend/data/vector_db backup_vector_db_$(date +%Y%m%d)

# 2. Start Qdrant
docker-compose -f docker-compose.qdrant.yml up -d

# 3. Update configuration
export VECTOR_DB="qdrant"
export QDRANT_URL="http://localhost:6333"

# 4. Restart backend - it will automatically recreate collections in Qdrant
# Note: You'll need to re-upload your documents to the Knowledge Base
```

---

## 📊 Performance Comparison

| Database | Speed | Scalability | Memory | Complexity |
|----------|-------|-------------|--------|------------|
| Qdrant | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Medium | Low |
| PGVector | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Medium | Medium |
| ChromaDB | ⭐⭐⭐⭐ | ⭐⭐⭐ | Low | Very Low |
| Milvus | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | High | High |

---

## 🎯 Recommendations by Use Case

### Small Scale (< 10K documents):
- **ChromaDB Embedded** (current setup) - No changes needed

### Medium Scale (10K - 100K documents):
- **Qdrant** - Best balance of performance and ease of use
- **PGVector** - If already using PostgreSQL

### Large Scale (> 100K documents):
- **Qdrant** - Excellent performance and management
- **Milvus** - Maximum performance for huge datasets

### Enterprise with PostgreSQL:
- **PGVector** - Integrate with existing PostgreSQL infrastructure

---

## 🔍 Troubleshooting

### Qdrant Not Starting:
```bash
# Check logs
docker logs mohre-qdrant

# Verify port not in use
lsof -i :6333
```

### Connection Issues:
```bash
# Test Qdrant connection
curl http://localhost:6333/

# Test PostgreSQL connection
psql -h localhost -U mohre_user -d mohre_vectordb -c "SELECT 1;"
```

### Data Not Showing:
- Remember to re-upload documents after switching vector databases
- Old embeddings won't automatically transfer
- Use the Knowledge Base UI to re-import documents

---

## 📝 Quick Start Command

### For Qdrant (Recommended):
```bash
# One command to start everything
cd /Users/farooqseeru/OPENWEB_UI_Custom/open-webui && \
docker-compose -f docker-compose.qdrant.yml up -d && \
echo "export VECTOR_DB='qdrant'" >> backend/dev.sh && \
echo "export QDRANT_URL='http://localhost:6333'" >> backend/dev.sh && \
echo "✅ Qdrant started! Configure and restart backend."
```

---

## 📚 Additional Resources

- **Qdrant Docs**: https://qdrant.tech/documentation/
- **PGVector Docs**: https://github.com/pgvector/pgvector
- **ChromaDB Docs**: https://docs.trychroma.com/
- **Milvus Docs**: https://milvus.io/docs

---

**Need Help?** Contact your system administrator or refer to Open WebUI documentation.

