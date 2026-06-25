# RFC007: Docker vs Native Deployment

## Summary
Evaluate deployment strategies for the bird classification system, comparing containerized Docker deployment against native binary installation.

## Background
The system must be easily deployable on target devices for testing and validation. The deployment approach affects complexity, performance, resource usage, and user experience.

## Options Considered

### Option 1: Docker Compose Deployment
**Description:** Package entire system as Docker containers with docker-compose orchestration

**Architecture:**
```yaml
services:
  bird-db:
    image: supabase/postgres:latest
  bird-storage:
    image: supabase/storage-api:latest  
  bird-processor:
    image: bird-cam/processor:latest
  bird-api:
    image: bird-cam/api:latest
```

**Pros:**
- **Isolation**: No conflicts with host system
- **Consistency**: Identical environment across platforms
- **Dependencies**: All dependencies bundled
- **Portability**: Runs on any Docker-compatible system
- **Rollback**: Easy to revert to previous versions
- **Development**: Same environment for dev and production

**Cons:**
- **Resource overhead**: Docker daemon and container overhead
- **Complexity**: Requires Docker knowledge for troubleshooting
- **Storage**: Larger disk space requirements
- **Performance**: Slight performance penalty
- **Network**: Container networking complexity

### Option 2: Native Binary Installation
**Description:** Compile services as native binaries with system service integration

**Components:**
- PostgreSQL installed via system package manager
- Bird processor as compiled binary
- API server as compiled binary
- Web UI served via nginx or built-in server

**Pros:**
- **Performance**: No containerization overhead
- **Resource efficiency**: Lower memory and CPU usage
- **Integration**: Native OS service management
- **Debugging**: Standard system tools work
- **Size**: Smaller installation footprint

**Cons:**
- **Platform complexity**: Different binaries per OS/architecture
- **Dependencies**: Must handle system dependencies
- **Conflicts**: May conflict with existing software
- **Updates**: Complex upgrade and rollback procedures
- **Testing**: Must test on multiple OS configurations

### Option 3: Hybrid Approach
**Description:** Critical services in Docker, lightweight components native

**Architecture:**
- Database and storage in Docker (data isolation)
- Processing service as native binary (performance)
- Web UI as static files served by native server

**Pros:**
- **Balanced**: Good performance with deployment benefits
- **Data safety**: Database isolated in containers
- **Flexibility**: Mix and match based on component needs

**Cons:**
- **Complexity**: Most complex option to implement
- **Integration**: Communication between containers and native processes
- **Maintenance**: Two deployment models to support

### Option 4: Single Binary with Embedded Database
**Description:** All-in-one executable with embedded SQLite database

**Implementation:**
- Single Go/Rust binary containing all services
- Embedded SQLite for data storage
- Built-in web server for UI
- File system storage for images

**Pros:**
- **Simplicity**: Single file deployment
- **Performance**: No overhead from multiple processes
- **Portability**: Runs anywhere without dependencies
- **Size**: Potentially smallest footprint

**Cons:**
- **Scalability**: Limited to single machine
- **Features**: May need to reduce functionality
- **Backup**: More complex data backup procedures
- **Development**: Monolithic development challenges

## Decision Matrix

| Criteria | Docker Compose | Native Binaries | Hybrid | Single Binary |
|----------|----------------|-----------------|--------|---------------|
| Deployment Simplicity | ✅ docker-compose up | ❌ Complex setup | ❌ Very complex | ✅ Single command |
| Performance | ⚠️ Good | ✅ Excellent | ✅ Very good | ✅ Excellent |
| Resource Usage | ❌ High | ✅ Low | ⚠️ Medium | ✅ Very low |
| Portability | ✅ High | ❌ Platform-specific | ⚠️ Medium | ✅ Very high |
| Maintenance | ✅ Easy updates | ❌ Complex updates | ❌ Very complex | ⚠️ Monolithic |
| Development | ✅ Consistent env | ❌ Platform testing | ❌ Mixed complexity | ⚠️ Integrated |
| Troubleshooting | ⚠️ Docker knowledge | ✅ Standard tools | ❌ Mixed tools | ⚠️ Black box |

## Recommendation: Docker Compose with Optimization

**Decision:** Use Docker Compose deployment with performance optimizations

