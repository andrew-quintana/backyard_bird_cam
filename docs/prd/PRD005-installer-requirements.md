# PRD005: Installer and Distribution Package

## Overview
Define requirements for the deployment installer that enables one-click setup of the bird classification system on target devices.

## Requirements

### Installer Functionality

#### Pre-flight Checks
- **FR-001**: System validation
  - Verify minimum system requirements (RAM, disk space, OS)
  - Check for Docker and Docker Compose installation
  - Test network connectivity for initial setup
  - Validate file permissions for installation directory

#### Automated Setup
- **FR-002**: Dependency management
  - Install Docker if not present (with user permission)
  - Download required Docker images
  - Create directory structure for data and configuration
  - Generate default configuration files

#### Configuration Management
- **FR-003**: Initial configuration
  - Interactive prompts for key settings (camera path, API keys)
  - Generate secure database passwords
  - Create environment files with user inputs
  - Validate configuration before deployment

#### Service Deployment
- **FR-004**: Container orchestration
  - Deploy Docker Compose stack
  - Wait for services to be healthy
  - Run database migrations
  - Seed initial data (species list, admin user)

### Package Distribution

#### Package Contents
- **PD-001**: Self-contained installer
  - Installation script (install.sh)
  - Docker Compose configuration
  - Database migration scripts
  - Default configuration templates
  - Service Docker images (optional offline bundle)

#### Platform Support
- **PD-002**: Multi-platform compatibility
  - macOS (Intel and Apple Silicon)
  - Linux (Ubuntu 20.04+, CentOS 8+)
  - Windows (via WSL2) - future consideration
  - Architecture detection and appropriate binary selection

#### Installation Modes
- **PD-003**: Flexible deployment options
  - **Online mode**: Download images during installation
  - **Offline mode**: Bundle all images in installer package
  - **Development mode**: Include development tools and debug settings
  - **Production mode**: Optimized settings for performance

### Configuration Templates

#### Environment Template
```bash
# Camera Configuration
CAMERA_PATHS=/path/to/camera1,/path/to/camera2
CAMERA_POLL_INTERVAL=30

# API Configuration
HUGGINGFACE_API_KEY=your_key_here
CLASSIFICATION_MODEL=microsoft/resnet-50

# Database Configuration
DATABASE_PASSWORD=generated_secure_password
DATABASE_HOST=localhost
DATABASE_PORT=5432

# Storage Configuration
STORAGE_PATH=./data/storage
THUMBNAIL_SIZES=150,300,600

# Security
API_SECRET_KEY=generated_secret
JWT_SECRET=generated_jwt_secret

# Feature Flags
ENABLE_AUTH=false
ENABLE_ANALYTICS=true
ENABLE_EXPORT=true
```

#### Docker Compose Template
```yaml
version: '3.8'

services:
  bird-db:
    image: supabase/postgres:latest
    environment:
      POSTGRES_PASSWORD: ${DATABASE_PASSWORD}
    volumes:
      - bird_db_data:/var/lib/postgresql/data
    
  bird-storage:
    image: supabase/storage-api:latest
    depends_on:
      - bird-db
    
  bird-processor:
    image: bird-cam/processor:latest
    environment:
      - DATABASE_URL=postgresql://postgres:${DATABASE_PASSWORD}@bird-db:5432/postgres
      - HUGGINGFACE_API_KEY=${HUGGINGFACE_API_KEY}
    volumes:
      - ${CAMERA_PATHS}:/camera:ro
      - ./config:/app/config
    
  bird-ui:
    image: bird-cam/ui:latest
    ports:
      - "3000:3000"
    depends_on:
      - bird-processor

volumes:
  bird_db_data:
```

### User Experience

#### Installation Process
1. **Download**: Single installer file download
2. **Run**: Execute installer with minimal prompts
3. **Configure**: Answer key questions (camera path, API key)
4. **Deploy**: Automatic service deployment
5. **Verify**: Health check and validation
6. **Access**: Provide URL and next steps

#### Prompts and Inputs
```bash
# Interactive installer prompts
Enter camera directory path: /Users/aq_home/trail_camera
Enter HuggingFace API key: hf_xxxxxxxxxxxxx
Enable user authentication? (y/N): N
Choose installation directory [./bird-cam]: 
```

#### Post-Installation
- **Status check**: Display service URLs and status
- **Documentation**: Link to user guide and troubleshooting
- **Uninstall**: Provide uninstallation instructions
- **Updates**: Check for system updates

### Validation and Testing

#### Installation Validation
- **VT-001**: Automated testing
  - Test installation on clean systems
  - Verify all services start correctly
  - Confirm database connectivity
  - Test image processing pipeline

#### Error Handling
- **VT-002**: Graceful failure management
  - Clear error messages for common issues
  - Rollback capability for failed installations
  - Log collection for troubleshooting
  - Recovery instructions

### Distribution Strategy

#### Package Formats
- **Standalone script**: Single shell script with embedded assets
- **Archive bundle**: tar.gz with installer and resources
- **Container image**: Docker image with installer
- **GitHub release**: Automated release with checksums

#### Update Mechanism
- **Version checking**: Compare installed vs latest version
- **Update prompts**: Notify users of available updates
- **Migration support**: Handle data migration between versions
- **Backup creation**: Automatic backup before updates

## Success Criteria
1. Installation completes in <10 minutes on supported platforms
2. No manual Docker commands required
3. System works immediately after installation
4. Clear error messages for any installation failures
5. Uninstallation removes all components cleanly
6. Package size <500MB for offline bundle