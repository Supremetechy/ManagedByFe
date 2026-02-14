#!/bin/bash

# Managed By Fe - Setup Script
# This script helps set up the development environment

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║                  Managed By Fe - Setup Script                    ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo "🔍 Checking prerequisites..."
echo ""

MISSING_DEPS=0

# Check Node.js
if command_exists node; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓${NC} Node.js installed: $NODE_VERSION"
else
    echo -e "${RED}✗${NC} Node.js not installed"
    echo "   Download from: https://nodejs.org/"
    MISSING_DEPS=1
fi

# Check npm
if command_exists npm; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✓${NC} npm installed: v$NPM_VERSION"
else
    echo -e "${RED}✗${NC} npm not installed"
    MISSING_DEPS=1
fi

# Check MongoDB
if command_exists mongod; then
    MONGO_VERSION=$(mongod --version | head -1)
    echo -e "${GREEN}✓${NC} MongoDB installed"
else
    echo -e "${YELLOW}!${NC} MongoDB not found (optional - can use MongoDB Atlas)"
    echo "   Download from: https://www.mongodb.com/try/download/community"
fi

# Check Flutter
if command_exists flutter; then
    FLUTTER_VERSION=$(flutter --version | head -1)
    echo -e "${GREEN}✓${NC} Flutter installed: $FLUTTER_VERSION"
else
    echo -e "${YELLOW}!${NC} Flutter not installed (needed for mobile app)"
    echo "   Download from: https://flutter.dev/docs/get-started/install"
fi

echo ""

if [ $MISSING_DEPS -eq 1 ]; then
    echo -e "${RED}⚠ Missing required dependencies!${NC}"
    echo "Please install the missing software and run this script again."
    exit 1
fi

# Setup Backend
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🖥️  Setting up Backend..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd backend || exit

# Install dependencies
if [ ! -d "node_modules" ]; then
    echo "📦 Installing backend dependencies..."
    npm install
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓${NC} Backend dependencies installed"
    else
        echo -e "${RED}✗${NC} Failed to install backend dependencies"
        exit 1
    fi
else
    echo -e "${GREEN}✓${NC} Backend dependencies already installed"
fi

# Create .env file
if [ ! -f ".env" ]; then
    echo "⚙️  Creating .env file..."
    cp .env.example .env
    echo -e "${GREEN}✓${NC} .env file created"
    echo -e "${YELLOW}!${NC} Please edit backend/.env and configure your settings"
else
    echo -e "${GREEN}✓${NC} .env file already exists"
fi

# Create uploads directory
if [ ! -d "uploads" ]; then
    mkdir uploads
    echo -e "${GREEN}✓${NC} Uploads directory created"
fi

cd ..

# Setup Mobile App
if command_exists flutter; then
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📱 Setting up Mobile App..."
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    cd mobile || exit
    
    echo "📦 Installing Flutter dependencies..."
    flutter pub get
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓${NC} Flutter dependencies installed"
    else
        echo -e "${RED}✗${NC} Failed to install Flutter dependencies"
        exit 1
    fi
    
    cd ..
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Setup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Configure backend environment:"
echo "   - Edit backend/.env file"
echo "   - Set MONGODB_URI to your MongoDB connection string"
echo "   - Set JWT_SECRET to a secure random string"
echo ""
echo "2. Start MongoDB (if using local):"
echo "   mongod"
echo ""
echo "3. Start the backend server:"
echo "   cd backend && npm run dev"
echo ""
if command_exists flutter; then
    echo "4. Configure mobile app API endpoint:"
    echo "   - Edit mobile/lib/config/constants.dart"
    echo "   - Set baseUrl to your backend URL"
    echo ""
    echo "5. Run the mobile app:"
    echo "   cd mobile && flutter run"
    echo ""
fi
echo "📚 For detailed instructions, see LOCAL_TESTING_GUIDE.md"
echo ""
