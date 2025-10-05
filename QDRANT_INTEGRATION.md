# MoHRE LegalAI - Qdrant Integration Guide

## ✅ Setup Complete!

Qdrant is now running and integrated with MoHRE LegalAI backend.

---

## 🌐 **Access Points:**

### **Qdrant Web Dashboard (Main UI)**
**URL**: http://localhost:6333/dashboard

Features:
- 📊 View all collections
- 🔍 Browse vectors and points
- 📈 Monitor performance
- 🎯 Query and search vectors

### **Qdrant API Documentation**
**URL**: http://localhost:6333/docs

Interactive API documentation with:
- All API endpoints
- Try-it-out functionality
- Request/response examples

### **Health Check**
**URL**: http://localhost:6333/healthz

Quick health status check

---

## 🔄 **Next Steps:**

### **1. Restart Your Backend**

```bash
cd /Users/farooqseeru/OPENWEB_UI_Custom/open-webui/backend
./dev.sh
```

The backend will now connect to Qdrant and automatically create collections as needed.

### **2. Upload a Document via UI**

1. Open your Open WebUI: http://localhost:8080
2. Go to **Workspace** → **Knowledge**
3. Click **"+"** to create a new knowledge base
4. Upload a PDF/TXT/DOC file
5. Wait for processing to complete

### **3. Verify Documents in Qdrant**

#### **Option A: Using Web Dashboard**
1. Open: http://localhost:6333/dashboard
2. Click on **"Collections"** in sidebar
3. You should see collections created by Open WebUI
4. Click on a collection to see all vectors/embeddings

#### **Option B: Using API**
```bash
# List all collections
curl http://localhost:6333/collections | python3 -m json.tool

# Get collection info (replace 'collection_name' with actual name)
curl http://localhost:6333/collections/collection_name | python3 -m json.tool

# Count points in a collection
curl http://localhost:6333/collections/collection_name | python3 -m json.tool | grep "points_count"
```

#### **Option C: Using Python Script**
```python
import requests

# Get all collections
response = requests.get("http://localhost:6333/collections")
collections = response.json()
print("Collections:", collections)

# If you have collections, get details
for col in collections['result']['collections']:
    col_name = col['name']
    detail = requests.get(f"http://localhost:6333/collections/{col_name}")
    print(f"\nCollection '{col_name}':")
    print(f"  Points: {detail.json()['result']['points_count']}")
    print(f"  Vectors: {detail.json()['result']['vectors_count']}")
```

---

## 📊 **Understanding the Data Flow:**

```
┌─────────────────────────────────────────────────────────────┐
│                    MoHRE LegalAI UI                         │
│                   (http://localhost:8080)                   │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │ 1. Upload PDF/Document
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              Open WebUI Backend (Python)                    │
│                                                              │
│  • Extracts text from document                              │
│  • Splits into chunks                                       │
│  • Generates embeddings (vectors)                           │
│  • Stores in vector database                                │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │ 2. Store vectors + metadata
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                  Qdrant Vector Database                     │
│                 (http://localhost:6333)                     │
│                                                              │
│  Collections:                                               │
│  ├── knowledge_base_123  (your uploaded documents)          │
│  │   ├── Vector 1: [0.123, 0.456, ...]  (text chunk 1)    │
│  │   ├── Vector 2: [0.789, 0.012, ...]  (text chunk 2)    │
│  │   └── Vector N: [...]                 (text chunk N)    │
│  └── metadata: {file_name, page, source, ...}              │
└─────────────────────────────────────────────────────────────┘
                       │
                       │ 3. Query/Search when chatting
                       ▼
              User asks question in chat
                       │
                       ▼
              Find similar vectors in Qdrant
                       │
                       ▼
              Return relevant document chunks
```

---

## 🔧 **Configuration Details:**

### **Current Settings (in backend/dev.sh):**
```bash
export VECTOR_DB="qdrant"
export QDRANT_URI="http://localhost:6333"
```

### **Qdrant Storage Location:**
```
/Users/farooqseeru/OPENWEB_UI_Custom/open-webui/qdrant_data/
```

This is where all your vectors are permanently stored on disk.

---

## 🧪 **Quick Test Commands:**

