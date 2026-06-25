# RFC004: ML Model Selection for Bird Classification

## Summary
Evaluate machine learning models and APIs for automated bird species classification from trail camera images.

## Background
The system requires accurate bird species identification from images captured by trail cameras. Models must balance accuracy, speed, cost, and deployment complexity while working well with typical wildlife photography conditions.

## Options Considered

### Option 1: HuggingFace Hosted Models
**Description:** Use pre-trained models via HuggingFace Inference API

**Available Models:**
- `microsoft/resnet-50`: General image classification
- `google/vit-base-patch16-224`: Vision Transformer
- `timm/tf_efficientnet_b0`: EfficientNet architecture
- Custom fine-tuned bird classification models

**Pros:**
- No local compute requirements
- Managed scaling and availability
- Easy API integration
- Multiple model options available
- Pre-trained on large datasets

**Cons:**
- API costs scale with usage
- Network dependency for classification
- Data privacy concerns (images sent to cloud)
- Rate limiting and quotas
- Limited customization

**Cost:** ~$0.06 per 1000 images

### Option 2: Local Model Deployment
**Description:** Deploy models locally using PyTorch/TensorFlow

**Model Options:**
- Fine-tuned ResNet/EfficientNet on bird datasets
- YOLOv8 for bird detection + classification
- Custom CNN trained on eBird dataset

**Pros:**
- Complete data privacy (offline processing)
- No ongoing API costs
- Full control over model performance
- Faster inference (no network latency)
- Can customize for specific bird species

**Cons:**
- Requires GPU for reasonable performance
- Model deployment complexity
- Need to manage model updates
- Limited to available training data
- Higher memory and compute requirements

### Option 3: Hybrid Approach
**Description:** Local preprocessing + cloud classification

**Implementation:**
- Local bird detection (YOLO) to crop bird regions
- Cloud API for species classification of cropped birds
- Fallback to local classification when offline

**Pros:**
- Reduced API costs (only bird regions classified)
- Better accuracy (focused on bird regions)
- Offline capability with reduced accuracy
- Privacy option for sensitive locations

**Cons:**
- Complex deployment (multiple models)
- Higher latency (two-stage processing)
- Additional development overhead

### Option 4: Specialized Bird APIs
**Description:** Use dedicated bird identification services

**Services:**
- iNaturalist API
- eBird/Merlin API
- BirdNET API (Cornell Lab)

**Pros:**
- Specialized for bird identification
- High accuracy on common species
- Maintained by ornithology experts
- Rich metadata (migration patterns, etc.)

**Cons:**
- API dependency and costs
- Limited availability or rate limits
- May not work well with trail camera image quality
- Research/non-commercial use restrictions

## Evaluation Criteria

### Accuracy Requirements
- **Primary goal**: >85% accuracy on common backyard birds
- **Secondary goal**: >70% accuracy on regional species
- **Acceptable**: Confidence scoring for uncertain classifications

### Performance Requirements
- **Latency**: <30 seconds per image (including thumbnails)
- **Throughput**: Process 100+ images per day
- **Availability**: Work offline for core functionality

### Cost Considerations
- **Budget**: <$50/month for 1000 images/day
- **Scaling**: Linear cost scaling acceptable
- **Free tier**: Prefer options with generous free usage

### Deployment Complexity
- **Integration**: Simple API integration preferred
- **Dependencies**: Minimal additional infrastructure
- **Maintenance**: Low ongoing maintenance requirements

## Decision Matrix

| Criteria | HuggingFace API | Local Models | Hybrid | Specialized APIs |
|----------|----------------|--------------|--------|------------------|
| Accuracy | ⚠️ General models | ✅ Can fine-tune | ✅ Best of both | ✅ Bird-specific |
| Cost | ⚠️ Per-request | ✅ One-time setup | ⚠️ Reduced usage | ❌ Often expensive |
| Privacy | ❌ Cloud processing | ✅ Fully local | ⚠️ Partial | ❌ Cloud processing |
| Deployment | ✅ API only | ❌ Complex setup | ❌ Very complex | ✅ API only |
| Offline Support | ❌ None | ✅ Full | ⚠️ Degraded | ❌ None |
| Performance | ✅ Managed scaling | ⚠️ Hardware dependent | ⚠️ Two-stage | ✅ Optimized |

## Recommendation: HuggingFace API with Local Fallback

**Decision:** Primary: HuggingFace Inference API, Secondary: Local backup model

**Rationale:**
1. **Deployment simplicity**: Aligns with containerized deployment goal
2. **Accuracy**: Access to state-of-the-art pre-trained models
3. **Cost predictability**: Pay-per-use model fits testing phase
4. **Development speed**: Faster to implement and iterate

**Implementation Strategy:**
```python
class BirdClassifier:
    def __init__(self):
        self.hf_client = HuggingFaceInferenceAPI(api_key=config.hf_api_key)
        self.local_model = None  # Load if offline mode needed
    
    def classify_image(self, image_path):
        try:
            # Primary: HuggingFace API
            return self.hf_client.classify(image_path)
        except (NetworkError, APIError) as e:
            # Fallback: Local model or skip
            if self.local_model:
                return self.local_model.classify(image_path)
            else:
                return {"species": "unknown", "confidence": 0.0, "error": str(e)}
```

### Selected Model
**Primary Model:** `google/vit-base-patch16-224` fine-tuned on bird dataset
- Good performance on natural images
- Reasonable inference speed
- Available through HuggingFace API

**Fallback Strategy:**
- Log failed classifications for later processing
- Implement retry logic with exponential backoff
- Option to batch process during low-usage periods

## Implementation Plan

### Phase 1: Basic Integration (Week 1)
- Set up HuggingFace API client
- Implement basic classification workflow
- Add confidence thresholding
- Create error handling and logging

### Phase 2: Optimization (Week 2)
- Implement retry logic and backoff
- Add batch processing for efficiency
- Optimize image preprocessing (resize, format)
- Add classification result caching

### Phase 3: Enhancement (Future)
- Evaluate specialized bird models
- Implement local model fallback
- Add species confidence calibration
- Create model performance monitoring

## Model Evaluation Plan

### Test Dataset
- Collect 100 sample images from target trail cameras
- Include common backyard bird species
- Vary lighting conditions and image quality
- Include non-bird images for false positive testing

### Metrics to Track
- **Accuracy**: Correct species identification rate
- **Precision/Recall**: Per-species performance
- **Confidence Calibration**: Relationship between confidence scores and accuracy
- **Latency**: Time from image submission to result
- **Cost**: API usage costs over time

### Success Criteria
- >85% accuracy on common species (robin, cardinal, blue jay)
- >70% accuracy on less common regional birds
- <5% false positive rate on non-bird images
- Average latency <10 seconds per image
- Monthly costs <$50 for expected usage

## Migration Strategy

### Future Model Upgrades
1. **Specialized Models**: Migrate to bird-specific models when available
2. **Local Deployment**: Add local model option for privacy-sensitive deployments
3. **Custom Training**: Fine-tune models on collected trail camera data
4. **Multi-model Ensemble**: Combine multiple models for better accuracy

### Performance Monitoring
- Track model accuracy over time
- Monitor API costs and usage patterns
- Collect misclassification examples for model improvement
- Benchmark against alternative models periodically