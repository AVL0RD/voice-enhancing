#!/bin/bash

echo "=========================================="
echo "   Voice Enhancer - Automated Setup"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ==========================================
# HELPER: Check if command exists
# ==========================================
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# ==========================================
# CHECK AND INSTALL HOMEBREW
# ==========================================
echo "[1/5] Checking Homebrew..."

if ! command_exists brew; then
    echo -e "${YELLOW}[INFO]${NC} Homebrew not found. Installing..."
    echo ""
    
    # Install Homebrew (official install script)
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for this session
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        # Apple Silicon Mac
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f "/usr/local/bin/brew" ]]; then
        # Intel Mac
        eval "$(/usr/local/bin/brew shellenv)"
    fi
    
    if ! command_exists brew; then
        echo -e "${RED}[ERROR]${NC} Homebrew installation failed!"
        echo "Please install Homebrew manually from: https://brew.sh"
        exit 1
    fi
    echo -e "${GREEN}[OK]${NC} Homebrew installed successfully!"
else
    echo -e "${GREEN}[OK]${NC} Homebrew is installed"
fi

# ==========================================
# CHECK AND INSTALL PYTHON
# ==========================================
echo ""
echo "[2/5] Checking Python..."

if ! command_exists python3; then
    echo -e "${YELLOW}[INFO]${NC} Python not found. Installing via Homebrew..."
    brew install python@3.12
    
    if ! command_exists python3; then
        echo -e "${RED}[ERROR]${NC} Python installation failed!"
        echo "Please install Python manually: brew install python@3.12"
        exit 1
    fi
    echo -e "${GREEN}[OK]${NC} Python installed successfully!"
else
    echo -e "${GREEN}[OK]${NC} Python is installed ($(python3 --version))"
fi

# ==========================================
# CHECK AND INSTALL FFMPEG
# ==========================================
echo ""
echo "[3/5] Checking FFmpeg..."

if ! command_exists ffmpeg; then
    echo -e "${YELLOW}[INFO]${NC} FFmpeg not found. Installing..."
    
    # Try Homebrew first
    FFMPEG_INSTALLED=false
    if command_exists brew; then
        echo "Attempting Homebrew installation..."
        brew install ffmpeg 2>/dev/null
        if command_exists ffmpeg; then
            FFMPEG_INSTALLED=true
        fi
    fi
    
    # If Homebrew failed (older macOS), download pre-built binary
    if [ "$FFMPEG_INSTALLED" = false ]; then
        echo -e "${YELLOW}[INFO]${NC} Homebrew install failed. Downloading pre-built FFmpeg..."
        
        # Create local bin directory
        mkdir -p "$HOME/.local/bin"
        
        # Download FFmpeg static build for macOS
        FFMPEG_URL="https://evermeet.cx/ffmpeg/getrelease/zip"
        FFPROBE_URL="https://evermeet.cx/ffmpeg/getrelease/ffprobe/zip"
        
        echo "Downloading FFmpeg..."
        curl -L "$FFMPEG_URL" -o /tmp/ffmpeg.zip 2>/dev/null
        unzip -o /tmp/ffmpeg.zip -d "$HOME/.local/bin" 2>/dev/null
        chmod +x "$HOME/.local/bin/ffmpeg"
        rm /tmp/ffmpeg.zip
        
        echo "Downloading FFprobe..."
        curl -L "$FFPROBE_URL" -o /tmp/ffprobe.zip 2>/dev/null
        unzip -o /tmp/ffprobe.zip -d "$HOME/.local/bin" 2>/dev/null
        chmod +x "$HOME/.local/bin/ffprobe"
        rm /tmp/ffprobe.zip
        
        # Add to PATH for this session
        export PATH="$HOME/.local/bin:$PATH"
        
        # Add to shell profile for future sessions
        SHELL_PROFILE=""
        if [[ -f "$HOME/.zshrc" ]]; then
            SHELL_PROFILE="$HOME/.zshrc"
        elif [[ -f "$HOME/.bash_profile" ]]; then
            SHELL_PROFILE="$HOME/.bash_profile"
        elif [[ -f "$HOME/.bashrc" ]]; then
            SHELL_PROFILE="$HOME/.bashrc"
        fi
        
        if [[ -n "$SHELL_PROFILE" ]]; then
            if ! grep -q '.local/bin' "$SHELL_PROFILE" 2>/dev/null; then
                echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_PROFILE"
                echo -e "${YELLOW}[INFO]${NC} Added ~/.local/bin to PATH in $SHELL_PROFILE"
            fi
        fi
    fi
    
    # Verify installation
    if ! command_exists ffmpeg && [[ ! -f "$HOME/.local/bin/ffmpeg" ]]; then
        echo -e "${RED}[ERROR]${NC} FFmpeg installation failed!"
        echo "Please install FFmpeg manually:"
        echo "  Download from: https://evermeet.cx/ffmpeg/"
        echo "  Or use MacPorts: sudo port install ffmpeg"
        exit 1
    fi
    echo -e "${GREEN}[OK]${NC} FFmpeg installed successfully!"
else
    echo -e "${GREEN}[OK]${NC} FFmpeg is installed"
fi

# ==========================================
# INSTALL PYTHON DEPENDENCIES
# ==========================================
echo ""
echo "[4/5] Installing Python dependencies..."

if [[ -f "requirements.txt" ]]; then
    pip3 install -r requirements.txt --quiet 2>/dev/null
    if [[ $? -ne 0 ]]; then
        echo -e "${YELLOW}[WARNING]${NC} requirements.txt failed, trying direct install..."
        pip3 install requests --quiet
    fi
else
    pip3 install requests --quiet
fi
echo -e "${GREEN}[OK]${NC} Python dependencies installed"

# ==========================================
# CREATE REQUIRED FOLDERS
# ==========================================
echo ""
echo "[5/5] Creating folders..."

mkdir -p input_videos
mkdir -p output_variants
mkdir -p temp_processing

echo -e "${GREEN}[OK]${NC} Folders created"

# ==========================================
# SETUP COMPLETE
# ==========================================
echo ""
echo "=========================================="
echo "   Setup Complete!"
echo "=========================================="
echo ""
echo "NEXT STEPS:"
echo "  1. Open main.py and set your ElevenLabs API key (line 9)"
echo "  2. Place your input video in the input_videos folder"
echo "  3. Update the voice IDs in main.py with your ElevenLabs voice IDs"
echo "  4. Run: python3 main.py"
echo ""
