# NotebookLM Pro - Architecture & Design Document

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        User (Browser)                            │
│                  http://localhost:8501                           │
└────────────────────────────┬────────────────────────────────────┘
                             │
                    ┌────────▼────────┐
                    │   Streamlit UI  │
                    │   (frontend/)   │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
    ┌───▼──┐            ┌───▼──┐            ┌───▼──┐
    │Upload│            │ Chat │            │Search│
    │Files │            │Q&A   │            │Docs  │
    └───┬──┘            └───┬──┘            └───┬──┘
        │                   │                    │
        └───────────┬───────┴────────┬──────────┘
                    │                │
                    ▼                ▼
        ┌─────────────────────────────────────┐
        │      FastAPI Backend                │
        │  (backend/main.py:8000)             │
        └────────┬────────────────────────────┘
                 │
    ┌────────────┼────────────┬──────────────┐
    │            │            │              │
┌───▼────┐   ┌───▼────┐  ┌───▼────┐   ┌────▼────┐
│ routes/│   │services│  │services│   │services/│
│upload  │   │document │  │ vector │   │  rag    │
└───┬────┘   │process │   │ store  │   │pipeline │
    │        └────┬───┘   └───┬────┘   └────┬────┘
    │             │            │             │
    │             │ Chunking   │ Embeddings  │ LLM
    │             │ & Metadata │ & Storage   │ Generation
    │             │            │             │
    └─────────────┼────────────┼─────────────┘
                  │            │
              ┌───▼────┐   ┌───▼───────┐
              │Uploads/│   │chroma_db/ │
              │(Disk)  │   │(Vector DB)│
              └────────┘   └───────────┘
                               │
                    ┌──────────┴──────────┐
                    │                     │
            ┌──────▼──────┐      ┌──────▼──────┐
            │ Embeddings  │      │ Metadata    │
            │ (Vectors)   │      │ (Sources)   │
            └─────────────┘      └─────────────┘
```

## Data Flow: Document Upload to Answer

### 1. Document Upload Flow

```
User uploads PDF
        │
        ▼
[FastAPI] /api/upload receives file
        │
        ├─→ Save to uploads/
        │
        ├─→ DocumentProcessor.process_document()
        │   ├─→ extract_text_from_pdf() → Raw text
        │   └─→ chunk_text() → List[Chunks]
        │
        ├─→ Add metadata (source, chunk_id)
        │
        ├─→ VectorStore.add_documents()
        │   ├─→ SentenceTransformer.encode() → Embeddings
        │   └─→ Chroma.add() → Store in DB
        │
        └─→ Return: {success, chunks_count, message}
```

### 2. Question Answering Flow

```
User asks question
        │
        ▼
[Frontend] POST /api/ask with question
        │
        ▼
[RAG Pipeline] retrieve_context()
        │
        ├─→ Question encoded to embedding (Sentence-Transformer)
        │
        ├─→ Cosine similarity search in Chroma
        │
        └─→ Top-K most similar chunks retrieved
                │
                ▼
        Retrieved chunks + prompt template
                │
                ├─→ Option 1: Send to OpenAI (if API key set)
                │           ↓
                │        GPT-3.5-turbo
                │
                ├─→ Option 2: Send to Ollama (if running locally)
                │           ↓
                │        Mistral/Llama2/Neural-Chat
                │
                └─→ Option 3: Fallback template-based response
                            ↓
                    Simple text concatenation
                        │
                        ▼
        Response with [Source citations]
                        │
                        ▼
        Return: {response, sources, chunks, model}
                        │
                        ▼
        [Frontend] Display answer + sources
```

## Key Components Details

### Backend Architecture

```
main.py (Entry Point)
    │
    ├─→ FastAPI app initialization
    ├─→ CORS middleware setup
    ├─→ Routes registration
    │   ├─→ routes/upload.py (File upload)
    │   └─→ routes/chat.py (Q&A)
    │
    └─→ Vector store initialization
        └─→ services/vector_store.py


