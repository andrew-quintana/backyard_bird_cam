# RFC001: Deployment-First Architecture

## Summary
This RFC outlines architectural decisions for a deployable bird classification system that prioritizes portability, reproducibility, and ease of deployment over performance optimization.

## Background
We need to create a bird monitoring system that can be easily deployed on multiple devices for testing and validation. The system must be self-contained, reproducible, and require minimal technical expertise to deploy.

## Key Architectural Decisions

### Decision 1: Packaging Strategy
**Choice:** Docker Compose + Installer Script

**Alternatives Considered:**
- Native binaries → Platform-specific, complex dependencies
- Kubernetes → Overkill for single-device deployment
- VM images → Large size, harder to customize

**Rationale:**
- Consistent environment across devices
- Easy to package and distribute
- Handles Supabase + app dependencies automatically
- Single command deployment experience
- Familiar to developers, accessible to non-developers

**Implementation:**
```yaml
services:
  supabase-db:
    image: supabase/postgres
  supabase-storage:
    image: supabase/storage-api
  bird-processor:
    build: ./processor
  bird-ui:
    build: ./ui
```

### Decision 2: Configuration Management
**Choice:** Environment files + config.json

**Alternatives Considered:**
- Command-line arguments → Hard to manage many options
- Database configuration → Circular dependency during setup
- Hardcoded values → Not portable

**Rationale:**
- Easy to customize per deployment
- No code changes needed for different setups
- Clear separation of secrets and configuration
- Standard Docker Compose integration

**Implementation:**
```bash
# .env
CAMERA_PATH=/path/to/camera/images
HUGGINGFACE_API_KEY=your_key_here
DATABASE_URL=postgresql://...

# config.json
{
  "processing": {
    "batch_size": 10,
    "confidence_threshold": 0.7
  }
}
```

### Decision 3: Data Persistence Strategy
**Choice:** Named Docker volumes + backup scripts

**Alternatives Considered:**
- Host bind mounts → Path dependencies, permission issues
- Database backups only → Risk of data loss
- Cloud storage → Against offline-first requirement

**Rationale:**
- Data survives container restarts and updates
- Easy backup and migration between systems
- Portable across different host systems
- Clear separation of data and application

**Implementation:**
```yaml
volumes:
  bird_db_data:
  bird_storage_data:
  
services:
  db:
    volumes:
      - bird_db_data:/var/lib/postgresql/data
```

### Decision 4: Service Architecture
**Choice:** Microservices with Docker Compose

**Components:**
- **Supabase Stack**: Database + Storage + Auth
- **Image Processor**: File monitoring + classification
- **Web UI**: Gallery and management interface
- **API Gateway**: Request routing and authentication

**Rationale:**
- Each service can be developed and tested independently
- Easy to replace components (e.g., different UI)
- Matches Supabase's architecture
- Familiar pattern for most developers

### Decision 5: Deployment Target
**Choice:** Single executable installer that bootstraps Docker environment

**Alternatives Considered:**
- Manual Docker Compose → Too technical for end users
- Platform-specific installers → Multiple codebases to maintain
- Web-based installer → Requires existing web server

**Rationale:**
- Non-technical users can deploy with one command
- Validates full system portability
- Real-world deployment testing
- Can include pre-flight checks and validation

**Implementation:**
```bash
#!/bin/bash
# install.sh
./setup-docker.sh
./configure-system.sh
docker-compose up -d
./validate-deployment.sh
```

## Trade-offs and Limitations

### Pros
- **Portability**: Runs consistently across platforms
- **Simplicity**: Single command deployment
- **Isolation**: No conflicts with host system
- **Reproducibility**: Identical environments everywhere

### Cons
- **Resource Usage**: Docker overhead
- **Startup Time**: Container initialization delay
- **Debugging**: Requires Docker knowledge for troubleshooting
- **Size**: Larger distribution package

## Security Considerations
- API keys stored in environment files (not in images)
- Database passwords generated during setup
- No external network access required after deployment
- Local-only web interface by default

## Performance Considerations
- Accept Docker overhead for deployment benefits
- Optimize image sizes where possible
- Use multi-stage builds to reduce final image size
- Consider resource limits for consistent behavior

## Migration Path
1. **Phase 1**: Develop on local Docker setup
2. **Phase 2**: Package into Docker Compose
3. **Phase 3**: Create installer script
4. **Phase 4**: Test deployment on clean systems

## Alternatives for Future Consideration
- **Native deployment** for production systems
- **Kubernetes** for multi-device orchestration
- **Cloud deployment** for managed hosting options

## Conclusion
This architecture prioritizes deployment ease and system validation over performance optimization. The choice to use Docker Compose with an installer script provides the best balance of simplicity, portability, and real-world deployment testing.