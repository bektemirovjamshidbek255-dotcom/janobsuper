# Deployment Checklist & Getting Started

## Pre-Launch Checklist

### 1. Environment Setup ✓
- [ ] Python 3.10+ installed and working
- [ ] Git installed (for version control)
- [ ] Virtual environments ready (venv created)
- [ ] All dependencies installed via pip
- [ ] .env file configured with API keys (if using OpenAI) or Ollama path

### 2. Backend Setup ✓
- [ ] backend/main.py runs without errors: `python main.py`
- [ ] API health check responds: `curl http://localhost:8000/health`
- [ ] API documentation loads: http://localhost:8000/docs
- [ ] Chroma database initializes without errors
- [ ] directories created: uploads/, chroma_db/

### 3. Frontend Setup ✓
- [ ] frontend/app.py runs: `streamlit run app.py`
- [ ] Web UI loads: http://localhost:8501
- [ ] Can connect to backend (no "Cannot connect" errors)
- [ ] File upload widget appears

### 4. LLM Configuration ✓
Choose ONE of:
- [ ] **OpenAI**: API key obtained and tested
  ```bash
  curl -H "Authorization: Bearer $OPENAI_API_KEY" \
    https://api.openai.com/v1/models
  ```
- [ ] **Ollama**: Service running and model downloaded
  ```bash
  ollama serve
  # In another terminal:
  ollama pull mistral
  ```

### 5. Testing ✓
- [ ] Run test script: `python test_api.py` (in backend directory)
- [ ] Upload test document (test_document.txt created)
- [ ] Ask test question
- [ ] Verify answer contains citations
- [ ] Check retrieved chunks are displayed

### 6. Documentation ✓
- [ ] README.md reviewed
- [ ] INSTALLATION.md followed
- [ ] TUTORIAL.md checked for use cases
- [ ] QUICKREF.md bookmarked
- [ ] API documentation understood

---

## First-Time Usage Guide

### For Non-Technical Users

1. **Startup:**
   ```bash
   # Windows
   start.bat
   
   # Mac/Linux
   bash start.sh
   ```

2. **Access Application:**
   - Open: http://localhost:8501
   - Should see document upload area

3. **Upload Documents:**
   - Drag and drop PDF, DOCX, or TXT files
   - Wait for "✓ uploaded" message
   - Documents appear in sidebar list

4. **Ask Questions:**
   - Type question in text area
   - Click "Get Answer"
   - Wait for response (10-30 seconds)
   - Read answer with source citations
   - Click "Show Retrieved Chunks" to verify sources

5. **Tips:**
   - Be specific with questions
   - Use keywords from documents
   - Ask one question at a time
   - If slow, reduce document size

---

## Common Starting Issues & Solutions

### "Module not found" Error

**Problem:**
```
ModuleNotFoundError: No module named 'fastapi'
```

**Solution:**
```bash
# Ensure virtual environment is activated
# Windows:
cd backend
venv\Scripts\activate

# Linux/Mac:
cd backend
source venv/bin/activate

# Then reinstall
pip install -r requirements.txt
```

### "Connection refused" Error

**Problem:**
```
Cannot connect to http://localhost:8000
```

**Solution:**
```bash
# 1. Verify backend is running
curl http://localhost:8000/health

# 2. If not running, start it:
cd backend && python main.py

# 3. Check port is not used:
# Windows:
netstat -ano | findstr :8000

# Linux:
lsof -i :8000

# 4. If port in use, change it in main.py:
uvicorn.run(app, host="0.0.0.0", port=8001)
```

### "Ollama not available" Warning

**Problem:**
```
Cannot connect to Ollama at http://localhost:11434
```

**Solution:**
```bash
# Option A: Start Ollama
ollama serve

# Option B: Use OpenAI instead
# Set in .env:
OPENAI_API_KEY=sk-your-key
USE_OLLAMA=false
```

### Document Upload Fails

**Problem:**
```
Failed to upload: File type not supported
```

**Solution:**
- Check file ends in .pdf, .docx, or .txt
- File must be readable (not corrupted)
- For Windows: Ensure filename doesn't have special characters
- Try smaller file (test.txt first)

### Slow Responses

**Problem:**
```
Takes 60+ seconds for answer
```

**Solution:**
```env
# In backend/.env, reduce context:
CHUNK_SIZE=300
TOP_K=3

# Or switch to faster model:
OLLAMA_MODEL=neural-chat

# Or use OpenAI (fastest):
USE_OLLAMA=false
OPENAI_API_KEY=sk-...
```

---

## Next Steps After Setup

### 1. Basic Testing (10 minutes)
- [ ] Upload 1-2 sample documents
- [ ] Ask simple questions
- [ ] Verify answers have citations
- [ ] Delete test documents

