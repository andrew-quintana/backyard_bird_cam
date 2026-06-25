# Core System Implementation TODO

## Overview
Implementation tasks for the core bird classification system components that form the foundation of the deployable test system.

## Phase 1: Core System (Weeks 1-2)

### Database Setup
- [ ] **Set up local Supabase with Docker**
  - Configure Supabase Postgres container
  - Enable pgvector extension
  - Set up basic authentication
  - Configure storage API

- [ ] **Create database schema and migrations**
  - Design images table schema
  - Create species reference table
  - Set up processing queue table
  - Add embedding column (vector(512))
  - Create indexes for performance

- [ ] **Configure storage buckets**
  - Create 'images' bucket for original files
  - Create 'thumbnails' bucket for processed images
  - Set up bucket policies and access controls
  - Configure signed URL generation

### Image Processing Service
- [ ] **Build image ingestion service**
  - Implement directory monitoring (polling-based)
  - Add image file validation and filtering
  - Extract EXIF metadata from images
  - Calculate image hashes for deduplication

- [ ] **Implement thumbnail generation**
  - Create multiple thumbnail sizes (150px, 300px, 600px)
  - Optimize image quality and compression
  - Upload thumbnails to storage bucket
  - Store thumbnail paths in database

- [ ] **Integrate classification API**
  - Set up HuggingFace API client
  - Implement image classification workflow
  - Add retry logic and error handling
  - Store classification results and confidence scores

### API Layer
- [ ] **Create API endpoints for UI integration**
  - GET /api/images - List images with pagination
  - GET /api/images/:id - Get specific image details
  - GET /api/species - List detected bird species
  - GET /api/status - System health and statistics
  - POST /api/export - Generate data exports

- [ ] **Implement data serialization**
  - Design JSON response formats
  - Add proper error handling and status codes
  - Configure CORS for development
  - Implement basic rate limiting

### Data Flow Validation
- [ ] **Validate end-to-end data flow**
  - Test image detection → upload → classification → storage
  - Verify database consistency and integrity
  - Check thumbnail generation and access
  - Validate API responses and data formats

- [ ] **Error handling and logging**
  - Implement comprehensive error logging
  - Add processing status tracking
  - Create health check endpoints
  - Set up monitoring and alerting

### Configuration Management
- [ ] **Environment-based configuration**
  - Create .env template with required variables
  - Implement configuration validation
  - Add support for multiple camera paths
  - Configure API keys and secrets management

- [ ] **Service orchestration**
  - Create Docker Compose configuration
  - Define service dependencies and startup order
  - Configure volume mounts and networking
  - Add development vs production configuration

## Success Criteria
- [ ] Images automatically detected and processed from camera directory
- [ ] Classifications successfully stored in database with metadata
- [ ] API endpoints return correct data in expected format
- [ ] All services start successfully with docker-compose up
- [ ] End-to-end processing completes without manual intervention

## Dependencies
- Docker and Docker Compose installed
- HuggingFace API key for classification
- Camera directory with test images
- Minimum 8GB RAM and 100GB disk space

## Testing Strategy
- Unit tests for individual service components
- Integration tests for API endpoints
- End-to-end tests with sample image dataset
- Performance tests with large image batches
- Error condition testing (API failures, disk full, etc.)

## Deliverables
1. Working Supabase instance with schema
2. Image processing service with classification
3. REST API with all required endpoints
4. Docker Compose configuration for deployment
5. Basic configuration and setup documentation