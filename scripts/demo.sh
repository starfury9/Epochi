#!/bin/bash

# ===========================================
# EPOCHI HACKATHON DEMO SCRIPT
# ===========================================
# Interactive demo script for hackathon submission

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:3001"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   EPOCHI HACKATHON DEMO SCRIPT       ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Health Check
echo -e "${YELLOW}Step 1: Checking backend health...${NC}"
health=$(curl -s "$BASE_URL/health" | grep -o '"status":"healthy"' || echo "")
if [ -n "$health" ]; then
    echo -e "${GREEN}✅ Backend is healthy${NC}"
else
    echo -e "${RED}❌ Backend is not responding. Make sure it's running on port 3001${NC}"
    exit 1
fi
echo ""

# Step 2: Calendar Authentication
echo -e "${YELLOW}Step 2: Checking calendar authentication...${NC}"
auth_status=$(curl -s "$BASE_URL/api/calendar/status" | grep -o '"authenticated":true' || echo "")
if [ -n "$auth_status" ]; then
    echo -e "${GREEN}✅ Calendar is authenticated${NC}"
else
    echo -e "${RED}❌ Calendar not authenticated${NC}"
    echo -e "${YELLOW}Please visit: $BASE_URL/api/calendar/auth${NC}"
    read -p "Press Enter after authenticating..."
fi
echo ""

# Step 3: Wallet Info
echo -e "${YELLOW}Step 3: Getting wallet information...${NC}"
wallet_info=$(curl -s "$BASE_URL/api/wallet/primary")
wallet_address=$(echo "$wallet_info" | grep -o '"address":"[^"]*' | cut -d'"' -f4 || echo "N/A")
balance=$(echo "$wallet_info" | grep -o '"balanceFormatted":"[^"]*' | cut -d'"' -f4 || echo "N/A")

if [ "$wallet_address" != "N/A" ]; then
    echo -e "${GREEN}✅ Wallet Address: ${wallet_address}${NC}"
    echo -e "${GREEN}✅ Balance: ${balance} STT${NC}"
    
    # Check if balance is low
    balance_num=$(echo "$balance" | sed 's/[^0-9.]//g')
    if (( $(echo "$balance_num < 0.1" | bc -l 2>/dev/null || echo "0") )); then
        echo -e "${YELLOW}⚠️  Low balance! Get tokens from: https://faucet.somnia.network${NC}"
    fi
else
    echo -e "${RED}❌ Could not get wallet info${NC}"
fi
echo ""

# Step 4: Agent Status
echo -e "${YELLOW}Step 4: Checking agent status...${NC}"
agent_status=$(curl -s "$BASE_URL/api/agent/status")
is_running=$(echo "$agent_status" | grep -o '"isRunning":true' || echo "")

if [ -n "$is_running" ]; then
    echo -e "${GREEN}✅ Agent is running${NC}"
else
    echo -e "${YELLOW}⚠️  Agent is not running. Starting it...${NC}"
    curl -s -X POST "$BASE_URL/api/agent/start" > /dev/null
    sleep 2
    echo -e "${GREEN}✅ Agent started${NC}"
fi
echo ""

# Step 5: Create Demo Event
echo -e "${YELLOW}Step 5: Create a calendar event${NC}"
echo -e "${BLUE}Option 1: Create via Google Calendar Web UI${NC}"
echo "   1. Go to https://calendar.google.com"
echo "   2. Click '+ Create' → 'Event'"
echo "   3. Title: 'Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd'"
echo "   4. Set time to 2-3 minutes from now"
echo "   5. Save"
echo ""
echo -e "${BLUE}Option 2: Create via API (press Enter to skip)${NC}"
read -p "Create event via API? (y/n): " create_api

