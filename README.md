# NotebookLM Pro - Document-Based Question Answering System

A NotebookLM-like application for uploading documents and asking questions based on their content. Built with Python FastAPI, Streamlit, and RAG (Retrieval-Augmented Generation) using vector embeddings.

## Features

✨ **Core Features:**
- 📄 **Multi-format support**: PDF, DOCX, TXT files
- 🔍 **Smart retrieval**: Vector-based document search using sentence-transformers
- 🧠 **LLM integration**: OpenAI GPT or local Ollama models
- 📝 **Detailed answers**: Responses include examples and proper citations
- 📚 **Citation tracking**: Every answer references source documents
- 🎯 **High accuracy**: RAG-based retrieval ensures context-aware answers
- 💬 **Conversation flow**: Clean, intuitive interface

## Architecture

```
NotebookLM Pro
├── Backend (FastAPI)
│   ├── Document Upload & Processing
│   ├── Text Chunking
│   ├── Vector Embeddings (sentence-transformers)
│   ├── Vector Database (Chroma)
│   ├── RAG Pipeline
│   └── LLM Integration (OpenAI/Ollama)
├── Frontend (Streamlit)
│   ├── Document Management
│   ├── Question Input
│   ├── Answer Display with Citations
│   └── Chunk Retrieval Viewer
└── Database (Chroma DB)
```

## Quick Start

### Prerequisites
- Python 3.10+
- pip or conda
- (Optional) Docker & Docker Compose
- (Optional) Ollama for local LLM

### 1. Local Setup (Without Docker)

#### Backend Setup
```bash
# Navigate to backend
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Start the server
python main.py
```

The API will be available at `http://localhost:8000`

#### Frontend Setup (in new terminal)
```bash
# Navigate to frontend
cd frontend

# Install dependencies
pip install -r requirements.txt

# Run Streamlit app
streamlit run app.py
```

The app will be available at `http://localhost:8501`

### 2. Docker Setup

```bash
# Build and run with Docker Compose
docker-compose up --build

# Access:
# - Backend API: http://localhost:8000
# - Frontend: http://localhost:8501
# - Ollama: http://localhost:11434 (optional)
```

### 3. Environment Configuration

Create `.env` file in the backend directory (copy from `.env.example`):

```env
# Option 1: Use OpenAI (requires API key)
OPENAI_API_KEY=sk-your-key-here

# Option 2: Use Ollama (local models)
USE_OLLAMA=true
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=mistral

# Document processing settings
CHUNK_SIZE=500
CHUNK_OVERLAP=100
TOP_K=5
```

## Setup with Ollama (Local LLM)

For free, offline LLM generation:

```bash
# 1. Install Ollama from https://ollama.ai

# 2. Run Ollama service
ollama serve

# 3. In another terminal, pull a model
ollama pull mistral
# or
ollama pull llama2

# 4. Update .env to use Ollama
USE_OLLAMA=true
OLLAMA_MODEL=mistral
```

## API Endpoints

### Document Management
- `POST /api/upload` - Upload a document
- `GET /api/documents` - List uploaded documents
- `DELETE /api/documents/{doc_name}` - Delete a document
- `POST /api/clear` - Clear all documents

### Question Answering
- `POST /api/ask` - Ask a question with full RAG response
- `POST /api/search` - Search documents without LLM generation
- `GET /health` - Health check

### Example Usage

```bash
# Upload a document
curl -X POST http://localhost:8000/api/upload \
  -F "file=@document.pdf"

# Ask a question
curl -X POST http://localhost:8000/api/ask \
  -H "Content-Type: application/json" \
  -d '{
    "question": "What is the main topic?",
    "top_k": 5
  }'

# Search documents
curl -X POST http://localhost:8000/api/search \
  -H "Content-Type: application/json" \
  -d '{
    "question": "find information about...",
    "top_k": 3
  }'
```

## Response Format

### Question Answer Response
```json
{
  "response": "Detailed answer with [Source 1] citations...",
  "sources": ["document1.pdf", "document2.docx"],
  "retrieved_chunks": [
    {
      "content": "Relevant text snippet...",
      "source": "document1.pdf"
    }
  ],
  "model": "gpt-3.5-turbo"
}
```

## Process Flow

1. **Document Upload**
   - File received by FastAPI
   - Text extracted (PDF → DOCX → TXT)
   - Split into overlapping chunks (500 chars avg)

2. **Vectorization**
   - Each chunk converted to embedding (384-dim vector)
   - Using sentence-transformers (all-MiniLM-L6-v2)
   - Stored in Chroma vector database

3. **Question Processing**
   - Question converted to embedding
   - Find top-5 most similar chunks using cosine similarity
   - Retrieved chunks used as context

4. **Answer Generation**
   - LLM receives:
     - Retrieved context chunks
     - Original question
     - Detailed prompt with instructions
   - LLM generates answer with citations
   - Frontend displays answer + sources

## Configuration Details

### Chunking Strategy
- **Size**: ~500 characters per chunk
- **Overlap**: 100 characters between chunks
- **Strategy**: Paragraph/sentence-aware splitting

