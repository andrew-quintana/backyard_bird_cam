# PRD004: UI Integration Points

## Overview
Define the API endpoints and integration requirements for the user-provided web interface to display classified bird images and system status.

## Requirements

### API Endpoints

#### Image Gallery
- **GET /api/images**: List images with pagination and filtering
  - Query parameters: species, date_range, confidence_min, limit, offset
  - Response: Array of image objects with metadata
  - Sorting: newest first by default

#### Image Details
- **GET /api/images/:id**: Get detailed image information
  - Response: Full image metadata, classification results, EXIF data
  - Include signed URLs for original and thumbnail images

#### Species Information
- **GET /api/species**: List all detected bird species
  - Response: Array of species with count and last seen date
  - Include common and scientific names

#### System Status
- **GET /api/status**: System health and processing statistics
  - Response: Service status, processing queue size, error counts
  - Include recent processing activity

#### Export Functions
- **POST /api/export**: Generate data export
  - Parameters: date range, format (CSV, JSON)
  - Response: Download link or direct file stream

### Data Formats

#### Image Object
```json
{
  "id": "uuid",
  "filename": "bird_2024_001.jpg",
  "image_url": "signed_url_to_original",
  "thumbnail_url": "signed_url_to_thumbnail",
  "classification": {
    "species": "Northern Cardinal",
    "scientific_name": "Cardinalis cardinalis",
    "confidence": 0.95,
    "alternatives": [
      {"species": "House Finch", "confidence": 0.03}
    ]
  },
  "metadata": {
    "camera": "front_yard",
    "timestamp": "2024-01-15T14:30:00Z",
    "file_size": 2048576,
    "dimensions": {"width": 1920, "height": 1080}
  },
  "exif": {
    "camera_make": "Canon",
    "camera_model": "EOS R5",
    "iso": 800,
    "aperture": "f/5.6",
    "shutter_speed": "1/250"
  }
}
```

#### Status Object
```json
{
  "status": "healthy",
  "services": {
    "database": "connected",
    "storage": "connected",
    "classifier": "available"
  },
  "statistics": {
    "total_images": 1542,
    "processed_today": 23,
    "queue_size": 5,
    "error_count": 2
  },
  "last_updated": "2024-01-15T14:35:00Z"
}
```

### Technical Requirements

#### Authentication
- **TR-001**: Optional API key authentication
  - Environment variable for API key
  - Header-based authentication: `Authorization: Bearer <key>`
  - Bypass authentication for local development

#### CORS Configuration
- **TR-002**: Cross-origin request support
  - Configurable allowed origins
  - Support for development and production URLs
  - Proper preflight handling

#### Rate Limiting
- **TR-003**: API protection
  - Configurable rate limits per endpoint
  - IP-based throttling
  - Graceful degradation under load

#### Error Handling
- **TR-004**: Consistent error responses
  - Standard HTTP status codes
  - JSON error format with details
  - Logging of all errors

### UI Integration Requirements

#### Real-time Updates
- **UIR-001**: WebSocket or SSE for live updates
  - New image notifications
  - Processing status updates
  - System status changes

#### Image Display
- **UIR-002**: Efficient image loading
  - Lazy loading for large galleries
  - Progressive image enhancement
  - Responsive image sizing

#### Search and Filter
- **UIR-003**: Advanced filtering capabilities
  - Date range selection
  - Species filtering with autocomplete
  - Confidence threshold adjustment
  - Full-text search in metadata

## Integration Patterns

### Signed URLs
- All image URLs must be signed for security
- Configurable expiration times (default: 1 hour)
- Automatic renewal for long-lived sessions

### Pagination
- Cursor-based pagination for large datasets
- Configurable page sizes (default: 20, max: 100)
- Total count estimates for UI pagination

### Caching
- API response caching for static data (species list)
- ETags for conditional requests
- Cache invalidation on data updates

## Success Criteria
1. UI can display all processed images
2. Real-time updates work reliably
3. Search and filtering perform well with 10,000+ images
4. Export functions generate correct data files
5. API responses are under 500ms for typical requests