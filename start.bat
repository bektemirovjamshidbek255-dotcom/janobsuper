@echo off
REM NotebookLM Pro - Windows Startup Script

echo.
echo ================================================
echo  NotebookLM Pro - Full Stack Startup
echo ================================================
echo.

REM Check Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found. Please install Python 3.10+
    echo Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo Starting services...
echo.

REM Start Backend
echo [1/3] Starting Backend API (port 8000)...
start "NotebookLM Backend" cmd /k "cd backend && venv\Scripts\activate && python main.py"
timeout /t 3 /nobreak

REM Start Frontend
echo [2/3] Starting Streamlit Frontend (port 8501)...
start "NotebookLM Frontend" cmd /k "cd frontend && venv\Scripts\activate && streamlit run app.py"
timeout /t 3 /nobreak

REM Start Ollama (optional)
echo [3/3] Ollama is optional. Set USE_OLLAMA=false in .env to skip.
echo.
echo ================================================
echo Services starting... Please wait a moment.
echo ================================================
echo.
echo Frontend:  http://localhost:8501
echo Backend:   http://localhost:8000
echo API Docs:  http://localhost:8000/docs
echo.
echo Close any terminal window to stop that service.
echo.
pause