### Embedding Model
- **Model**: `sentence-transformers/all-MiniLM-L6-v2`
- **Dimensions**: 384
- **Speed**: Fast, CPU-friendly
- **License**: Open source

### LLM Options

#### OpenAI (Recommended for quality)
- Model: GPT-3.5-turbo
- Cost: ~$0.002/1K tokens
- Quality: Excellent
- Speed: Fast

#### Ollama (Free, Local)
- Models: Mistral, Llama2, Neural Chat
- Cost: Free
- Quality: Good
- Speed: Depends on hardware

## Project Structure

```
NotebookLM2.0/
├── backend/
│   ├── main.py                    # FastAPI entry point
│   ├── app/
│   │   ├── config.py             # Configuration
│   │   ├── services/
│   │   │   ├── document_processor.py  # Text extraction & chunking
│   │   │   ├── vector_store.py       # Chroma DB wrapper
│   │   │   └── rag_pipeline.py       # RAG logic & LLM
│   │   ├── routes/
│   │   │   ├── upload.py         # Document upload endpoints
│   │   │   └── chat.py           # Q&A endpoints
│   │   └── utils/
│   ├── requirements.txt
│   ├── uploads/                  # Uploaded files storage
│   └── chroma_db/               # Vector database
├── frontend/
│   ├── app.py                   # Streamlit UI
│   └── requirements.txt
├── docker-compose.yml           # Docker orchestration
├── Dockerfile                   # Backend container
├── .env.example                # Configuration template
└── README.md
```

## Key Components Explained

### DocumentProcessor
```python
# Extracts text from files and creates chunks
processor = DocumentProcessor()
chunks = processor.process_document("file.pdf", "file.pdf")
# Returns: [{"content": "...", "source": "file.pdf", "chunk_id": "..."}, ...]
```

### VectorStore
```python
# Manages embeddings and vector database
store = VectorStore()
store.add_documents(chunks)  # Index chunks
results = store.search("query", top_k=5)  # Retrieve similar chunks
# Returns: [(content, source, similarity_score), ...]
```

### RAGPipeline
```python
# Combines retrieval and generation
pipeline = RAGPipeline()
context = pipeline.retrieve_context("question")  # Get relevant chunks
response = pipeline.generate_response("question", chunks, sources)  # LLM answer
```

## Handling Issues

### "Cannot connect to Ollama"
```bash
# Ensure Ollama is running:
ollama serve

# Or switch to OpenAI by setting OPENAI_API_KEY in .env
```

### "Model not found in Ollama"
```bash
# Pull the model first:
ollama pull mistral
# or llama2, neural-chat, etc.
```

### "Out of memory during embedding"
- Reduce CHUNK_SIZE in .env
- Use a smaller embedding model
- Reduce TOP_K for fewer retrievals

### Slow response times
- Check API logs: `curl http://localhost:8000/health`
- For Ollama: GPU acceleration works better
- Consider using OpenAI for production

## Improvements Over NotebookLM

✅ **Better Citations**: Every answer explicitly references source documents  
✅ **Examples Required**: Prompts ensure answers include concrete examples  
✅ **Hallucination Prevention**: Uses only provided context  
✅ **Source Transparency**: Shows retrieved chunks for verification  
✅ **Multi-language**: Works with documents in any language  
✅ **Cost-effective**: Supports free local models (Ollama)  
✅ **Customizable**: Easy to modify prompts and parameters  

## Performance Metrics

Based on typical setup with Mistral model:

| Operation | Time |
|-----------|------|
| Document upload (PDF) | 2-5s |
| Vectorization per file | 1-3s |
| Query processing | 3-8s |
| Answer generation | 5-15s |
| **Total end-to-end** | **10-30s** |

## Production Deployment

### Recommended Setup
```yaml
Services:
  - Backend: 2+ CPU cores, 4GB RAM
  - Ollama: GPU recommended (6GB VRAM for Mistral)
  - Vector DB: SSD preferred for faster search

Scaling:
  - Use Kubernetes for horizontal scaling
  - Load balance API requests
  - Distribute Chroma DB instances
```

### Environment Variables for Production
```env
OPENAI_API_KEY=sk-prod-key  # Use for reliability
#OR use local GPU with Ollama
OLLAMA_BASE_URL=http://ollama-server:11434
OLLAMA_MODEL=mistral

CHUNK_SIZE=500
TOP_K=5
MAX_RESPONSE_LENGTH=2000
```

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/name`
3. Commit changes: `git commit -am 'Add feature'`
4. Push: `git push origin feature/name`
5. Create Pull Request

## License

MIT License - See LICENSE file

## Support

For issues or questions:
1. Check [API Documentation](http://localhost:8000/docs)
2. Review logs: `docker-compose logs -f backend`
3. Test with: `curl http://localhost:8000/health`

## Roadmap

- [ ] Web UI improvements (React)
- [ ] Multi-turn conversations
- [ ] Document summarization
- [ ] Export conversations
- [ ] User authentication
- [ ] Rate limiting
- [ ] Advanced caching
- [ ] Link documents for cross-referencing
