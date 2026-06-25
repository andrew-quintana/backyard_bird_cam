# PRD002: Supabase Self-Hosted Deployment

## Overview
Define requirements for containerized Supabase stack deployment that supports bird image storage, metadata management, and user access control.

## Requirements

### Functional Requirements

#### Database Management
- **FR-001**: Postgres database with bird classification schema
  - Images table with metadata and classification results
  - Users table for access control (optional)
  - Categories table for bird species taxonomy
  - Processing queue table for batch operations

#### Storage Management
- **FR-002**: S3-compatible object storage for images
  - Original image storage with signed URL access
  - Thumbnail generation and storage
  - Automatic cleanup of orphaned files
  - Configurable storage limits

#### Authentication & Authorization
- **FR-003**: Row-level security for multi-user scenarios
  - User-based image access control
  - API key management for services
  - Optional anonymous read access for demos

### Technical Requirements

#### Container Deployment
- **TR-001**: Docker Compose configuration
  - Supabase Postgres with extensions
  - Supabase Storage API
  - Supabase Auth (optional)
  - pgAdmin for database management

#### Data Persistence
- **TR-002**: Volume management
  - Persistent database storage
  - Persistent file storage
  - Backup and restore scripts

#### Configuration
- **TR-003**: Environment-based setup
  - Database credentials
  - Storage configuration
  - Feature flags (auth enabled/disabled)

## Database Schema

### Images Table
```sql
CREATE TABLE images (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  filename TEXT NOT NULL,
  image_path TEXT NOT NULL,
  thumbnail_path TEXT,
  file_size BIGINT,
  image_hash TEXT,
  classification_result JSONB,
  confidence_score FLOAT,
  processing_status TEXT DEFAULT 'pending',
  metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Species Table
```sql
CREATE TABLE species (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  common_name TEXT NOT NULL,
  scientific_name TEXT,
  family TEXT,
  confidence_threshold FLOAT DEFAULT 0.7,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

## Storage Buckets
- **images**: Original image files
- **thumbnails**: Generated thumbnail images
- **exports**: Generated reports and data exports

## Success Criteria
1. Database accessible via connection string
2. Storage buckets created and accessible
3. Schema migrations run successfully
4. Health checks pass for all services
5. Data persists through container restarts