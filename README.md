# Backyard Bird Camera System

A multi-device edge AI system for bird detection and classification.

## Components

### Raspberry Pi Camera Module
- **Hardware**: Raspberry Pi Zero 2 W with camera
- **Function**: Captures images when motion is detected via PIR sensor
- **Status**: ✅ Working

### Jetson Nano Inference Server
- **Hardware**: NVIDIA Jetson Nano
- **Function**: Runs bird detection/classification and serves a web interface
- **Status**: ✅ Implemented

## Quick Start - Raspberry Pi Camera

For a complete setup of the Raspberry Pi camera module, run:

```
make setup
```

This will:
1. Install required dependencies
2. Configure environment variables
3. Set up the service file
4. Create necessary directories

After setup, you can install and start the service:

```
make install-service
```

## Quick Start - Jetson Nano Inference Server

To set up the Jetson Nano inference server:

1. Clone this repository to your Jetson Nano:
   ```
   git clone https://github.com/USERNAME/backyard_bird_cam.git
   cd backyard_bird_cam
   ```

2. Run the deployment script:
   ```
   ./deploy/jetson/deploy_inference_server.sh
   ```

3. Access the web interface:
   - Local: `http://localhost:5000`
   - Remote: Follow the Cloudflare Tunnel setup instructions during deployment

## Manual Installation - Raspberry Pi

If you prefer to install the Raspberry Pi component manually:

1. Clone this repository to your Raspberry Pi:
   ```
   git clone https://github.com/USERNAME/backyard_bird_cam.git
   cd backyard_bird_cam
   ```

2. Install dependencies:
   ```
   sudo apt update
   sudo apt install -y python3-pip python3-picamera2 python3-pigpio libcamera-dev
   sudo systemctl enable pigpiod
   sudo systemctl start pigpiod
   pip3 install -r requirements.txt
   ```

3. Setup the hardware:
   - Connect the PIR sensor to GPIO pin 4 (BCM numbering)
   - Connect the camera module to the CSI port

4. Configure environment variables:
   ```
   cp env.example .env
   nano .env
   ```
   Edit the configuration values as needed for your setup.

## Usage - Raspberry Pi Camera

### System Status

Check the system status:
```
make status
```

### Running the Motion Detection System

Run manually:
```
make run
```

Or using Python directly:
```
python3 bird_cam.py
```

### Service Management

Install as a service:
```
make install-service
```

Remove the service:
```
make uninstall-service
```

### Checking Logs

- View service logs: `sudo journalctl -u bird_cam -n 50`
- View application logs: `cat motion_events.log`

## Usage - Jetson Nano Inference Server

The inference server provides:

1. **Web Interface**: Browse and view bird detections at `http://<jetson-ip>:5000`
2. **REST API**: Programmatically access detection results
3. **Directory Monitoring**: Automatic processing of images from Raspberry Pi

### Service Management

```bash
# Start the service
sudo systemctl start bird-inference.service

# Stop the service
sudo systemctl stop bird-inference.service

# Check status
sudo systemctl status bird-inference.service

# View logs
journalctl -u bird-inference.service -f
```

### API Documentation

The REST API provides the following endpoints:

- `GET /api/results` - List detection results
- `GET /api/results/<id>` - Get a specific detection
- `GET /api/search` - Search for detections
- `GET /api/stats` - Get detection statistics
- `POST /api/upload` - Upload a new image for processing

## Photo Transfer Between Devices

See [README_PHOTO_TRANSFER.md](README_PHOTO_TRANSFER.md) for details on transferring photos from the Raspberry Pi to the Jetson Nano.

## Configuration

### Raspberry Pi Configuration

The Raspberry Pi system can be configured through the `.env` file:

- `PIR_PIN`: GPIO pin for the PIR sensor (default: 4)
- `PHOTO_DIR`: Directory to store photos (default: "data/photos")
- `LOG_FILE`: Log file location (default: "motion_events.log")
- `COOLDOWN_TIME`: Time between motion triggers in seconds (default: 5)
- `CAMERA_ROTATION`: Rotation for the camera in degrees (default: 0)

### Jetson Nano Configuration

The Jetson Nano server is configured in `nano_inference_server/config.json`:

```json
{
    "model_path": "models/bird_model.pb",
    "model_type": "mobilenet",
    "confidence_threshold": 0.5,
    "device": "cuda",
    
    "input_dir": "data/input",
    "output_dir": "data/output",
    "max_results": 10000,
    "organize_by_date": true,
    
    "file_patterns": [".*\\.(jpg|jpeg|png)$"],
    
    "host": "0.0.0.0",
    "port": 5000,
    "debug": false,
    "access_key": null,
    "rate_limit": 100,
    
    "cloudflared": {
        "enabled": false,
        "tunnel_token": null
    }
}
```

## Project Structure

```
backyard_bird_cam/
├── bird_cam.py                # Main Raspberry Pi entry point
├── config/                    # Configuration files
├── data/                      # Data directory for photos
├── deploy/                    # Deployment scripts
│   └── jetson/               
│       └── deploy_inference_server.sh
├── docs/                      # Documentation
├── Makefile                   # Common tasks
├── nano_inference_server/     # Jetson Nano inference server
│   ├── api/                   # Web API and interface
│   ├── inference/             # ML model handling
│   ├── monitoring/            # Directory monitoring
│   ├── storage/               # Result storage
│   ├── config.json            # Server configuration
│   ├── main.py                # Main entry point
│   └── cloudflared_setup.py   # Cloudflare Tunnel setup
├── README.md                  # Project documentation
├── README_PHOTO_TRANSFER.md   # Photo transfer documentation
├── requirements.txt           # Python dependencies
├── scripts/                   # Helper scripts
├── setup.py                   # Python package setup
├── src/                       # Source code
│   ├── camera/                # Camera handling
│   ├── config/                # Configuration
│   ├── inference/             # ML inference
│   ├── main.py                # Main module
│   ├── sensors/               # Sensor interfaces
│   ├── storage/               # Photo storage
│   └── uploader/              # Cloud uploading
├── TROUBLESHOOTING.md         # Troubleshooting guide
└── tests/                     # Tests
```

## Development

Run tests:
```
make test
```

Install for development:
```
make install
```

## Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for detailed troubleshooting steps and common issues 