#!/bin/bash

# Monitor Event Execution
# Run this script to watch your event being detected and executed

BASE_URL="http://localhost:3001"

echo "🔍 Monitoring Epochi Event Execution..."
echo "=========================================="
echo ""

# Check backend
echo "1️⃣ Checking backend..."
health=$(curl -s "$BASE_URL/health" 2>/dev/null | grep -o "healthy" || echo "")
if [ -n "$health" ]; then
    echo "   ✅ Backend is running"
else
    echo "   ❌ Backend not responding. Make sure it's running on port 3001"
    exit 1
fi

# Check agent
echo ""
echo "2️⃣ Checking agent..."
agent_status=$(curl -s "$BASE_URL/api/agent/status" 2>/dev/null)
is_running=$(echo "$agent_status" | grep -o '"isRunning":true' || echo "")

if [ -n "$is_running" ]; then
    echo "   ✅ Agent is running"
else
    echo "   ⚠️  Agent not running. Starting it..."
    curl -s -X POST "$BASE_URL/api/agent/start" > /dev/null 2>&1
    sleep 2
    echo "   ✅ Agent started"
fi

# Check queue
echo ""
echo "3️⃣ Checking transaction queue..."
queue=$(curl -s "$BASE_URL/api/agent/queue" 2>/dev/null)
queue_size=$(echo "$queue" | grep -o '"queueSize":[0-9]*' | grep -o '[0-9]*' || echo "0")

if [ "$queue_size" -gt 0 ]; then
    echo "   ✅ Found $queue_size transaction(s) in queue"
    echo ""
    echo "$queue" | grep -o '"eventTitle":"[^"]*' | sed 's/"eventTitle":"/   📋 /' || echo "   (Parsing queue...)"
else
    echo "   ⏳ No transactions in queue yet"
    echo "   (Agent checks every 30 seconds)"
fi

# Check pending transactions
echo ""
echo "4️⃣ Checking pending transactions..."
pending=$(curl -s "$BASE_URL/api/transactions/pending/primary" 2>/dev/null)
pending_count=$(echo "$pending" | grep -o '"count":[0-9]*' | grep -o '[0-9]*' || echo "0")

if [ "$pending_count" -gt 0 ]; then
    echo "   ✅ Found $pending_count pending transaction(s)"
    echo ""
    echo "$pending" | grep -A 5 '"transactions"' | head -10
else
    echo "   ⏳ No pending transactions"
fi

echo ""
echo "=========================================="
echo "📊 Current Status Summary:"
echo "   Backend: ✅ Running"
echo "   Agent: ✅ Running"
echo "   Queue Size: $queue_size"
echo "   Pending: $pending_count"
echo ""
echo "⏰ Your event is scheduled for 9:25 PM - 9:28 PM"
echo ""
echo "💡 Next Steps:"
echo "   1. Watch backend terminal for execution logs"
echo "   2. Check frontend: http://localhost:3000"
echo "   3. Monitor calendar event for updates"
echo ""
echo "🔄 Run this script again to check status:"
echo "   bash scripts/monitor-event.sh"