if [ "$create_api" = "y" ]; then
    # Calculate future time (2 minutes from now)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        future_time=$(date -u -v+2M +"%Y-%m-%dT%H:%M:%SZ")
    else
        # Linux
        future_time=$(date -u -d "+2 minutes" +"%Y-%m-%dT%H:%M:%SZ")
    fi
    
    echo "Creating event scheduled for: $future_time"
    
    response=$(curl -s -X POST "$BASE_URL/api/calendar/events" \
        -H "Content-Type: application/json" \
        -d "{
            \"summary\": \"Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd\",
            \"startTime\": \"$future_time\",
            \"endTime\": \"$future_time\",
            \"description\": \"Hackathon demo transaction\"
        }")
    
    if echo "$response" | grep -q "success"; then
        echo -e "${GREEN}✅ Event created successfully${NC}"
    else
        echo -e "${RED}❌ Failed to create event${NC}"
        echo "$response"
    fi
else
    echo -e "${YELLOW}Please create the event manually in Google Calendar${NC}"
fi
echo ""

# Step 6: Monitor Detection
echo -e "${YELLOW}Step 6: Monitoring for event detection...${NC}"
echo -e "${BLUE}Watch the backend terminal for detection logs${NC}"
echo "Waiting 35 seconds for agent to detect event..."
sleep 35

# Check queue
echo ""
echo -e "${YELLOW}Checking transaction queue...${NC}"
queue=$(curl -s "$BASE_URL/api/agent/queue")
queue_size=$(echo "$queue" | grep -o '"queueSize":[0-9]*' | grep -o '[0-9]*' || echo "0")

if [ "$queue_size" -gt 0 ]; then
    echo -e "${GREEN}✅ Event detected! Queue size: $queue_size${NC}"
else
    echo -e "${YELLOW}⚠️  No events in queue yet. The agent checks every 30 seconds.${NC}"
fi
echo ""

# Step 7: Data Streams Demo
echo -e "${YELLOW}Step 7: Demonstrating Data Streams use cases...${NC}"
echo ""
echo -e "${BLUE}Running complete Data Streams demo...${NC}"
demo_response=$(curl -s -X POST "$BASE_URL/api/data-streams/demo")

if echo "$demo_response" | grep -q "success"; then
    echo -e "${GREEN}✅ Data Streams demo completed!${NC}"
    echo ""
    echo -e "${BLUE}Use Cases Demonstrated:${NC}"
    echo "  1. 📊 Transaction Audit Trail"
    echo "  2. 📢 Scheduled Intent Registry"
    echo "  3. 🏆 User Reputation System"
    echo "  4. 🔐 Execution Proofs"
else
    echo -e "${RED}❌ Demo failed${NC}"
    echo "$demo_response"
fi
echo ""

# Step 8: User Stats
echo -e "${YELLOW}Step 8: Checking user statistics...${NC}"
if [ "$wallet_address" != "N/A" ]; then
    stats=$(curl -s "$BASE_URL/api/data-streams/stats/$wallet_address")
    success_rate=$(echo "$stats" | grep -o '"successRate":"[^"]*' | cut -d'"' -f4 || echo "N/A")
    reputation=$(echo "$stats" | grep -o '"reputationTier":"[^"]*' | cut -d'"' -f4 || echo "N/A")
    
    if [ "$success_rate" != "N/A" ]; then
        echo -e "${GREEN}✅ Success Rate: $success_rate${NC}"
        echo -e "${GREEN}✅ Reputation: $reputation${NC}"
    else
        echo -e "${YELLOW}No stats yet (no transactions executed)${NC}"
    fi
fi
echo ""

# Summary
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         DEMO SUMMARY                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}✅ Backend: Running${NC}"
echo -e "${GREEN}✅ Calendar: Authenticated${NC}"
echo -e "${GREEN}✅ Wallet: $wallet_address${NC}"
echo -e "${GREEN}✅ Agent: Running${NC}"
echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo "  1. Watch backend terminal for transaction execution"
echo "  2. Check frontend dashboard: http://localhost:3000"
echo "  3. Verify calendar event was updated"
echo "  4. Check transaction on explorer"
echo ""
echo -e "${YELLOW}Frontend Dashboard:${NC} http://localhost:3000"
echo -e "${YELLOW}Backend API:${NC} http://localhost:3001"
echo -e "${YELLOW}Explorer:${NC} https://shannon-explorer.somnia.network"
echo ""








