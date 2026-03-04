# Advanced Configuration Examples

This file contains example configurations for different use cases.

## 1. Academic Research Setup

**Use Case**: Analyzing research papers, citations, methodology

**Configuration (backend/.env):**
```env
# Use best quality settings
EMBEDDING_MODEL=sentence-transformers/all-mpnet-base-v2
CHUNK_SIZE=700
CHUNK_OVERLAP=200
TOP_K=7

# For best quality (costs money but reliable)
OPENAI_API_KEY=sk-your-key

# Response settings
MAX_RESPONSE_LENGTH=3000
MIN_EXAMPLES_PER_RESPONSE=2
INCLUDE_CITATIONS=true
```

**Customized Prompt (backend/app/services/rag_pipeline.py):**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Source {i+1}]: {chunk}"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a rigorous academic researcher. 
    
Analyze the provided research materials and answer the question with:
1. Direct answer with academic terminology
2. Supporting evidence with proper citations [Source X]
3. Relevant statistics or case examples
4. Discussion of limitations or counterarguments
5. References to methodologies used

RESEARCH MATERIALS:
{context_text}

RESEARCH QUESTION:
{query}

ACADEMIC ANALYSIS:"""
    return prompt
```

---

## 2. Customer Support Setup

**Use Case**: FAQ documentation, troubleshooting guides, product manuals

**Configuration:**
```env
CHUNK_SIZE=400
CHUNK_OVERLAP=50
TOP_K=4

USE_OLLAMA=true
OLLAMA_MODEL=neural-chat

MAX_RESPONSE_LENGTH=1500
MIN_EXAMPLES_PER_RESPONSE=1
```

**Custom Prompt:**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Reference {i+1}]: {chunk}"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a helpful customer support specialist.
    
Provide a clear, friendly answer to the customer question:
1. Acknowledge the issue
2. Provide step-by-step solution from documentation [Reference X]
3. Include relevant tips or workarounds
4. Suggest next steps if issue persists

KNOWLEDGE BASE:
{context_text}

CUSTOMER QUESTION:
{query}

HELPFUL RESPONSE:"""
    return prompt
```

---

## 3. Medical/Technical Documentation Setup

**Use Case**: Drug interactions, procedure manuals, safety guidelines

**Configuration:**
```env
CHUNK_SIZE=600
CHUNK_OVERLAP=150
TOP_K=6

# Multilingual support for international docs
EMBEDDING_MODEL=sentence-transformers/multilingual-MiniLM-L12-v2

OPENAI_API_KEY=sk-your-key  # Use OpenAI for accuracy

MAX_RESPONSE_LENGTH=2500
MIN_EXAMPLES_PER_RESPONSE=2
INCLUDE_CITATIONS=true
```

**Custom Prompt:**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Document {i+1}]: {chunk}"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a medical/technical documentation expert.
    
Provide accurate, detailed information:
1. Clear answer based only on authoritative sources
2. Important warnings or contraindications [Document X]
3. Specific protocols or procedures
4. References and document citations
5. Disclaimers about medical/safety information

AUTHORITATIVE DOCUMENTS:
{context_text}

QUERY:
{query}

EXPERT ANSWER:"""
    return prompt
```

---

## 4. Creative Writing/Content Analysis Setup

**Use Case**: Literary analysis, writing guides, content examples

**Configuration:**
```env
CHUNK_SIZE=800
CHUNK_OVERLAP=300
TOP_K=5

USE_OLLAMA=true
OLLAMA_MODEL=mistral

MAX_RESPONSE_LENGTH=2000
MIN_EXAMPLES_PER_RESPONSE=3  # More examples for creative work
```

**Custom Prompt:**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Example {i+1}]: {chunk}"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a creative writing expert and literary analyst.
    
Provide thoughtful, creative analysis:
1. Direct answer with literary insights
2. Multiple examples from source materials [Example X]
3. Discussion of techniques and styles used
4. Creative suggestions or alternatives
5. Connections to broader themes

WRITING SAMPLES & GUIDES:
{context_text}

CREATIVE QUESTION:
{query}

DETAILED ANALYSIS:"""
    return prompt
```

---

## 5. Code Documentation Setup

**Use Case**: API docs, code examples, algorithm explanations

**Configuration:**
```env
CHUNK_SIZE=400
CHUNK_OVERLAP=100
TOP_K=6

EMBEDDING_MODEL=sentence-transformers/all-MiniLM-L6-v2

USE_OLLAMA=true
OLLAMA_MODEL=neural-chat

MAX_RESPONSE_LENGTH=1500
MIN_EXAMPLES_PER_RESPONSE=2  # Code examples are critical
```

**Custom Prompt:**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Code Reference {i+1}]:\n```\n{chunk}\n```"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a software developer and documentation expert.
    
Answer the programming question:
1. Clear explanation of concept
2. Working code examples [Code Reference X]
3. Usage patterns and best practices
4. Common gotchas or edge cases
5. Links to relevant documentation

CODE DOCUMENTATION:
{context_text}

PROGRAMMING QUESTION:
{query}

TECHNICAL EXPLANATION WITH CODE:"""
    return prompt
