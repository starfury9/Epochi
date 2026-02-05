# 🎬 Epochi Hackathon Demo Guide

Complete step-by-step guide to demonstrate Epochi for the Somnia Data Streams Hackathon.

---

## 🎯 Demo Overview

**What we'll show:**
1. ✅ Calendar-based transaction scheduling
2. ✅ Automated execution at scheduled time
3. ✅ **4 Data Streams use cases** (the main hackathon focus!)
4. ✅ Frontend dashboard with real-time updates

**Duration:** ~5-7 minutes

---

## 📋 Prerequisites

- ✅ Backend and frontend installed
- ✅ Google Calendar API credentials configured
- ✅ Somnia Testnet wallet funded (get tokens from faucet)

---

## 🚀 Step 1: Start the Servers

### Terminal 1 - Backend

```bash
cd backend
npm run dev
```

**Expected Output:**
```
🚀 Epochi backend running on port 3001
📊 Environment: development
🔗 Network: testnet
💡 Health Check: http://localhost:3001/health
📅 Calendar auth: http://localhost:3001/api/calendar/auth
```

### Terminal 2 - Frontend

```bash
cd frontend
npm run dev
```

**Expected Output:**
```
- ready started server on 0.0.0.0:3000
- Local: http://localhost:3000
```

**✅ Check:** Open http://localhost:3000 - you should see the dashboard

---

## 🔐 Step 2: Authenticate Google Calendar

### Option A: Via Browser

1. Open: **http://localhost:3001/api/calendar/auth**
2. Sign in with your Google account
3. Grant calendar permissions
4. You'll be redirected back

### Option B: Via Terminal

```bash
curl http://localhost:3001/api/calendar/auth
# Copy the URL and open in browser
```

### Verify Authentication

```bash
curl http://localhost:3001/api/calendar/status
```

**Expected Response:**
```json
{
  "success": true,
  "authenticated": true,
  "message": "Authenticated with Google Calendar"
}
```

---

## 💰 Step 3: Fund Your Wallet (If Needed)

```bash
# Get wallet address
curl http://localhost:3001/api/wallet/primary

# Copy the address, then visit:
# https://faucet.somnia.network
# Paste address and request tokens
```

---

## 📅 Step 4: Create a Calendar Event

### Method 1: Via Google Calendar Web UI