services/ (Business Logic)
    │
    ├─→ document_processor.py
    │   ├─→ extract_text(file) → str
    │   ├─→ chunk_text(text) → List[str]
    │   └─→ process_document(file) → List[Dict]
    │
    ├─→ vector_store.py (Chroma Wrapper)
    │   ├─→ add_documents(chunks)
    │   ├─→ search(query, top_k) → List[(content, source, score)]
    │   ├─→ list_documents()
    │   └─→ delete_document(source)
    │
    └─→ rag_pipeline.py (LLM Integration)
        ├─→ retrieve_context(query)
        ├─→ _build_rag_prompt(query, context)
        ├─→ generate_response_openai(prompt)
        ├─→ generate_response_ollama(prompt)
        └─→ generate_response(query, chunks)


routes/ (API Endpoints)
    │
    ├─→ upload.py
    │   ├─→ POST /api/upload
    │   ├─→ GET /api/documents
    │   ├─→ DELETE /api/documents/{doc_name}
    │   └─→ POST /api/clear
    │
    └─→ chat.py
        ├─→ POST /api/ask (Full RAG response)
        ├─→ POST /api/search (Search only)
        └─→ GET /health
```

### Frontend Architecture

```
app.py (Streamlit)
    │
    ├─→ Page configuration
    │   └─→ Title, layout, sidebar
    │
    ├─→ Sidebar
    │   ├─→ API configuration
    │   ├─→ Document management
    │   │   ├─→ List documents
    │   │   ├─→ Delete individual docs
    │   │   └─→ Clear all
    │   └─→ Help section
    │
    ├─→ Main content - Two columns:
    │   │
    │   ├─→ Column 1: Upload
    │   │   ├─→ File uploader widget
    │   │   ├─→ Upload button
    │   │   └─→ Help text
    │   │
    │   └─→ Column 2: Chat Interface
    │       ├─→ Question text area
    │       ├─→ Get Answer / Search buttons
    │       └─→ Results display:
    │           ├─→ Full answer with formatting
    │           ├─→ Source list
    │           ├─→ Retrieved chunks (expandable)
    │           └─→ Model used indicator
    │
    └─→ Footer
        └─→ Credit & version info
```

## Database Schema (Chroma)

```
Collection: "documents"
    │
    ├─→ Document IDs (Primary Key)
    │   └─→ Format: "{filename}_chunk_{index}"
    │
    ├─→ Embeddings (Vector)
    │   ├─→ Dimension: 384 (MiniLM model)
    │   └─→ Space: Cosine similarity
    │
    ├─→ Documents (Text Content)
    │   └─→ Original chunk text
    │
    └─→ Metadata
        ├─→ source: Filename
        ├─→ chunk_index: Position in document
        └─→ total_chunks: Total chunks in document
```

## Configuration Hierarchy

```
1. Environment Variables (.env)
   └─→ backend/.env

2. Config File (app/config.py)
   └─→ Default values, model selection

3. Request Parameters (HTTP API)
   └─→ top_k, temperature, etc.

4. Hardcoded Values
   └─→ Model names, default ports
```

## Error Handling Strategy

```
API Request
    │
    ├─→ Validation
    │   ├─→ Check required fields
    │   ├─→ Validate file types
    │   └─→ Verify file size
    │
    ├─→ Processing
    │   ├─→ Try PDF extraction
    │   ├─→ Catch and log errors
    │   └─→ Return user-friendly messages
    │
    └─→ Response
        ├─→ 200: Success with data
        ├─→ 400: Bad request (validation)
        ├─→ 404: Not found
        ├─→ 500: Server error (with details)
        └─→ Timeout: Long operations (60s)
```

## Performance Optimization Points

```
1. Embedding
   ├─→ Smaller model (MiniLM) vs better (MPNet)
   └─→ Batch processing for multiple chunks

2. Search
   ├─→ Vector similarity is fast (<100ms)
   ├─→ Limit TOP_K to reduce LLM context
   └─→ Use cosine distance metric

