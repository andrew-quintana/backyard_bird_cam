# RFC003: File Monitoring Strategies

## Summary
Evaluate approaches for monitoring camera directories to detect new images for processing.

## Background
The system needs to detect when new images are added to camera directories and trigger the processing pipeline. Different monitoring strategies have various trade-offs for performance, reliability, and resource usage.

## Options Considered

### Option 1: File System Events (inotify/fsevents)
**Description:** Use OS-level file system event notifications

**Pros:**
- Real-time notifications (sub-second latency)
- Low CPU overhead when idle
- Native OS support
- Precise change detection

**Cons:**
- Platform-specific implementations
- May miss events during high I/O periods
- Requires file system event support
- Complex error handling for missed events

**Implementation:**
```python
import watchdog.observers
import watchdog.events

class ImageHandler(watchdog.events.FileSystemEventHandler):
    def on_created(self, event):
        if event.is_file and self.is_image_file(event.src_path):
            self.process_image(event.src_path)

observer = watchdog.observers.Observer()
observer.schedule(ImageHandler(), camera_path, recursive=True)
observer.start()
```

### Option 2: Polling with Directory Scanning
**Description:** Periodically scan directories for new files

**Pros:**
- Simple implementation
- Works on all platforms
- Reliable (never misses files)
- Easy to test and debug

**Cons:**
- Higher latency (depends on polling interval)
- Constant CPU/IO overhead
- May scan many unchanged files
- Battery impact on mobile devices

**Implementation:**
```python
import time
import os
from datetime import datetime, timedelta

def scan_for_new_images():
    current_time = datetime.now()
    threshold = current_time - timedelta(seconds=poll_interval)
    
    for root, dirs, files in os.walk(camera_path):
        for file in files:
            if self.is_image_file(file):
                file_path = os.path.join(root, file)
                if os.path.getmtime(file_path) > threshold.timestamp():
                    self.process_image(file_path)

# Run every 30 seconds
while True:
    scan_for_new_images()
    time.sleep(30)
```

### Option 3: Hybrid Approach
**Description:** Combine file system events with periodic verification

**Pros:**
- Fast response via events
- Reliability via periodic checks
- Handles missed events gracefully
- Best of both approaches

**Cons:**
- More complex implementation
- Higher resource usage than either alone
- Additional state management required

**Implementation:**
```python
class HybridMonitor:
    def __init__(self):
        self.last_scan = datetime.now()
        self.processed_files = set()
    
    def start_monitoring(self):
        # Start file system watcher
        self.start_fs_watcher()
        
        # Start periodic verification
        threading.Timer(300, self.verify_scan).start()  # Every 5 minutes
    
    def verify_scan(self):
        # Scan for files that might have been missed
        self.scan_directory_since(self.last_scan)
        self.last_scan = datetime.now()
```

### Option 4: Database-Driven Approach
**Description:** External process writes file paths to database, service polls database

**Pros:**
- Decoupled from file system
- Transaction-safe processing
- Easy to scale and distribute
- Reliable queue mechanism

**Cons:**
- Requires external process to populate database
- Additional database overhead
- More complex architecture
- Higher latency

## Decision Matrix

| Criteria | FS Events | Polling | Hybrid | Database |
|----------|-----------|---------|--------|----------|
| Latency | ✅ <1s | ⚠️ 30-60s | ✅ <1s | ⚠️ 30-60s |
| Reliability | ⚠️ May miss | ✅ Never miss | ✅ Never miss | ✅ Never miss |
| Resource Usage | ✅ Low | ⚠️ Medium | ❌ High | ⚠️ Medium |
| Complexity | ⚠️ Medium | ✅ Low | ❌ High | ❌ High |
| Platform Support | ⚠️ Platform-specific | ✅ Universal | ⚠️ Platform-specific | ✅ Universal |
| Testability | ⚠️ Medium | ✅ Easy | ❌ Complex | ✅ Easy |

## Recommendation: Polling with Smart Optimizations

**Decision:** Use directory polling with optimizations

**Rationale:**
1. **Simplicity**: Easy to implement and debug
2. **Reliability**: Never misses files
3. **Portability**: Works consistently across platforms
4. **Testability**: Easy to write tests for
5. **Deployment**: Aligns with containerized deployment strategy

**Optimizations to implement:**
- Track directory modification times to skip unchanged directories
- Use file modification time filtering to avoid reprocessing
- Implement exponential backoff when no new files found
- Cache directory structure to minimize filesystem calls

## Implementation Details

### Smart Polling Algorithm
```python
class SmartDirectoryMonitor:
    def __init__(self, camera_paths, poll_interval=30):
        self.camera_paths = camera_paths
        self.poll_interval = poll_interval
        self.directory_mtimes = {}
        self.processed_files = set()
    
    def scan_directories(self):
        for camera_path in self.camera_paths:
            if self.directory_changed(camera_path):
                self.scan_directory(camera_path)
    
    def directory_changed(self, path):
        current_mtime = os.path.getmtime(path)
        last_mtime = self.directory_mtimes.get(path, 0)
        
        if current_mtime > last_mtime:
            self.directory_mtimes[path] = current_mtime
            return True
        return False
    
    def scan_directory(self, path):
        for file_path in self.get_image_files(path):
            file_hash = self.get_file_hash(file_path)
            if file_hash not in self.processed_files:
                self.process_image(file_path)
                self.processed_files.add(file_hash)
```

### Configuration Options
```json
{
  "monitoring": {
    "poll_interval": 30,
    "max_poll_interval": 300,
    "backoff_multiplier": 1.5,
    "supported_extensions": [".jpg", ".jpeg", ".png", ".tiff"],
    "ignore_patterns": [".*", "Thumbs.db", ".DS_Store"]
  }
}
```

### Error Handling
- Log all scanning errors but continue operation
- Retry failed directory scans on next cycle
- Handle permission errors gracefully
- Monitor for disappeared directories

## Future Considerations

### Migration Path to Events
If performance becomes critical:
1. Implement file system events as optional feature
2. Use polling as fallback when events not available
3. Add configuration flag to choose monitoring strategy
4. Maintain compatibility with existing deployments

### Performance Monitoring
Track metrics to evaluate monitoring effectiveness:
- Time between file creation and detection
- CPU/IO overhead of scanning
- Number of false positives (unchanged files scanned)
- Directory scan duration

### Alternative Triggers
Consider external triggers for specific use cases:
- Camera API webhooks (if available)
- Cloud storage notifications
- Manual file upload processing