1. Go to **https://calendar.google.com**
2. Click **"+ Create"** → **"Event"**
3. **Title:** `Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd`
4. **Time:** Set to **2-3 minutes from now** (e.g., if it's 2:00 PM, set to 2:02 PM)
5. **Save**

### Method 2: Via API (Alternative)

```bash
# Calculate time 2 minutes from now
# Windows PowerShell:
$futureTime = (Get-Date).AddMinutes(2).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

# Linux/Mac:
futureTime=$(date -u -v+2M +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u -d "+2 minutes" +"%Y-%m-%dT%H:%M:%SZ")

# Create event
curl -X POST http://localhost:3001/api/calendar/events \
  -H "Content-Type: application/json" \
  -d "{
    \"summary\": \"Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd\",
    \"startTime\": \"$futureTime\",
    \"endTime\": \"$futureTime\",
    \"description\": \"Hackathon demo transaction\"
  }"
```

---

## 🤖 Step 5: Start the Calendar Agent

```bash
curl -X POST http://localhost:3001/api/agent/start
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Calendar Agent started"
}
```

**Check Backend Terminal** - You should see:
```
🚀 Starting Calendar Agent...
📅 Calendar ID: primary
⏱️ Check interval: Every 30 seconds
✅ Calendar Agent started successfully
🔍 Monitoring for transaction events...
```

---

## 👀 Step 6: Monitor Detection (Backend Terminal)

Watch the backend terminal. Within 30 seconds, you should see:

```
🔍 Checking calendar... (Check #1)
📬 Found 1 upcoming events
📋 Processing: "Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd"
   🔍 Parse result: type=transfer, valid=true
🎯 Detected transaction: Transfer 0.1 STT → 0x855bc3e892f22e8c9c99525799b885d5884471dd
➕ Added to queue: Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd
✅ Check complete. Queue size: 1
```

---

## 📊 Step 7: Show Frontend Dashboard

1. Open **http://localhost:3000**
2. You should see:
   - ✅ Wallet balance and address
   - ✅ Agent status (Running)
   - ✅ Pending transactions (your event should appear!)
   - ✅ Transaction history

**Check Pending Transactions:**
- Your event should show with countdown timer
- Shows: "Transfer 0.1 STT → 0x855bc3e892f22e8c9c99525799b885d5884471dd"

---

## ⏰ Step 8: Wait for Execution

When the scheduled time arrives, watch the backend terminal:

```
🚀 Executing transaction: Send 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd
💸 Executing transfer: 0.1 STT to 0x855bc3e892f22e8c9c99525799b885d5884471dd
✅ Transfer executed! Hash: 0x...
📝 [AUDIT] Recording transaction: primary-demo-event-1234567890
✅ [AUDIT] Transaction recorded: 0x...
✅ Transaction executed successfully!
🔗 Explorer: https://shannon-explorer.somnia.network/tx/0x...
```

---

## 🎯 Step 9: Demonstrate Data Streams Use Cases

### Use Case 1: Transaction Audit Trail

```bash
# Get all transactions for your publisher
curl http://localhost:3001/api/streams/transactions/YOUR_PUBLISHER_ADDRESS

# Or check via frontend - Transaction History section
```

**Show:** Immutable record of the executed transaction

---

### Use Case 2: Scheduled Intent Registry

```bash
# Announce an intent (before execution)
curl -X POST http://localhost:3001/api/data-streams/intent \
  -H "Content-Type: application/json" \
  -d '{
    "userWallet": "YOUR_WALLET_ADDRESS",
    "scheduledTime": 1703000000,
    "transactionType": "swap",
    "fromToken": "ETH",
    "toToken": "USDC",
    "amount": "0.5",
    "description": "Weekly DCA swap"
  }'

# Get the intent
curl http://localhost:3001/api/data-streams/intent/intent-YOUR_WALLET_ADDRESS-1703000000-1234567890
```

**Show:** Transaction announced BEFORE execution (transparency!)

---

### Use Case 3: User Reputation System

```bash
# Get user stats
curl http://localhost:3001/api/data-streams/stats/YOUR_WALLET_ADDRESS
```

**Expected Response:**
```json
{
  "success": true,
  "stats": {
    "userWallet": "0x...",
    "totalTransactions": 1,
    "successfulTransactions": 1,
    "failedTransactions": 0,
    "successRate": "100.0%",
    "reputationTier": "🌱 Newcomer"
  }
}
```

**Show:** On-chain reputation building!

---

### Use Case 4: Execution Proofs

```bash
# Run the complete demo
curl -X POST http://localhost:3001/api/data-streams/demo
```

**Expected Response:**
```json
{
  "success": true,
  "demo": {
    "intent": {
      "step": "1. Intent Announced",
      "description": "Pre-announced scheduled transaction on-chain"
    },
    "transaction": {
      "step": "2. Transaction Recorded",
      "description": "Immutable audit trail created"
    },
    "stats": {
      "step": "3. User Stats Updated",
      "description": "On-chain reputation updated"
    },
    "proof": {
      "step": "4. Execution Proof Created",
      "description": "Cryptographic proof of on-time execution"
    }
  }
}
```

**Show:** All 4 use cases working together!

---

## 📱 Step 10: Verify Calendar Update

1. Go back to **Google Calendar**
2. Open your event
3. You should see in the description:

```
✅ Transaction Executed!
━━━━━━━━━━━━━━━━━━━━
🔗 Transaction: https://shannon-explorer.somnia.network/tx/0x...
💰 Received: 0.1 STT
📊 Data Stream: 0x...
⏰ Executed: 2024-12-20T14:02:00.000Z
```

**Show:** Calendar automatically updated with execution details!

---

## 🎬 Complete Demo Script (For Recording)

### Opening (30 seconds)

> "Hi! I'm demonstrating **Epochi** - a calendar-powered DeFi automation platform built on Somnia Network. Today I'll show you how we use **Somnia Data Streams** in 4 powerful ways."

### Part 1: Setup (1 minute)

> "First, let me show you the dashboard. Here's our wallet, agent status, and pending transactions. Now let me create a calendar event to schedule a transaction."

**Action:** Create calendar event

### Part 2: Detection & Execution (2 minutes)

> "The agent detects the event and adds it to the queue. When the scheduled time arrives, it automatically executes the transaction. Notice how the calendar event is updated with the execution details."

**Action:** Show backend logs, frontend updates, calendar update

### Part 3: Data Streams Use Cases (3 minutes)

> "Now for the main part - our Data Streams integration. We use 4 schemas:

**1. Transaction Audit Trail** - Every transaction is immutably recorded on-chain.

**2. Scheduled Intent Registry** - We pre-announce transactions BEFORE execution, creating transparency.

**3. User Reputation System** - Users build on-chain reputation based on their activity.

**4. Execution Proofs** - We create cryptographic proofs that verify transactions executed at the scheduled time."

**Action:** Run API calls for each use case

### Closing (30 seconds)

> "This demonstrates how Data Streams enables transparency, accountability, and trust in DeFi automation. Thank you!"

---

## 🎥 Recording Tips

1. **Screen Layout:**
   - Left: Backend terminal (showing logs)
   - Center: Frontend dashboard (http://localhost:3000)
   - Right: Google Calendar (showing event)

2. **Key Moments to Highlight:**
   - ✅ Agent detecting the event
   - ✅ Transaction executing automatically
   - ✅ Calendar updating with results
   - ✅ Data Streams API calls showing all 4 schemas

3. **Voice Over:**
   - Explain what's happening at each step
   - Emphasize the Data Streams use cases
   - Show the immutability and transparency benefits

---

## 🐛 Troubleshooting

### Agent not detecting events?

```bash
# Check agent status
curl http://localhost:3001/api/agent/status

# Check queue
curl http://localhost:3001/api/agent/queue

# Restart agent
curl -X POST http://localhost:3001/api/agent/stop
curl -X POST http://localhost:3001/api/agent/start
```

### Calendar not authenticated?

```bash
# Re-authenticate
# Visit: http://localhost:3001/api/calendar/auth
```

### Transaction failing?

```bash
# Check wallet balance
curl http://localhost:3001/api/wallet/primary

# If balance is low, get tokens from faucet:
# https://faucet.somnia.network
```

### Data Streams not working?

```bash
# Check Data Streams info
curl http://localhost:3001/api/data-streams/info

# Run demo
curl -X POST http://localhost:3001/api/data-streams/demo
```

---

## 📝 Quick Reference Commands

```bash
# Health check
curl http://localhost:3001/health

# Calendar status
curl http://localhost:3001/api/calendar/status

# Wallet info
curl http://localhost:3001/api/wallet/primary

# Agent status
curl http://localhost:3001/api/agent/status

# Start agent
curl -X POST http://localhost:3001/api/agent/start

# Pending transactions
curl http://localhost:3001/api/transactions/pending/primary

# Data Streams demo
curl -X POST http://localhost:3001/api/data-streams/demo

# User stats
curl http://localhost:3001/api/data-streams/stats/YOUR_WALLET_ADDRESS
```

---

## ✅ Pre-Demo Checklist

- [ ] Backend server running (port 3001)
- [ ] Frontend server running (port 3000)
- [ ] Google Calendar authenticated
- [ ] Wallet funded (check balance)
- [ ] Agent started
- [ ] Test event created (2-3 min from now)
- [ ] All terminals ready
- [ ] Browser tabs open (Calendar, Dashboard, Explorer)

---

**Good luck with your hackathon submission! 🏆**