3. LLM Generation
   ├─→ OpenAI: 5-10s (quality)
   ├─→ Mistral: 15-20s (good balance)
   └─→ Neural-Chat: 5-10s (fast but lower quality)

4. Document Storage
   ├─→ Precomputed embeddings (not recomputed)
   ├─→ Persistent Chroma DB
   └─→ Disk-based storage efficient
```

## Security Considerations

```
Current (Development)
├─→ CORS: Allow all origins (*)
├─→ No authentication
├─→ Files stored locally
└─→ API unprotected

Production Recommendations
├─→ CORS: Restrict to known domains
├─→ Add API key authentication
├─→ Upload file size limits
├─→ Rate limiting (prevent abuse)
├─→ Input sanitization
├─→ HTTPS/TLS encryption
├─→ User session management
└─→ Audit logging
```

## Scalability Architecture

```
Single Container (Current)
    └─→ Works fine for 1-10 users
        ├─→ API: 1 instance
        ├─→ Chroma: Local file
        └─→ Embeddings: CPU

Horizontal Scaling
    ├─→ Load Balancer (nginx)
    │   └─→ Multiple API instances
    │
    ├─→ Shared Chroma DB
    │   ├─→ Chroma server mode
    │   └─→ Runs separately
    │
    └─→ GPU Server (for embeddings)
        ├─→ Faster vectorization
        └─→ Batch processing
```

## Integration Points

### External APIs

```
OpenAI GPT API
├─→ Endpoint: api.openai.com/v1/chat/completions
├─→ Rate: ~$0.002 per 1K tokens
└─→ Configuration: OPENAI_API_KEY

Ollama Local
├─→ Endpoint: localhost:11434
├─→ Cost: $0 (local inference)
└─→ Models: Mistral, Llama2, etc.
```

### Python Libraries

```
FastAPI - Web framework
├─→ Routing, validation, docs

Streamlit - Frontend
├─→ Web UI, session state, widgets

Sentence-Transformers - Embeddings
├─→ Text to vectors (384-dim)

Chroma - Vector DB
├─→ Similarity search, storage

PyPDF2, python-docx - Document parsing
├─→ Extract text from files

Requests - HTTP client
├─→ Call external APIs

Langchain - LLM utilities
├─→ Prompt templates, chains
```

## Deployment Options

```
Local Development
├─→ Python venv
├─→ FastAPI: uvicorn
└─→ Frontend: Streamlit

Docker Single Container
├─→ Backend + Frontend in one image
├─→ Chroma local
└─→ Good for small scale

Docker Compose (Recommended)
├─→ Backend service
├─→ Frontend service
├─→ Ollama service (optional)
└─→ Easy development

Kubernetes
├─→ Production grade
├─→ Horizontal scaling
├─→ Persistent volumes for DB
└─→ Load balancing
```

## File Organization Best Practices

```
Uploads Organization
├─→ One directory per user (future)
├─→ Original filename preserved
└─→ Automatic cleanup after indexing

Database Organization
├─→ Single collection (documents)
├─→ IDs: source + chunk_index
└─→ Metadata: source, position, total

Logs & Monitoring
├─→ Structured logging (future)
├─→ Error tracking (Sentry, etc.)
└─→ Performance metrics (Prometheus)
```

## Testing Strategy

```
Unit Tests
├─→ DocumentProcessor: chunk_text()
├─→ VectorStore: add/search/delete
└─→ RAG Pipeline: prompt building

Integration Tests
├─→ Upload → Index → Search → Answer
├─→ Multiple documents handling
└─→ Error scenarios

Load Tests
├─→ 100+ concurrent questions
├─→ Large document indexing
└─→ Memory/CPU limits

API Tests (test_api.py)
├─→ Health check
├─→ Upload & index
├─→ Question answering
└─→ Cleanup
```

---

This architecture provides:
- **Modularity**: Each component has single responsibility
- **Scalability**: Can be deployed as microservices
- **Maintainability**: Clear separation of concerns
- **Extensibility**: Easy to add new LLMs, embedding models
- **Reliability**: Error handling and validation throughout
