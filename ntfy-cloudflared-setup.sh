#!/bin/bash

# ntfy + Cloudflare Tunnel Setup Script

echo "=== ntfy + Cloudflare Tunnel Setup ==="
echo ""

# Function to print section headers
print_header() {
    echo ""
    echo "=== $1 ==="
    echo ""
}

# Function to print instructions
print_instruction() {
    echo "📝 $1"
}

# Function to print success messages
print_success() {
    echo "✅ $1"
}

# Function to print warnings
print_warning() {
    echo "⚠️  $1"
}

# Function to print errors
print_error() {
    echo "❌ $1"
}

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

print_success "Docker and Docker Compose are installed"

# Check if .env file already exists and read CLOUDFLARED_TUNNEL_TOKEN if present
CLOUDFLARE_TOKEN=""
if [ -f .env ]; then
    # Try to read existing token from .env file
    if grep -q "CLOUDFLARED_TUNNEL_TOKEN=" .env; then
        CLOUDFLARE_TOKEN=$(grep "CLOUDFLARED_TUNNEL_TOKEN=" .env | cut -d '=' -f2)
        print_success "Found existing Cloudflare Tunnel Token in .env file"
    fi
    
    print_warning ".env file already exists"
    cat .env
    echo ""
    
    if [ -n "$CLOUDFLARE_TOKEN" ]; then
        read -p "Use existing token? (Y/n): " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Nn]$ ]]; then
            CLOUDFLARE_TOKEN=""
        else
            print_success "Using existing Cloudflare Tunnel Token"
        fi
    else
        read -p "Overwrite .env file? (y/N): " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_instruction "Keeping existing .env file"
            echo ""
            read -p "Start services now? (y/N): " -n 1 -r
            echo ""
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                print_instruction "Starting services..."
                docker-compose up -d
                echo ""
                print_success "Services started!"
                echo "   ntfy: port 80"
                echo "   Cloudflare Tunnel: connecting..."
                echo ""
                echo "💡 Next steps:"
                echo "   1. Configure Cloudflare Tunnel (service: http://ntfy:80)"
                echo "   2. Access ntfy at your domain"
                echo "   3. Check logs: docker-compose logs -f"
            fi
            exit 0
        fi
    fi
fi

print_header "Cloudflare Tunnel Setup"
echo "1. Go to Cloudflare Zero Trust > Networks > Tunnels"
echo "2. Create a tunnel with Docker connector"
echo "3. Copy the tunnel token"
echo ""

# Only ask for token if we don't have one already
if [ -z "$CLOUDFLARE_TOKEN" ]; then
    read -p "Enter Cloudflare Tunnel Token: " CLOUDFLARE_TOKEN
    
    # Validate input
    if [ -z "$CLOUDFLARE_TOKEN" ]; then
        print_error "Token cannot be empty"
        exit 1
    fi
    
    # Create .env file
    echo "CLOUDFLARED_TUNNEL_TOKEN=$CLOUDFLARE_TOKEN" > .env
    print_success ".env created with your token"
else
    # Update .env file with existing token
    echo "CLOUDFLARED_TUNNEL_TOKEN=$CLOUDFLARE_TOKEN" > .env
    print_success ".env updated with existing token"
fi

# Update server.yml with user's domain
print_header "Domain Configuration"
echo "Enter your domain (e.g., ntfy.yourdomain.com):"
read -p "Domain: " DOMAIN

if [ -n "$DOMAIN" ]; then
    # Update the base-url in server.yml
    sed -i.bak "s|base-url: \"https://ntfy.example.com\"|base-url: \"https://$DOMAIN\"|" ntfy-config/server.yml
    print_success "Updated base-url to https://$DOMAIN"
fi

# Create cache directory
print_header "Setting up Cache"
print_instruction "Creating cache directory..."
mkdir -p ntfy-cache

# Set permissions
print_instruction "Setting permissions..."
chmod 755 ntfy-cache

print_header "Starting Services"
print_instruction "Starting ntfy and Cloudflare Tunnel..."
docker-compose up -d

print_success "Services started successfully!"
echo "   ntfy: port 80"
echo "   Cloudflare Tunnel: connecting"
echo ""

print_header "Cloudflare Tunnel Configuration"
echo "In Cloudflare dashboard:"
echo "1. Go to your tunnel > Public Hostnames"
echo "2. Add hostname:"
echo "   - Domain: $DOMAIN"
echo "   - Service: http://ntfy:80"
echo "3. Save hostname"
echo ""

print_header "Access Your ntfy Instance"
if [ -n "$DOMAIN" ]; then
    echo "Access at: https://$DOMAIN"
    echo "Test with: curl -d 'Hello World' https://$DOMAIN/mytopic"
else
    echo "Test with: curl -d 'Hello World' http://localhost/mytopic"
fi
echo ""

print_header "Useful Commands"
echo "Start:     docker-compose up -d"
echo "Stop:      docker-compose down"
echo "Logs:      docker-compose logs -f"
echo "Restart:   docker-compose restart"
echo ""

print_success "Setup complete! Configure Cloudflare Tunnel in dashboard."