### 2. Real Usage (Start here)
- [ ] Upload your own documents
- [ ] Ask meaningful questions
- [ ] Adjust settings if needed (CHUNK_SIZE, TOP_K)
- [ ] Try different LLMs if available

### 3. Customization (Optional)
- [ ] Modify prompt template (see TUTORIAL.md)
- [ ] Change embedding model
- [ ] Customize UI appearance
- [ ] Add custom CSS styling

### 4. Production (If needed)
- [ ] Deploy to server (cloud, local machine)
- [ ] Set up domain/DNS
- [ ] Configure SSL/TLS (HTTPS)
- [ ] Add authentication
- [ ] Set up monitoring & logging
- [ ] Enable rate limiting

---

## Performance Expectations

### Response Times (Typical)

| Operation | Time |
|-----------|------|
| Document upload (PDF) | 2-5 seconds |
| Vectorization indexing | 1-3 seconds |
| Search query | <500 ms |
| LLM answer generation | 5-15 seconds |
| **Total (upload + Q&A)** | **15-30 seconds** |

### With OpenAI
- LLM only: 2-5 seconds (faster)
- **Total**: **5-10 seconds**

### With Fast Settings
- CHUNK_SIZE=300, TOP_K=3
- **Total**: **10-20 seconds**

---

## Success Indicators

✓ You've successfully set up NotebookLM Pro when:

1. **Backend Ready**
   - http://localhost:8000/health returns: `{"status":"ok",...}`
   - http://localhost:8000/docs shows interactive API docs

2. **Frontend Ready**
   - http://localhost:8501 loads without errors
   - Sidebar shows "Loaded: 0" documents

3. **Documents Index**
   - Upload document succeeds
   - ✓ message appears
   - Document appears in sidebar list

4. **Q&A Works**
   - Can ask question
   - Get answer within reasonable time (10-30s)
   - Answer mentions source documents
   - "Show Retrieved Chunks" shows relevant content

5. **Citation Working**
   - Answers include [Source 1], [Source 2], etc.
   - Retrieved chunks match answer content
   - Document names are correct

---

## Getting Help

### Problem? Check These Resources

1. **Quick Reference**: [QUICKREF.md](QUICKREF.md)
2. **Detailed Guide**: [TUTORIAL.md](TUTORIAL.md)
3. **Setup Help**: [INSTALLATION.md](INSTALLATION.md)
4. **Architecture**: [ARCHITECTURE.md](ARCHITECTURE.md)
5. **Configurations**: [CONFIGS.md](CONFIGS.md)

### Debug Methods

```bash
# Check Backend Logs
# Look at terminal where "python main.py" runs
# Errors appear in real-time

# Test API Directly
curl http://localhost:8000/api/documents
curl -X POST http://localhost:8000/api/ask \
  -H "Content-Type: application/json" \
  -d '{"question":"test"}'

# Check Database Status
# Verify chroma_db/ directory exists
# Should contain *.parquet files

# Profile Performance
# Frontend shows response time in brackets
# [Model used]: [Response generated by X model]
```

### Report Issues

If something doesn't work:

1. **Check logs** (backend terminal output)
2. **Verify prerequisite** (Python, ports, .env)
3. **Test with simple case** (small text file, simple question)
4. **Check documentation** (README, INSTALLATION, TUTORIAL)
5. **Review configuration** (.env is correct, paths valid)

---

## Quick Start Summary

```bash
# 1. Setup (one-time)
cd backend && python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt

# 2. Start Backend (Terminal 1)
python main.py

# 3. Start Frontend (Terminal 2)
cd ../frontend
pip install -r requirements.txt
streamlit run app.py

# 4. Access
# Open: http://localhost:8501

# 5. Try it!
# - Upload a .pdf or .txt file
# - Ask a question
# - Get answer with citations
```

---

## Benchmarking Your Setup

To understand performance on your hardware:

```bash
# Run included test
cd backend && python test_api.py

# Notes results:
# - Upload time
# - Embedding time per document
# - Search speed
# - Answer generation time
# - Total response time

# Adjust settings if needed
# See CONFIGS.md for recommendations
```

---

## Troubleshooting Matrix

| Symptom | Cause | Solution |
|---------|-------|----------|
| "Port already in use" | Service running | Change port or kill process |
| "Cannot import module" | Missing dependency | `pip install -r requirements.txt` |
| "ModuleNotFoundError" | Virtual env not active | `source venv/bin/activate` |
| "Connection refused" | Backend not running | `python main.py` |
| "Request timeout" | Response too slow | Reduce CHUNK_SIZE |
| "Out of memory" | Document too large | Split document or reduce TOP_K |
| "Poor answer quality" | Insufficient context | Increase CHUNK_SIZE or TOP_K |
| "Hallucination/wrong info" | Bad embedding retrieval | Check source documents |

---

**You're ready!** 🚀

Start with [TUTORIAL.md](TUTORIAL.md) for detailed usage examples and customization guides.
