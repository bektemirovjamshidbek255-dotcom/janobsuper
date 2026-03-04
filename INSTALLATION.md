# Installation & Setup Guide

## System Requirements

- **OS**: Windows 10+, macOS 10.15+, Linux (Ubuntu 18.04+)
- **Python**: 3.10 or higher
- **RAM**: 8GB minimum (16GB recommended for Ollama)
- **Disk**: 5GB free space (for models and database)
- **GPU** (optional): For faster Ollama inference

## Step-by-Step Installation

### Step 1: Clone/Download Project

```bash
# If using git
git clone <repository-url>
cd NotebookLM2.0

# Or extract downloaded ZIP file
```

### Step 2: Install Python Dependencies

#### For Backend:
```bash
cd backend

# Windows
python -m venv venv
venv\Scripts\activate

# macOS/Linux
python3 -m venv venv
source venv/bin/activate

# Install packages
pip install -r requirements.txt
```

This installs:
- FastAPI & Uvicorn (web framework)
- PyPDF2, python-docx (document parsing)
- sentence-transformers (embeddings)
- chromadb (vector database)
- langchain (LLM utilities)
- requests (HTTP client)

#### For Frontend (separate terminal):
```bash
cd frontend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows

# Install packages
pip install -r requirements.txt
```

### Step 3: Install LLM Backend

Choose ONE option:

#### Option A: Use OpenAI (Requires API Key)

1. Get API key from https://platform.openai.com/api-keys
2. Create `.env` in backend directory:
   ```env
   OPENAI_API_KEY=sk-your-key-here
   USE_OLLAMA=false
   ```
3. Skip to Step 4

#### Option B: Use Ollama (Free, Local)

1. Download Ollama from https://ollama.ai
2. Install and run:
   ```bash
   ollama serve
   ```
3. In another terminal, download a model:
   ```bash
   ollama pull mistral
   # or: ollama pull llama2, neural-chat, dolphin-mixtral
   ```
4. Create `.env` in backend:
   ```env
   USE_OLLAMA=true
   OLLAMA_BASE_URL=http://localhost:11434
   OLLAMA_MODEL=mistral
   ```

### Step 4: Configure Backend

1. Copy environment template:
   ```bash
   cd backend
   cp .env.example .env
   ```

2. Edit `.env` with your settings (see Step 3)

3. Verify configuration:
   ```bash
   python -c "from app.config import *; print('Config loaded successfully')"
   ```

### Step 5: Start Services

#### Terminal 1 - Backend API:
```bash
cd backend
source venv/bin/activate  # or venv\Scripts\activate
python main.py
```

Expected output:
```
INFO:     Uvicorn running on http://0.0.0.0:8000
✓ Vector store initialized successfully
```

#### Terminal 2 - Frontend UI:
```bash
cd frontend
source venv/bin/activate  # or venv\Scripts\activate
streamlit run app.py
```

Expected output:
```
Local URL: http://localhost:8501
Network URL: http://192.168.x.x:8501
```

#### Terminal 3 - Ollama (if using local LLM):
```bash
ollama serve
```

### Step 6: Access Application

1. Open browser: http://localhost:8501
2. Upload documents (PDF, DOCX, TXT)
3. Ask questions about the content

## Troubleshooting

### Issue: "ModuleNotFoundError: No module named 'fastapi'"

**Solution**: Check virtual environment activation
```bash
# Windows - verify you see (venv) in prompt
venv\Scripts\activate

# Linux/Mac
source venv/bin/activate

# Then reinstall
pip install -r requirements.txt
```

### Issue: "Connection refused" when accessing API

**Solution**: Ensure backend is running
```bash
# Verify backend is running
curl http://localhost:8000/health
# Should return: {"status":"ok","service":"NotebookLM Pro"}

# If failed, check port 8000 is not used
# Windows: netstat -ano | findstr :8000
# Linux: lsof -i :8000
```

### Issue: "Could not connect to Ollama"

**Solution**: Start Ollama service
```bash
# In a separate terminal
ollama serve
# Should show: Listening on 127.0.0.1:11434

# Test connection
curl http://localhost:11434/api/tags
```

### Issue: "Slow response" or "runs out of memory"

**Solution**: 
- Reduce CHUNK_SIZE in backend/.env (try 300-400)
- Reduce TOP_K (try 3 instead of 5)
- For Ollama: Reduce model size or enable GPU

### Issue: Document upload fails

**Solution**: Check file format and size
- Supported: PDF, DOCX, TXT only
- Max size suggested: 50MB per file
- Ensure file is readable

### Issue: "OPENAI_API_KEY invalid"

**Solution**: Verify API key
```bash
# Test key
curl https://api.openai.com/v1/models \
  -H "Authorization: Bearer $OPENAI_API_KEY"
# Should list available models
```

## Using Docker (Alternative)

### Prerequisites
- Docker: https://www.docker.com/products/docker-desktop
- Docker Compose: Usually included with Docker Desktop

### Setup with Docker

1. From project root:
   ```bash
   docker-compose up --build
   ```

2. Wait for all services to start:
   ```
   backend is ready
   frontend is ready
   ollama is ready
   ```

3. Access apps:
   - Backend: http://localhost:8000
   - Frontend: http://localhost:8501
   - Ollama: http://localhost:11434

4. Monitor logs:
   ```bash
   docker-compose logs -f backend
   docker-compose logs -f frontend
   ```

5. Stop services:
   ```bash
   docker-compose down
   ```

## Testing Installation

### Test 1: Backend Health Check
```bash
curl http://localhost:8000/health
# Response: {"status":"ok","service":"NotebookLM Pro"}
```

### Test 2: Upload Test Document

```bash
# Create test file
echo "Python is a high-level programming language." > test.txt

# Upload
curl -X POST http://localhost:8000/api/upload \
  -F "file=@test.txt"

# Response should include chunks_count
```

### Test 3: Ask a Question
```bash
curl -X POST http://localhost:8000/api/ask \
  -H "Content-Type: application/json" \
  -d '{"question": "What is Python?", "top_k": 3}'

# Response should include answer, sources, and chunks
```

## Performance Tuning

### For Faster Document Processing
```env
CHUNK_SIZE=300        # Smaller chunks = faster embedding
CHUNK_OVERLAP=50      # Less overlap = fewer chunks
```

### For Better Answer Quality
```env
TOP_K=7               # More context = better answers
CHUNK_SIZE=700        # Larger chunks = more context
```

### For Reduced Memory Usage
```env
CHUNK_SIZE=300        # Smaller
TOP_K=3              # Fewer
MAX_RESPONSE_LENGTH=1000  # Shorter responses
```

## Advanced Configuration

### Using Multiple GPU Cores with Ollama
```bash
CUDA_VISIBLE_DEVICES=0,1 ollama serve
```

### Custom Prompt Template

Edit `backend/app/services/rag_pipeline.py`:
```python
def _build_rag_prompt(self, query: str, context_chunks: List[str]) -> str:
    # Modify prompt instructions here
    prompt = f"""Custom instructions..."""
    return prompt
```

### Different Embedding Model

Edit `backend/app/config.py`:
```python
EMBEDDING_MODEL = "sentence-transformers/all-mpnet-base-v2"  # Higher quality
# or
EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L12-v2"  # Faster
```

## Next Steps

1. Upload sample documents
2. Try different types of questions
3. Adjust settings if needed
4. Deploy on server (see README.md for production setup)

## Getting Help

- Check API docs: http://localhost:8000/docs
- Backend logs: Monitor terminal where `python main.py` runs
- Frontend logs: Check browser console (F12)
- Vector DB status: Check `chroma_db/` directory exists
