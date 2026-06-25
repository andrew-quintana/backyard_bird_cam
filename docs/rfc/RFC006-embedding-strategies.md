# RFC006: Image Embedding Generation Strategies

## Summary
Evaluate approaches for generating and using image embeddings to enable "find similar birds" functionality and advanced search capabilities.

## Background
Future features will include similarity search ("find birds that look like this one") and potentially clustering/grouping of similar bird sightings. This requires generating high-quality image embeddings that capture visual similarity.

## Options Considered

### Option 1: Pre-trained Vision Models (CLIP/ResNet)
**Description:** Use embeddings from models trained on general image datasets

**Available Models:**
- **OpenAI CLIP**: Multi-modal (image + text) embeddings
- **ResNet features**: CNN feature vectors from classification layers
- **EfficientNet**: Lightweight CNN embeddings
- **Vision Transformer (ViT)**: Transformer-based image embeddings

**Pros:**
- High-quality general-purpose embeddings
- No training required
- Works well for similarity search
- Multiple model options available

**Cons:**
- Not specialized for bird images
- May not capture fine-grained bird features
- Large model sizes for local deployment
- General features may include irrelevant information

### Option 2: Fine-tuned Bird-Specific Models
**Description:** Use models specifically trained on bird datasets

**Approaches:**
- Fine-tune ResNet on eBird/iNaturalist bird data
- Use existing bird classification models' feature layers
- Train siamese networks for bird similarity
- Contrastive learning on bird image pairs

**Pros:**
- Optimized for bird visual features
- Better similarity for bird-specific characteristics
- Can focus on distinguishing features (beak, plumage, size)
- Higher accuracy for bird similarity tasks

**Cons:**
- Requires training/fine-tuning process
- Limited to bird domain (less general)
- Need large bird datasets for quality
- Additional model deployment complexity

### Option 3: Multi-Scale Feature Extraction
**Description:** Combine features from multiple scales and regions

**Implementation:**
- Extract features from different CNN layers
- Focus on specific bird regions (head, wings, body)
- Combine color, texture, and shape features
- Use attention mechanisms to weight important regions

**Pros:**
- Captures multiple aspects of bird appearance
- More robust to pose and lighting variations
- Can emphasize distinctive bird features
- Flexible feature weighting

**Cons:**
- Higher computational complexity
- More complex feature engineering
- Increased storage requirements
- Difficult to tune and optimize

### Option 4: Hybrid Embedding Approach
**Description:** Combine multiple embedding types for comprehensive similarity

**Components:**
- Visual embeddings (CLIP/ResNet features)
- Metadata embeddings (time, location, camera)
- Classification confidence scores
- User feedback on similarity

**Pros:**
- Multi-modal similarity search
- Can incorporate context beyond visual features
- More comprehensive matching
- Allows weighted similarity combinations

**Cons:**
- Complex to implement and tune
- Higher storage and computational requirements
- Difficult to interpret similarity scores
- Requires careful feature normalization

## Technical Considerations

### Embedding Dimensions
- **High-dimensional (512-2048)**: More expressive but higher storage/compute
- **Medium-dimensional (256-512)**: Good balance for most use cases
- **Low-dimensional (128-256)**: Faster queries but potentially less accurate

### Storage Requirements
```
Embedding storage calculation:
- 10,000 images × 512 dimensions × 4 bytes (float32) = ~20MB
- 100,000 images × 512 dimensions × 4 bytes = ~200MB
- Storage scales linearly with image count and dimensions
```

### Query Performance
- **Exact search**: O(n) linear scan through all embeddings
- **Approximate search**: Use indexing (FAISS, Annoy) for O(log n)
- **pgvector**: Native Postgres vector search with indexing

## Decision Matrix

| Criteria | Pre-trained Models | Bird-Specific | Multi-Scale | Hybrid |
|----------|-------------------|---------------|-------------|--------|
| Implementation Complexity | ✅ Low | ⚠️ Medium | ❌ High | ❌ Very High |
| Bird Similarity Quality | ⚠️ Good | ✅ Excellent | ✅ Excellent | ✅ Best |
| General Applicability | ✅ High | ❌ Bird-only | ⚠️ Medium | ⚠️ Medium |
| Computational Requirements | ✅ Low | ⚠️ Medium | ❌ High | ❌ Very High |
| Storage Requirements | ✅ Low | ✅ Low | ❌ High | ❌ Very High |
| Deployment Simplicity | ✅ Simple | ⚠️ Medium | ❌ Complex | ❌ Very Complex |

