# PRD003: Image Processing Service

## Overview
Define requirements for the core image processing service that monitors camera directories, processes images, and manages the classification workflow.

## Requirements

### Functional Requirements

#### File Monitoring
- **FR-001**: Camera directory monitoring
  - Watch specified directories for new image files
  - Support multiple camera sources simultaneously
  - Handle file system events (create, modify, move)
  - Configurable polling intervals and debouncing

#### Image Processing
- **FR-002**: Image ingestion pipeline
  - Validate image file formats and integrity
  - Extract EXIF metadata (timestamp, camera settings, GPS)
  - Generate thumbnails in multiple sizes
  - Calculate image hashes for deduplication

#### Classification Workflow
- **FR-003**: ML classification integration
  - Submit images to external classification API
  - Retry failed classifications with exponential backoff
  - Store classification results and confidence scores
  - Support batch processing for efficiency

#### Data Management
- **FR-004**: Database integration
  - Store image metadata in Supabase
  - Update processing status throughout pipeline
  - Upload images and thumbnails to storage buckets
  - Maintain processing queue and error logs

### Technical Requirements

#### Performance
- **TR-001**: Processing efficiency
  - Process images as they arrive (real-time)
  - Batch multiple images for API efficiency
  - Configurable concurrency limits
  - Memory-efficient image handling

#### Reliability
- **TR-002**: Error handling and recovery
  - Graceful handling of API failures
  - Retry mechanisms for transient errors
  - Dead letter queue for failed processing
  - Comprehensive logging and monitoring

#### Configuration
- **TR-003**: Flexible configuration
  - Environment-based configuration
  - Configurable classification thresholds
  - Adjustable processing parameters
  - Hot-reloading of configuration changes

## Service Architecture

### Components
- **FileWatcher**: Monitors directories for new images
- **ImageProcessor**: Handles image validation and thumbnail generation
- **ClassificationClient**: Manages ML API interactions
- **DatabaseClient**: Handles Supabase operations
- **QueueManager**: Manages processing queue and retries

### Processing Pipeline
1. **Detection**: New image detected in watch directory
2. **Validation**: Verify image format and integrity
3. **Extraction**: Extract EXIF metadata
4. **Storage**: Upload to Supabase storage
5. **Thumbnail**: Generate and upload thumbnails
6. **Classification**: Submit to ML API
7. **Database**: Store results and update status

## Configuration Format
```json
{
  "cameras": [
    {
      "name": "front_yard",
      "path": "/path/to/camera1",
      "enabled": true
    }
  ],
  "processing": {
    "batch_size": 5,
    "max_concurrent": 3,
    "retry_attempts": 3,
    "confidence_threshold": 0.7
  },
  "thumbnails": {
    "sizes": [150, 300, 600],
    "quality": 85,
    "format": "jpeg"
  }
}
```

## API Integration
- **HuggingFace Inference API** for bird classification
- **Supabase Client** for database and storage operations
- **Health check endpoints** for monitoring

## Success Criteria
1. Detects new images within 30 seconds
2. Processes images end-to-end without manual intervention
3. Handles API failures gracefully with retries
4. Maintains processing queue during service restarts
5. Generates accurate thumbnails and metadata