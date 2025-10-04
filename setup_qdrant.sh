#!/bin/bash
# MoHRE LegalAI - Qdrant Setup Script
# This script sets up Qdrant vector database for self-hosted deployment

set -e

echo "🦅 MoHRE LegalAI - Qdrant Vector Database Setup"
echo "================================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Error: Docker is not running${NC}"
    echo "Please start Docker and try again"
    exit 1
fi

echo -e "${GREEN}✅ Docker is running${NC}"
echo ""

# Check if port 6333 is available
if lsof -Pi :6333 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Warning: Port 6333 is already in use${NC}"
    echo "Qdrant might already be running, or another service is using this port"
    read -p "Do you want to continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create data directory
echo "📁 Creating Qdrant data directory..."
mkdir -p ./qdrant_data
echo -e "${GREEN}✅ Data directory created${NC}"
echo ""

# Start Qdrant using docker-compose
echo "🚀 Starting Qdrant server..."
if [ -f "docker-compose.qdrant.yml" ]; then
    docker-compose -f docker-compose.qdrant.yml up -d
    echo -e "${GREEN}✅ Qdrant started with docker-compose${NC}"
else
    # Fallback to docker run
    docker run -d \
      --name mohre-qdrant \
      -p 6333:6333 \
      -p 6334:6334 \
      -v "$(pwd)/qdrant_data:/qdrant/storage" \
      --restart unless-stopped \
      qdrant/qdrant:latest
    echo -e "${GREEN}✅ Qdrant started with docker run${NC}"
fi
echo ""

# Wait for Qdrant to be ready
echo "⏳ Waiting for Qdrant to be ready..."
MAX_RETRIES=30
RETRY_COUNT=0
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if curl -s http://localhost:6333/ > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Qdrant is ready!${NC}"
        break
    fi
    RETRY_COUNT=$((RETRY_COUNT+1))
    if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
        echo -e "${RED}❌ Qdrant failed to start after ${MAX_RETRIES} seconds${NC}"
        echo "Check logs with: docker logs mohre-qdrant"
        exit 1
    fi
    sleep 1
done
echo ""

# Test connection
echo "🔍 Testing Qdrant connection..."
QDRANT_INFO=$(curl -s http://localhost:6333/ | python3 -m json.tool 2>/dev/null || echo "Unable to parse JSON")
echo "$QDRANT_INFO"
echo ""

# Update backend configuration
echo "⚙️  Updating backend configuration..."
if [ -f "backend/dev.sh" ]; then
    # Check if variables already exist
    if grep -q "VECTOR_DB=" backend/dev.sh 2>/dev/null; then
        echo -e "${YELLOW}⚠️  VECTOR_DB configuration already exists in backend/dev.sh${NC}"
        echo "Please manually update the following variables:"
    else
        echo "" >> backend/dev.sh
        echo "# Qdrant Vector Database Configuration" >> backend/dev.sh
        echo 'export VECTOR_DB="qdrant"' >> backend/dev.sh
        echo 'export QDRANT_URL="http://localhost:6333"' >> backend/dev.sh
        echo -e "${GREEN}✅ Configuration added to backend/dev.sh${NC}"
    fi
fi
echo ""

# Summary
echo "================================================"
echo -e "${GREEN}🎉 Qdrant Setup Complete!${NC}"
echo "================================================"
echo ""
echo "📊 Qdrant Information:"
echo "  • Web UI: http://localhost:6333/dashboard"
echo "  • API URL: http://localhost:6333"
echo "  • API Docs: http://localhost:6333/docs"
echo "  • Data Directory: $(pwd)/qdrant_data"
echo ""
echo "🔧 Configuration:"
echo "  VECTOR_DB=qdrant"
echo "  QDRANT_URL=http://localhost:6333"
echo ""
echo "📝 Next Steps:"
echo "  1. Restart your backend:"
echo "     cd backend && ./dev.sh"
echo ""
echo "  2. Access Qdrant Dashboard:"
echo "     open http://localhost:6333/dashboard"
echo ""
echo "  3. Re-upload documents to Knowledge Base"
echo "     (Your old ChromaDB data won't auto-migrate)"
echo ""
echo "🔍 Useful Commands:"
echo "  • Check Qdrant status:"
echo "    docker ps | grep qdrant"
echo ""
echo "  • View Qdrant logs:"
echo "    docker logs -f mohre-qdrant"
echo ""
echo "  • Stop Qdrant:"
echo "    docker-compose -f docker-compose.qdrant.yml down"
echo ""
echo "  • Remove Qdrant (with data):"
echo "    docker-compose -f docker-compose.qdrant.yml down -v"
echo ""
echo -e "${YELLOW}⚠️  Note: You'll need to re-upload documents to the Knowledge Base${NC}"
echo "    after switching from ChromaDB to Qdrant"
echo ""