### **1. Check if Qdrant is running:**
```bash
curl http://localhost:6333/
```

Expected output: `{"title":"qdrant - vector search engine","version":"1.15.5"...}`

### **2. Check backend logs for Qdrant connection:**
```bash
cd /Users/farooqseeru/OPENWEB_UI_Custom/open-webui/backend
./dev.sh 2>&1 | grep -i qdrant
```

You should see logs like:
- "VECTOR_DB: qdrant"
- "Connected to Qdrant at http://localhost:6333"

### **3. Test vector search after uploading a document:**

Once you've uploaded a document, you can test searching:

```python
import requests

# Get collection name (replace with your actual collection)
collections = requests.get("http://localhost:6333/collections").json()
collection_name = collections['result']['collections'][0]['name']

# Search for similar vectors
search_payload = {
    "vector": [0.1] * 384,  # Example vector (adjust dimension)
    "limit": 5
}

response = requests.post(
    f"http://localhost:6333/collections/{collection_name}/points/search",
    json=search_payload
)
print("Search results:", response.json())
```

---

## 🐛 **Troubleshooting:**

### **Problem: "Connection refused" error in backend**
**Solution:**
```bash
# Check if Qdrant is running
docker ps | grep qdrant

# If not running, start it
docker-compose -f docker-compose.qdrant.yml up -d
```

### **Problem: No collections showing up after uploading**
**Solution:**
1. Check backend logs for errors
2. Make sure you completed the upload (wait for processing)
3. Refresh Qdrant dashboard
4. Check: `curl http://localhost:6333/collections`

### **Problem: Old ChromaDB data not appearing**
**Note:** This is expected! Qdrant and ChromaDB are separate databases.
**Solution:** Re-upload your documents through the UI. They will be processed and stored in Qdrant.

### **Problem: Backend still using ChromaDB**
**Solution:**
```bash
# Verify environment variables are set
cd /Users/farooqseeru/OPENWEB_UI_Custom/open-webui/backend
cat dev.sh | grep VECTOR_DB

# Restart backend
./dev.sh
```

---

## 📈 **Monitoring:**

### **View Qdrant Metrics:**
```bash
# Get metrics
curl http://localhost:6333/metrics
```

### **Check Collection Statistics:**
```bash
# Replace 'collection_name' with your actual collection
curl http://localhost:6333/collections/collection_name | python3 -m json.tool
```

### **Monitor Docker Container:**
```bash
# View logs
docker logs -f mohre-qdrant

# Check resource usage
docker stats mohre-qdrant
```

---

## 🛠️ **Management Commands:**

### **Stop Qdrant:**
```bash
docker-compose -f docker-compose.qdrant.yml stop
```

### **Start Qdrant:**
```bash
docker-compose -f docker-compose.qdrant.yml start
```

### **Restart Qdrant:**
```bash
docker-compose -f docker-compose.qdrant.yml restart
```

### **Remove Qdrant (keeps data):**
```bash
docker-compose -f docker-compose.qdrant.yml down
```

### **Remove Qdrant + Delete All Data:**
```bash
docker-compose -f docker-compose.qdrant.yml down -v
rm -rf qdrant_data
```

### **Backup Qdrant Data:**
```bash
# Backup
tar -czf qdrant_backup_$(date +%Y%m%d_%H%M%S).tar.gz qdrant_data/

# Restore
tar -xzf qdrant_backup_YYYYMMDD_HHMMSS.tar.gz
```

---

## 📚 **Additional Resources:**

- **Qdrant Documentation**: https://qdrant.tech/documentation/
- **API Reference**: https://qdrant.tech/documentation/interfaces/
- **Tutorials**: https://qdrant.tech/documentation/tutorials/

---

## ✅ **Success Checklist:**

- [ ] Qdrant container is running (`docker ps | grep qdrant`)
- [ ] Can access Qdrant dashboard at http://localhost:6333/dashboard
- [ ] Backend dev.sh has VECTOR_DB="qdrant" configured
- [ ] Backend is restarted with new configuration
- [ ] Upload a test document through UI
- [ ] See new collection in Qdrant dashboard
- [ ] Can query/search documents in chat

---

**🎉 You're all set! Enjoy using Qdrant with MoHRE LegalAI!**