## Recommendation: Pre-trained CLIP Embeddings

**Decision:** Use OpenAI CLIP model for initial implementation

**Rationale:**
1. **Deployment simplicity**: Aligns with containerized deployment goals
2. **Quality**: CLIP provides high-quality visual similarity
3. **Multi-modal**: Can potentially use text descriptions later
4. **Proven performance**: Well-tested on diverse image datasets
5. **Implementation speed**: Available through HuggingFace API

**Selected Model:** `openai/clip-vit-base-patch32`
- Good balance of quality and performance
- 512-dimensional embeddings
- Available via HuggingFace Inference API

## Implementation Plan

### Phase 1: Basic Embedding Generation
```python
class EmbeddingGenerator:
    def __init__(self):
        self.clip_client = HuggingFaceInferenceAPI(
            model="openai/clip-vit-base-patch32"
        )
    
    def generate_embedding(self, image_path):
        """Generate CLIP embedding for image"""
        try:
            embedding = self.clip_client.feature_extraction(image_path)
            return embedding.tolist()  # Convert to list for JSON storage
        except Exception as e:
            logger.error(f"Failed to generate embedding: {e}")
            return None
    
    def find_similar(self, query_embedding, limit=10):
        """Find similar images using cosine similarity"""
        query = """
        SELECT id, filename, embedding <=> %s as distance
        FROM images 
        WHERE embedding IS NOT NULL
        ORDER BY embedding <=> %s
        LIMIT %s
        """
        return self.db.execute(query, [query_embedding, query_embedding, limit])
```

### Phase 2: Database Integration
```sql
-- Add embedding column to images table
ALTER TABLE images ADD COLUMN embedding vector(512);

-- Create index for similarity search
CREATE INDEX ON images USING ivfflat (embedding vector_cosine_ops);

-- Example similarity query
SELECT 
    id, 
    filename, 
    classification_result,
    embedding <=> '[0.1, 0.2, ...]'::vector as similarity_score
FROM images 
WHERE embedding IS NOT NULL
ORDER BY embedding <=> '[0.1, 0.2, ...]'::vector
LIMIT 10;
```

### Phase 3: API Integration
```javascript
// API endpoint for similarity search
app.get('/api/images/:id/similar', async (req, res) => {
    const imageId = req.params.id;
    const limit = req.query.limit || 10;
    
    // Get embedding for source image
    const sourceImage = await db.getImageById(imageId);
    if (!sourceImage.embedding) {
        return res.status(404).json({error: 'Embedding not available'});
    }
    
    // Find similar images
    const similarImages = await db.findSimilarImages(
        sourceImage.embedding, 
        limit
    );
    
    res.json({
        source: sourceImage,
        similar: similarImages
    });
});
```

## Performance Optimization

### Embedding Generation
- **Batch processing**: Generate embeddings for multiple images at once
- **Async processing**: Generate embeddings in background after upload
- **Caching**: Store embeddings to avoid regeneration
- **Error handling**: Graceful degradation when embedding generation fails

### Similarity Search
- **Indexing**: Use pgvector indexes for fast approximate search
- **Caching**: Cache popular similarity queries
- **Pagination**: Limit result sets for large datasets
- **Filtering**: Combine similarity with metadata filters

## Future Enhancements

### Model Upgrades
1. **Specialized models**: Migrate to bird-specific models when available
2. **Fine-tuning**: Train custom embeddings on collected bird data
3. **Ensemble methods**: Combine multiple embedding types
4. **Real-time updates**: Regenerate embeddings for improved models

### Advanced Features
- **Clustering**: Group similar bird sightings automatically
- **Anomaly detection**: Identify unusual or rare bird appearances
- **Temporal similarity**: Find birds with similar behavior patterns
- **Location similarity**: Combine visual and geographic similarity

## Success Criteria
1. Similarity search returns visually similar birds >80% of the time
2. Query response time <2 seconds for datasets up to 10,000 images
3. Embedding generation completes within processing pipeline SLA
4. Storage requirements remain reasonable (<10% of image storage)
5. API provides intuitive similarity scoring and ranking