**Rationale:**
1. **Deployment goal**: Aligns with "deployable test system" requirements
2. **Consistency**: Ensures identical behavior across test environments
3. **User experience**: Single command deployment (`docker-compose up`)
4. **Maintenance**: Easy updates and rollbacks for testing phases
5. **Development**: Same environment for development and deployment

**Accepted trade-offs:**
- Higher resource usage acceptable for testing phase
- Docker dependency acceptable for target audience (developers/researchers)
- Slight performance penalty acceptable for deployment benefits

## Implementation Strategy

### Optimized Docker Configuration

#### Multi-stage Builds
```dockerfile
# Build stage
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

# Runtime stage  
FROM node:18-alpine AS runtime
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY src ./src
EXPOSE 3000
CMD ["node", "src/index.js"]
```

#### Resource Optimization
```yaml
services:
  bird-processor:
    image: bird-cam/processor:latest
    deploy:
      resources:
        limits:
          memory: 512M
          cpus: '0.5'
        reservations:
          memory: 256M
          cpus: '0.25'
```

#### Volume Optimization
```yaml
volumes:
  bird_db_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: ${DATA_PATH}/postgres
  
  bird_images:
    driver: local
    driver_opts:
      type: none  
      o: bind
      device: ${CAMERA_PATH}
```

### Installation Script
```bash
#!/bin/bash
# install.sh

set -e

# Pre-flight checks
check_requirements() {
    echo "Checking system requirements..."
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        echo "Docker not found. Installing..."
        install_docker
    fi
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        echo "Docker Compose not found. Installing..."
        install_docker_compose
    fi
    
    # Check system resources
    check_disk_space
    check_memory
}

# Configuration generation
generate_config() {
    echo "Generating configuration..."
    
    # Interactive prompts
    read -p "Camera directory path: " CAMERA_PATH
    read -p "HuggingFace API key: " HF_API_KEY
    
    # Generate environment file
    cat > .env << EOF
CAMERA_PATH=${CAMERA_PATH}
HUGGINGFACE_API_KEY=${HF_API_KEY}
DATABASE_PASSWORD=$(generate_password)
API_SECRET=$(generate_secret)
EOF
}

# Deployment
deploy_system() {
    echo "Deploying bird classification system..."
    
    # Pull images
    docker-compose pull
    
    # Start services
    docker-compose up -d
    
    # Wait for services
    wait_for_services
    
    # Run migrations
    docker-compose exec bird-db psql -U postgres -c "CREATE EXTENSION IF NOT EXISTS vector;"
    
    # Validate deployment
    validate_deployment
}

# Main installation flow
main() {
    check_requirements
    generate_config
    deploy_system
    
    echo "Installation complete!"
    echo "Access the system at: http://localhost:3000"
}

main "$@"
```

## Performance Optimizations

### Container Optimizations
- **Alpine Linux**: Use minimal base images
- **Multi-stage builds**: Reduce final image size
- **Layer caching**: Optimize Dockerfile layer ordering
- **Resource limits**: Prevent resource contention

### Data Management
- **Bind mounts**: Direct access to host file system for images
- **Named volumes**: Persistent database storage
- **Shared volumes**: Efficient data sharing between containers

### Network Optimization
- **Host networking**: For development/testing scenarios
- **Custom networks**: Isolated container communication
- **Port mapping**: Minimal external port exposure

## Migration Path to Native (Future)

### Phase 1: Docker Development
- Develop and test using Docker Compose
- Validate all functionality in containerized environment
- Gather performance and resource usage metrics

### Phase 2: Native Prototyping
- Create native build scripts for key platforms
- Compare performance between Docker and native
- Identify deployment complexity differences

### Phase 3: Decision Point
Based on real-world usage data:
- If Docker performance acceptable → Continue with Docker
- If native performance critical → Develop native deployment
- If hybrid needed → Implement hybrid approach

## Platform-Specific Considerations

### macOS
- Docker Desktop resource allocation
- File system performance (bind mounts)
- Rosetta 2 compatibility for Apple Silicon

### Linux
- Docker daemon configuration
- systemd service integration
- File permissions and ownership

### Windows (Future)
- WSL2 Docker backend
- Windows containers vs Linux containers
- File path handling differences

## Success Criteria
1. Installation completes in <10 minutes
2. System uses <2GB RAM and <10GB disk space
3. All services start and pass health checks
4. Image processing pipeline works end-to-end
5. Uninstallation removes all components cleanly