#!/bin/bash

# ==============================================================================
# FlutterJobs - Unified Startup Script
# Starts the Node.js Backend API and launches the Flutter App in Google Chrome.
# ==============================================================================

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$PROJECT_ROOT/backend"
FLUTTER_DIR="$PROJECT_ROOT/flutter_app"

echo "=========================================================="
echo "🚀 Starting FlutterJobs Platform..."
echo "=========================================================="

# 1. Install Backend dependencies if node_modules is missing
if [ ! -d "$BACKEND_DIR/node_modules" ]; then
    echo "📦 Installing Node.js backend dependencies..."
    cd "$BACKEND_DIR" && npm install
fi

# 2. Start Node.js Backend API in background on Port 5001
echo "⚡ Starting Node.js Backend API on http://localhost:5001..."
cd "$BACKEND_DIR" && PORT=5001 npm start > "$PROJECT_ROOT/backend.log" 2>&1 &
BACKEND_PID=$!

# Cleanup backend process on Ctrl+C or script exit
trap "echo ''; echo '🛑 Stopping backend server (PID: $BACKEND_PID)...'; kill $BACKEND_PID 2>/dev/null; exit 0" INT TERM EXIT

# Give backend a moment to boot up
sleep 2

# Check if backend is alive
if ps -p $BACKEND_PID > /dev/null; then
    echo "✅ Backend API running successfully on port 5001 (Logs: backend.log)."
else
    echo "⚠️ Warning: Backend API might have failed to start. Check backend.log for details."
fi

# 3. Launch Flutter App in Chrome
echo "=========================================================="
echo "🌐 Launching Flutter Multiplatform App in Chrome..."
echo "=========================================================="
cd "$FLUTTER_DIR"
flutter run -d chrome