```

---

## 6. Legal Document Analysis Setup

**Use Case**: Contract review, legal precedents, regulation analysis

**Configuration (High Quality & Accuracy):**
```env
CHUNK_SIZE=600
CHUNK_OVERLAP=200
TOP_K=8

EMBEDDING_MODEL=sentence-transformers/all-mpnet-base-v2

OPENAI_API_KEY=sk-your-key  # Reliability critical

MAX_RESPONSE_LENGTH=3000
MIN_EXAMPLES_PER_RESPONSE=2
INCLUDE_CITATIONS=true
```

**Custom Prompt:**
```python
def _build_rag_prompt(self, query, context_chunks):
    context_text = "\n\n---\n\n".join([
        f"[Legal Document {i+1}]: {chunk}"
        for i, chunk in enumerate(context_chunks)
    ])
    
    prompt = f"""You are a legal analyst and compliance expert.
    
Provide accurate legal analysis:
1. Direct answer based on provided legal materials
2. Relevant clauses or precedents [Legal Document X]
3. Potential implications or risks
4. Applicable regulations or standards
5. Recommendations for further review
6. Disclaimers about legal advice

IMPORTANT: Base answer ONLY on provided documents.

LEGAL MATERIALS:
{context_text}

LEGAL QUERY:
{query}

LEGAL ANALYSIS:"""
    return prompt
```

**Note**: Include this disclaimer in frontend for legal contexts.

---

## 7. High-Speed FAQ Chatbot Setup

**Use Case**: Customer service chatbot, quick answers, resource-constrained

**Configuration (Speed Priority):**
```env
CHUNK_SIZE=250
CHUNK_OVERLAP=25
TOP_K=2

EMBEDDING_MODEL=sentence-transformers/all-MiniLM-L6-v2

USE_OLLAMA=true
OLLAMA_MODEL=neural-chat

MAX_RESPONSE_LENGTH=800
MIN_EXAMPLES_PER_RESPONSE=0  # Optional
```

**Deployed with Docker on modest hardware:**
- Process 100+ questions per minute
- ~2-3 seconds per question
- 2GB RAM, 1 CPU sufficient

---

## 8. Multi-Language Support Setup

**Use Case**: Documents in multiple languages, international support

**Configuration:**
```env
# Multilingual embedding model
EMBEDDING_MODEL=sentence-transformers/multilingual-MiniLM-L12-v2

CHUNK_SIZE=500
TOP_K=5

# Optional: Use OpenAI for multilingual responses
OPENAI_API_KEY=sk-your-key

MAX_RESPONSE_LENGTH=2000
```

**Key Features:**
- Same embedding space for all languages
- Can search documents in any language
- Responds in question's language
- No translation errors

---

## Performance Benchmarks

Based on typical hardware (4 cores, 8GB RAM):

| Setup | Upload Time | Avg Response | Max Docs |
|-------|------------|--------------|----------|
| High-Speed (Setup 7) | 1s | 2-3s | Unlimited |
| Normal (Setup 4) | 2-3s | 8-12s | 100+ |
| High-Quality (Setup 1) | 4-5s | 15-20s | 50 |
| Legal (Setup 6) | 3-4s | 12-18s | 30 |

---

## Upgrading Between Setups

You can switch configurations without re-uploading documents:

1. Update `.env` file
2. Restart backend `python main.py`
3. Continue using existing documents

**Exception**: Changing embedding model requires:
1. Clear all documents: `POST /api/clear`
2. Update .env with new EMBEDDING_MODEL
3. Restart backend
4. Re-upload documents (will use new embeddings)

---

## Troubleshooting by Setup

| Issue | Setup 1 | Setup 2 | Setup 3 | Solutions |
|-------|---------|---------|---------|-----------|
| Slow | ❌ | ✓ | ✓ | Reduce CHUNK_SIZE, use TOP_K=3 |
| Poor Quality | ❌ | ✓ | ✓ | Increase CHUNK_SIZE, use OpenAI |
| Memory Issues | ❌ | ✓ | ❌ | Reduce chunks, use smaller model |
| Limited Budget | ✓ | ✓ | ❌ | Use Ollama instead of OpenAI |

---

## Cost Estimation (Monthly)

- **OpenAI GPT-3.5**: ~$5-30 depending on usage
- **Ollama (Local)**: $0 (electricity only)
- **Cloud Hosting**: $20-200 depending on traffic
- **Database**: Included (Chroma local or free tier)

Choose Open source (Ollama) for cost, OpenAI for reliability.
