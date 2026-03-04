#!/bin/bash

# NotebookLM Pro - Linux/Mac Startup Script

echo ""
echo "================================================"
echo "  NotebookLM Pro - Full Stack Startup"
echo "================================================"
echo ""

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python 3 not found. Please install Python 3.10+"
    echo "Install with: brew install python3  (Mac) or apt install python3 (Linux)"
    exit 1
fi

echo "Starting services..."
echo ""

# Start Backend
echo "[1/2] Starting Backend API (port 8000)..."
cd backend
source venv/bin/activate
python main.py &
BACKEND_PID=$!
sleep 2

# Start Frontend (in new terminal for macOS or use tmux for Linux)
echo "[2/2] Starting Streamlit Frontend (port 8501)..."
cd ../frontend
source venv/bin/activate

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS - open new terminal
    osascript <<EOF
        tell application "Terminal"
            activate
            do script "cd $(pwd) && source venv/bin/activate && streamlit run app.py"
        end tell
EOF
else
    # Linux - use tmux or new gnome-terminal
    if command -v tmux &> /dev/null; then
        tmux new-window -n "NotebookLM-Frontend" "source venv/bin/activate && streamlit run app.py"
    else
        gnome-terminal -- bash -c "cd $(pwd) && source venv/bin/activate && streamlit run app.py; read"
    fi
fi

echo ""
echo "================================================"
echo "Services starting... Please wait a moment."
echo "================================================"
echo ""
echo "Frontend:  http://localhost:8501"
echo "Backend:   http://localhost:8000"
echo "API Docs:  http://localhost:8000/docs"
echo ""
echo "Press Ctrl+C to stop the backend."
echo ""

# Keep script running
wait $BACKEND_PID
