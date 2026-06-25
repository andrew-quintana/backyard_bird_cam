# RFC002: pgvector vs External Vector Database

## Summary
Evaluate options for storing and querying image embeddings for similarity search functionality in the bird classification system.

## Background
Future features may include "find similar birds" functionality that requires storing and querying high-dimensional image embeddings. We need to decide on the vector storage approach during initial architecture design.

## Options Considered

### Option 1: pgvector Extension
**Description:** Use pgvector extension in existing Postgres database

**Pros:**
- Single database system to manage
- ACID compliance with existing data
- Mature extension with good performance
- No additional infrastructure complexity
- Native SQL querying with vector operations

**Cons:**
- Limited to Postgres ecosystem
- Vector operations may impact database performance
- Less specialized than dedicated vector databases
- Postgres memory usage increases with vector data

**Implementation:**
```sql
-- Enable pgvector extension
CREATE EXTENSION vector;

-- Add embedding column to images table
ALTER TABLE images ADD COLUMN embedding vector(512);

-- Create index for similarity search
CREATE INDEX ON images USING ivfflat (embedding vector_cosine_ops);

-- Similarity query
SELECT id, filename, embedding <=> query_vector as distance
FROM images
ORDER BY embedding <=> query_vector
LIMIT 10;
```

### Option 2: Dedicated Vector Database (Pinecone/Weaviate)
**Description:** Use external vector database service

**Pros:**
- Optimized specifically for vector operations
- Better performance for large-scale similarity search
- Advanced features (hybrid search, filtering)
- Scalable beyond single machine

**Cons:**
- Additional service to deploy and manage
- Data synchronization complexity
- Network latency for queries
- Additional cost and complexity
- Against "self-contained" deployment goal

### Option 3: Embedded Vector Library (Faiss/Annoy)
**Description:** Use in-memory vector search library

**Pros:**
- Very fast query performance
- No additional database deployment
- Complete control over indexing

**Cons:**
- Data persistence complexity
- Memory requirements scale with data
- No ACID guarantees
- Difficult to backup and restore
- Single point of failure

## Decision Matrix

| Criteria | pgvector | External Vector DB | Embedded Library |
|----------|----------|-------------------|------------------|
| Deployment Simplicity | ✅ High | ❌ Low | ⚠️ Medium |
| Query Performance | ⚠️ Good | ✅ Excellent | ✅ Excellent |
| Data Consistency | ✅ ACID | ❌ Eventual | ❌ None |
| Operational Overhead | ✅ Low | ❌ High | ⚠️ Medium |
| Scalability | ⚠️ Limited | ✅ High | ❌ Low |
| Cost | ✅ Free | ❌ High | ✅ Free |

## Recommendation: pgvector

**Decision:** Use pgvector extension in Postgres

**Rationale:**
1. **Deployment simplicity**: Aligns with single-container deployment goal
2. **Data consistency**: Embeddings stay synchronized with image metadata
3. **Operational overhead**: No additional services to manage
4. **Cost**: No additional licensing or service costs
5. **Performance**: Sufficient for expected dataset sizes (<100K images)

**Trade-offs accepted:**
- May need to migrate to dedicated vector DB if scale exceeds Postgres capabilities
- Vector queries may impact general database performance
- Limited advanced vector search features

## Implementation Plan

### Phase 1: Basic Setup
- Add pgvector extension to Supabase Docker image
- Modify schema to include embedding column
- Create basic similarity search API endpoint

### Phase 2: Optimization
- Add appropriate vector indexes
- Implement embedding generation pipeline
- Optimize query performance

### Phase 3: Migration Path (if needed)
- Design data export for migration to external vector DB
- Implement dual-write pattern for transition
- Benchmark performance thresholds for migration decision

## Migration Criteria
Consider migration to external vector database if:
- Dataset exceeds 100,000 images
- Vector queries impact database performance significantly
- Advanced vector search features become requirements
- Multi-modal search becomes necessary

## Alternative Consideration Timeline
- **Short term (0-6 months)**: pgvector implementation
- **Medium term (6-18 months)**: Performance evaluation and optimization
- **Long term (18+ months)**: Consider dedicated vector DB if scale demands it

## Testing Strategy
1. Benchmark pgvector performance with synthetic datasets
2. Monitor database performance impact during development
3. Create migration scripts for future vector DB adoption
4. Document performance characteristics and limitations