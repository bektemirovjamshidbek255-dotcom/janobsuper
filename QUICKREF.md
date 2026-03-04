# Quick Reference Guide

## Project Structure
```
NotebookLM2.0/
├── backend/                              # FastAPI backend
│   ├── main.py                          # Entry point
│   ├── requirements.txt                 # Python dependencies
│   ├── test_api.py                      # Test script
│   ├── .env.example                     # Config template
│   ├── uploads/                         # Uploaded files storage
│   ├── chroma_db/                       # Vector database storage
│   └── app/
│       ├── config.py                    # Settings & configuration
│       ├── services/
│       │   ├── document_processor.py   # Text extraction & chunking
│       │   ├── vector_store.py         # Chroma DB wrapper (embeddings)
│       │   └── rag_pipeline.py         # RAG + LLM integration
│       └── routes/
│           ├── upload.py               # File upload endpoints
│           └── chat.py                 # Q&A endpoints
├── frontend/                             # Streamlit UI
│   ├── app.py                          # Main application
│   └── requirements.txt                # Python dependencies
├── README.md                           # Main documentation
├── INSTALLATION.md                     # Setup guide
├── TUTORIAL.md                         # Usage guide
├── docker-compose.yml                  # Docker orchestration
├── Dockerfile                          # Backend container
└── .env.example                        # Environment template
```

## Quick Commands

### Setup
```bash
# Backend setup
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Frontend setup (separate terminal)
cd frontend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### Run
```bash
# Terminal 1: Backend
cd backend && source venv/bin/activate && python main.py

# Terminal 2: Frontend
cd frontend && source venv/bin/activate && streamlit run app.py

# Terminal 3: Ollama (optional)
ollama serve
```

### Test
```bash
# Run test suite
cd backend && source venv/bin/activate && python test_api.py

# Or test manually
curl http://localhost:8000/health
curl -X POST http://localhost:8000/api/ask \
  -H "Content-Type: application/json" \
  -d '{"question":"test"}'
```

### Docker
```bash
# Start all services
docker-compose up --build

# Stop services
docker-compose down

# Check logs
docker-compose logs -f backend
docker-compose logs -f frontend
```

## Configuration

### .env File (backend/.env)
```env
# LLM Configuration
OPENAI_API_KEY=sk-...              # OR use:
USE_OLLAMA=true
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=mistral

# Document Processing
CHUNK_SIZE=500
CHUNK_OVERLAP=100
TOP_K=5

# Response Settings
MAX_RESPONSE_LENGTH=2000
MIN_EXAMPLES_PER_RESPONSE=1
INCLUDE_CITATIONS=true
```

## API Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| POST | `/api/upload` | Upload document |
| GET | `/api/documents` | List documents |
| DELETE | `/api/documents/{name}` | Delete document |
| POST | `/api/clear` | Clear all documents |
| POST | `/api/ask` | Ask question (full RAG) |
| POST | `/api/search` | Search documents |
| GET | `/health` | Health check |

## Key Files Explained

### backend/app/config.py
- Default settings
- LLM options
- Chunking parameters

### backend/app/services/document_processor.py
- Extracts text from PDF/DOCX/TXT
- Splits text into chunks
- Creates metadata

### backend/app/services/vector_store.py
- Manages Chroma database
- Embeds chunks to vectors
- Handles search queries

### backend/app/services/rag_pipeline.py
- Retrieves relevant chunks
- Builds prompts for LLM
- Generates final answers

### backend/app/routes/upload.py
- Handles file uploads
- Manages document list
- Deletion/cleanup

### backend/app/routes/chat.py
- Question endpoint
- Search endpoint
- Response formatting

### frontend/app.py
- Streamlit UI
- Doc upload interface
- Chat/question interface
- Result display

## Typical Workflow

1. **Upload** → POST /api/upload → Files chunked → Embeddings created → Stored in Chroma
2. **Question** → POST /api/ask → Embedded → Top-K search → LLM context → Answer generated
3. **Display** → Frontend shows answer → Sources → Retrieved chunks

## Performance Metrics

| Operation | Time | Notes |
|-----------|------|-------|
| Upload PDF | 2-5s | Depends on file size |
| Chunk embedding | 1-3s | ~100-200 chunks per doc |
| Search (top-5) | <1s | Vector similarity |
| LLM generation | 5-15s | Mistral; 2-5s for OpenAI |
| **Total** | **10-30s** | End-to-end with Mistral |

## Troubleshooting Checklists

### Backend Won't Start
- [ ] Python 3.10+ installed?
- [ ] Virtual env activated?
- [ ] `pip install -r requirements.txt` succeeded?
- [ ] Port 8000 is free?
- [ ] Check console for error messages

### API Connect Error
- [ ] Backend running? (`python main.py`)
- [ ] Check: `curl http://localhost:8000/health`
- [ ] Port 8000 open? (`netstat -ano | findstr :8000`)
- [ ] Firewall blocking?

### Upload Fails
- [ ] File format correct? (PDF, DOCX, TXT only)
- [ ] File not corrupted?
- [ ] uploads/ directory exists?
- [ ] Sufficient disk space?

### Slow Answers
- [ ] Reduce CHUNK_SIZE in .env
- [ ] Reduce TOP_K (try 3)
- [ ] Switch to OpenAI if using Ollama
- [ ] Check GPU? (`ollama serve` with CUDA)

### Out of Memory
- [ ] Reduce CHUNK_SIZE
- [ ] Reduce TOP_K
- [ ] Delete large documents
- [ ] Close other apps

### Poor Quality Answers
- [ ] Increase TOP_K (try 7-10)
- [ ] Increase CHUNK_SIZE
- [ ] Better embedding model (mpnet instead of MiniLM)
- [ ] Better LLM (OpenAI > Mistral > Neural-Chat)

## Port Usage

| Port | Service | URL |
|------|---------|-----|
| 8000 | FastAPI Backend | http://localhost:8000 |
| 8501 | Streamlit UI | http://localhost:8501 |
| 11434 | Ollama | http://localhost:11434 |

## LLM Cost Comparison

| Option | Cost/Month | Quality | Speed | Setup |
|--------|-----------|---------|-------|-------|
| OpenAI GPT-3.5 | $5-20 | Excellent | Fast | Easy |
| Ollama Mistral | $0 | Good | Medium | Medium |
| Ollama Llama2 | $0 | Good | Medium | Medium |
| Ollama Neural | $0 | Fair | Fast | Medium |

## External Resources

- **Sentence-Transformers**: https://www.sbert.net
- **Chroma DB**: https://docs.trychroma.com
- **FastAPI**: https://fastapi.tiangolo.com
- **Streamlit**: https://docs.streamlit.io
- **Ollama**: https://ollama.ai
- **OpenAI API**: https://platform.openai.com/docs

## Version Info

- Python: 3.10+
- FastAPI: 0.104.1
- Streamlit: 1.28.1
- Chroma: 0.4.19
- Sentence-Transformers: 2.2.2
- PyPDF2: 3.0.1
