# Complete Tutorial: NotebookLM Pro Usage & Customization

## Table of Contents
1. [Quick Start](#quick-start)
2. [Workflow Examples](#workflow-examples)
3. [Advanced Features](#advanced-features)
4. [Customization Guide](#customization-guide)
5. [Performance Optimization](#performance-optimization)
6. [Troubleshooting](#troubleshooting)

## Quick Start

### 1. Start All Services

**Terminal 1 - Backend:**
```bash
cd backend
source venv/bin/activate  # Windows: venv\Scripts\activate
python main.py
```

**Terminal 2 - Frontend:**
```bash
cd frontend
source venv/bin/activate  # Windows: venv\Scripts\activate
streamlit run app.py
```

**Terminal 3 (Optional) - Ollama:**
```bash
ollama serve
```

### 2. Access the Application

Open browser: **http://localhost:8501**

### 3. Upload Documents

1. Click "Choose files to upload" in the left panel
2. Select PDF, DOCX, or TXT files
3. Click "Upload Files"
4. Wait for completion message

### 4. Ask Questions

1. Type your question in the text area
2. Click "Get Answer" for full RAG response with citations
3. Or click "Search Only" to just find relevant sections

## Workflow Examples

### Example 1: Research Paper Q&A

**Setup:**
- Upload: research_paper.pdf, related_papers.pdf
- LLM: OpenAI (for best quality)

**Workflow:**
```
1. Upload papers
2. Ask: "Summarize the main contributions of this research"
3. Look for citations and examples
4. Click "Show Retrieved Chunks" to see source sections
5. Ask follow-up questions about specific results
```

**Expected Results:**
- Detailed summary with paper citations
- Key contributions with examples
- Direct quotes from papers

### Example 2: Documentation Q&A

**Setup:**
- Upload: user_manual.pdf, technical_guide.docx, faq.txt
- LLM: Mistral (fast, local)

**Workflow:**
```
1. Upload all documentation files
2. Ask: "How do I install the software?"
3. System retrieves relevant sections
4. Answer includes step-by-step instructions from docs
5. Follow-up: "What if I get an error about permissions?"
```

**Expected Results:**
- Clear instructions with page references
- Relevant troubleshooting sections
- Links to specific documentation

### Example 3: Code Learning

**Setup:**
- Upload: python_tutorial.txt, code_examples.txt, api_docs.pdf
- LLM: Claude (via OpenAI API, requires subscription)

**Workflow:**
```
1. Upload programming materials
2. Ask: "Explain how list comprehension works in Python"
3. Get explanation with code examples
4. Ask: "Show me a real-world use case"
5. Follow-up: "How is this different from map()?"
```

**Expected Results:**
- Clear explanations with code snippets
- Real examples from tutorial
- Comparison with similar concepts

## Advanced Features

### Feature 1: Bulk Document Management

**Upload Multiple Files:**
- Drag and drop multiple files at once
- System processes and indexes them sequentially
- View all files in sidebar

**Delete Individual Documents:**
- Click trash icon next to document name
- System removes all indexed chunks
- Reindexing happens automatically

**Clear All at Once:**
- Click "Clear All Documents" button
- Useful for switching between projects

### Feature 2: Source Verification

**Show Retrieved Chunks:**
- Check "Show Retrieved Chunks" after getting answer
- See exact text that informed the answer
- Verify information accuracy

**Document-Specific Search:**
- Use Search Only mode to find content
- Displays relevance scores (0-100%)
- Shows which sections are most relevant

### Feature 3: Multi-Language Support

**Works with any language:**
```
Can ask in: English, Chinese, Spanish, Russian, Arabic, etc.
System will:
1. Understand the question in that language
2. Search documents regardless of language
3. Respond in the same language
```

Example:
- Question: "What is machine learning?" (English)
- Question: "什么是机器学习?" (Chinese)
- Question: "¿Qué es el aprendizaje automático?" (Spanish)

All work equally well.

## Customization Guide

### 1. Customize the Prompt

Edit `backend/app/services/rag_pipeline.py`:

**Current prompt (simplified):**
```python
def _build_rag_prompt(self, query, context_chunks):
    prompt = f"""
    Answer the question using the documents.
    Include examples and cite sources.
    
    DOCUMENTS:
    {context_text}
    
    QUESTION:
    {query}
    
    ANSWER:
    """
    return prompt
```

**Custom example - Academic style:**
```python
def _build_rag_prompt(self, query, context_chunks):
    prompt = f"""
    You are an academic expert. Answer the research question 
    comprehensively with citations to provided sources.
    
    Structure your answer:
    1. Direct answer to the question
    2. Supporting evidence from sources
    3. Examples or case studies
    4. Counterarguments or limitations
    5. Conclusion with future implications
    
    CONTEXT DOCUMENTS:
    {context_text}
    
    RESEARCH QUESTION:
    {query}
    
    COMPREHENSIVE ACADEMIC ANSWER:
    """
    return prompt
```

**Custom example - Simple explanation:**
```python
def _build_rag_prompt(self, query, context_chunks):
    prompt = f"""
    Explain this like I'm 10 years old.
    Use examples and simple words.
    
    INFORMATION:
    {context_text}
    
    QUESTION:
    {query}
    
    SIMPLE EXPLANATION:
    """
    return prompt
```

### 2. Change Embedding Model

Edit `backend/app/config.py`:

```python
# Different embedding models (quality vs speed tradeoff)

# Current: Fast, lightweight
EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L6-v2"  # 384 dims, 22MB

# Better quality but slower
EMBEDDING_MODEL = "sentence-transformers/all-mpnet-base-v2"  # 768 dims, 420MB

# Best quality (requires more VRAM)
EMBEDDING_MODEL = "sentence-transformers/all-MiniLM-L12-v2"  # 384 dims, 134MB

# Multilingual support
EMBEDDING_MODEL = "sentence-transformers/multilingual-MiniLM-L12-v2"  # 384 dims, 471MB
```

After changing, restart the backend (recreates embeddings automatically on next upload).

### 3. Adjust Chunking Strategy

Edit `backend/app/config.py`:

```python
# Current settings
CHUNK_SIZE = 500          # Characters per chunk
CHUNK_OVERLAP = 100       # Overlap between chunks
TOP_K = 5                 # Number of chunks to retrieve

# For detailed documents (academic papers, legal docs)
CHUNK_SIZE = 800          # Larger chunks preserve context
CHUNK_OVERLAP = 200       # More overlap for continuity
TOP_K = 7                 # Retrieve more context

# For brief documents (FAQs, summaries)
CHUNK_SIZE = 300          # Smaller, focused chunks
CHUNK_OVERLAP = 50        # Less overlap
TOP_K = 3                 # Less context needed

# For memory-constrained systems
CHUNK_SIZE = 256          # Very small chunks
CHUNK_OVERLAP = 32
TOP_K = 2
```

### 4. Customize UI (Streamlit)

Edit `frontend/app.py`:

**Change title and description:**
```python
st.title("📚 MyDocumentAI")
st.markdown("### My Custom Q&A System")
```

**Add custom CSS:**
```python
st.markdown("""
<style>
    .main { max-width: 1400px; }
    .stButton { text-align: center; }
</style>
""", unsafe_allow_html=True)
```

**Modify response display:**
```python
# Add custom formatting to answers
st.markdown("### 🎯 Answer")
st.info(result['response'])  # Info box instead of text
```

**Add sidebar features:**
```python
with st.sidebar:
    st.subheader("Settings")
    top_k = st.slider("Number of sources:", 1, 10, 5)
    temperature = st.slider("Response creativity:", 0.0, 1.0, 0.7)
    # Use these in API calls
```

### 5. Add Custom Routes

Add new endpoint in `backend/app/routes/chat.py`:

```python
from fastapi import APIRouter

router = APIRouter()

@router.post("/summarize")
async def summarize_documents():
    """
    Get a summary of all uploaded documents
    """
    try:
        vector_store = get_vector_store()
        documents = vector_store.list_documents()
        
        # Generate summaries for each document
        summaries = {}
        for doc in documents:
            # Implement summary logic
            summaries[doc] = "..."
        
        return {
            "success": True,
            "summaries": summaries
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

## Performance Optimization

### For Speed

```env
# backend/.env
CHUNK_SIZE=300              # Smaller = faster embeddings
TOP_K=3                     # Fewer = faster search
EMBEDDING_MODEL=...MiniLM-L6-v2  # Smallest model
OLLAMA_MODEL=neural-chat    # Faster than Mistral
```

### For Quality

```env
CHUNK_SIZE=700              # Larger = more context
TOP_K=7                     # More = better coverage
EMBEDDING_MODEL=...mpnet-base-v2  # Larger model
OLLAMA_MODEL=mistral        # Better quality
# Or use OpenAI for best
OPENAI_API_KEY=sk-...
```

### For Memory

```env
CHUNK_SIZE=200              # Very small
CHUNK_OVERLAP=25            # Minimal
TOP_K=2                     # Only essential
EMBEDDING_MODEL=...MiniLM-L6-v2
```

### GPU Acceleration (Ollama)

```bash
# Check GPU support
ollama --version

# Use GPU (if cuda compatible)
CUDA_VISIBLE_DEVICES=0 ollama serve

# Or enable for specific model
ollama run mistral --gpu=16gb
```

## Troubleshooting

### Problem 1: Slow Answer Generation

**Symptoms:** Takes 30+ seconds to get answer

**Solutions:**
```python
# In .env:
CHUNK_SIZE=300          # Reduce to speed up embedding
TOP_K=3                 # Fewer chunks = faster LLM

# Or use faster model:
OLLAMA_MODEL=neural-chat  # ~30s/answer
# Instead of:
OLLAMA_MODEL=mistral    # ~45s/answer

# Or switch to OpenAI (if you have API key):
# Much faster: ~5-10s/answer
OPENAI_API_KEY=sk-...
```

### Problem 2: Out of Memory Error

**Symptoms:** Python crashes with "MemoryError"

**Solutions:**
```env
# Reduce batch sizes
CHUNK_SIZE=200
TOP_K=2

# Use smaller embedding model
EMBEDDING_MODEL=sentence-transformers/all-MiniLM-L6-v2

# Reduce response length
MAX_RESPONSE_LENGTH=800
```

### Problem 3: Poor Answer Quality

**Symptoms:** Answers are vague or wrong

**Solutions:**
```env
# Increase context
CHUNK_SIZE=700
TOP_K=7

# Better embedding model
EMBEDDING_MODEL=sentence-transformers/all-mpnet-base-v2

# Switch to better LLM
# Use OpenAI instead of Ollama (if budget allows)
OPENAI_API_KEY=sk-...
```

### Problem 4: Document Not Found in Sources

**Symptoms:** Upload succeeds but document can't be searched

**Solutions:**
```bash
# Check file format
# Only PDF, DOCX, TXT are supported

# Check file size
curl -I file.pdf | grep Content-Length
# If larger than system RAM, may fail

# Clear and re-upload
POST http://localhost:8000/api/clear
# Then re-upload document

# Check backend logs for errors
# Look for "Error processing document"
```

### Problem 5: API Connection Error

**Symptoms:** "Cannot connect to http://localhost:8000"

**Solutions:**
```bash
# Check if backend is running
curl http://localhost:8000/health
# Should return: {"status":"ok",...}

# Restart backend
# In backend terminal, press Ctrl+C
# Then: python main.py

# Check port is available
# Windows: netstat -ano | findstr :8000
# Linux: lsof -i :8000

# If port taken, change .env
SERVER_PORT=8001  # Use different port
```

## API Documentation

### Interactive API Docs

Once backend is running, visit: **http://localhost:8000/docs**

This shows:
- All available endpoints
- Request/response schemas
- Try-it-out interface
- Example requests

### Common API Usage

```bash
# Upload document
curl -X POST http://localhost:8000/api/upload \
  -F "file=@myfile.pdf"

# Ask question
curl -X POST http://localhost:8000/api/ask \
  -H "Content-Type: application/json" \
  -d '{"question":"What is this about?","top_k":5}'

# List documents
curl http://localhost:8000/api/documents

# Delete document
curl -X DELETE http://localhost:8000/api/documents/myfile.pdf

# Clear all
curl -X POST http://localhost:8000/api/clear

# Search without LLM
curl -X POST http://localhost:8000/api/search \
  -H "Content-Type: application/json" \
  -d '{"question":"find...","top_k":3}'
```

## Next Steps

1. **Deploy**: See README.md for production deployment
2. **Scale**: Set up load balancing for multiple API instances
3. **Enhance**: Add authentication, rate limiting, caching
4. **Monitor**: Set up error tracking and usage metrics
5. **Expand**: Add document summarization, multi-turn chat

---

**Need help?** Check:
- API docs: http://localhost:8000/docs
- Backend logs: Terminal where `python main.py` runs
- Source code: `backend/app/services/` and `frontend/app.py`
