#!/bin/bash
# Quick Qdrant Status Checker for MoHRE LegalAI

echo "🦅 MoHRE LegalAI - Qdrant Status Check"
echo "======================================"
echo ""

# Check if Qdrant is running
echo "1️⃣  Checking Qdrant container..."
if docker ps | grep -q "mohre-qdrant"; then
    echo "✅ Qdrant container is RUNNING"
else
    echo "❌ Qdrant container is NOT running"
    echo "   Start it with: docker-compose -f docker-compose.qdrant.yml up -d"
    exit 1
fi
echo ""

# Check Qdrant health
echo "2️⃣  Checking Qdrant health..."
if curl -sf http://localhost:6333/healthz > /dev/null; then
    echo "✅ Qdrant is HEALTHY"
else
    echo "❌ Qdrant is not responding"
    exit 1
fi
echo ""

# Check collections
echo "3️⃣  Checking collections..."
COLLECTIONS=$(curl -s http://localhost:6333/collections | python3 -c "import sys, json; data=json.load(sys.stdin); print(len(data['result']['collections']))" 2>/dev/null || echo "0")

if [ "$COLLECTIONS" = "0" ]; then
    echo "📭 No collections yet"
    echo "   → Upload a document in Open WebUI to create collections"
else
    echo "✅ Found $COLLECTIONS collection(s):"
    curl -s http://localhost:6333/collections | python3 -m json.tool | grep '"name"'
    echo ""
    echo "📊 Collection Details:"
    curl -s http://localhost:6333/collections | python3 -c "
import sys, json
data = json.load(sys.stdin)
for col in data['result']['collections']:
    name = col['name']
    detail = json.loads(__import__('urllib.request').urlopen(f'http://localhost:6333/collections/{name}').read())
    points = detail['result'].get('points_count', 0)
    vectors = detail['result'].get('vectors_count', 0)
    print(f'   • {name}:')
    print(f'     - Points (documents): {points}')
    print(f'     - Vectors: {vectors}')
" 2>/dev/null || echo "   (Details unavailable)"
fi
echo ""

# Check backend configuration
echo "4️⃣  Checking backend configuration..."
if grep -q 'VECTOR_DB="qdrant"' backend/dev.sh 2>/dev/null; then
    echo "✅ Backend configured for Qdrant"
else
    echo "⚠️  Backend not configured for Qdrant"
    echo "   Add these lines to backend/dev.sh:"
    echo '   export VECTOR_DB="qdrant"'
    echo '   export QDRANT_URI="http://localhost:6333"'
fi
echo ""

# Summary
echo "======================================"
echo "📊 Summary:"
echo "   • Qdrant Dashboard: http://localhost:6333/dashboard"
echo "   • API Docs: http://localhost:6333/docs"
echo "   • Collections: $COLLECTIONS"
echo ""
echo "💡 Next: Upload documents at http://localhost:8080"
echo "======================================"

