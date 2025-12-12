#!/bin/bash

# Docker and Docker Compose Installation Script for Ubuntu 24.04
# This script installs Docker Engine and Docker Compose

set -e  # Exit on any error

echo "=========================================="
echo "Docker & Docker Compose Installation"
echo "Ubuntu 24.04"
echo "=========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

# Update package index
echo ""
echo "Step 1: Updating package index..."
apt-get update

# Install prerequisites
echo ""
echo "Step 2: Installing prerequisites..."
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
echo ""
echo "Step 3: Adding Docker's official GPG key..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

# Set up Docker repository
echo ""
echo "Step 4: Setting up Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update package index again
echo ""
echo "Step 5: Updating package index with Docker repository..."
apt-get update

# Install Docker Engine, CLI, and Containerd
echo ""
echo "Step 6: Installing Docker Engine, CLI, and Containerd..."
apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# Install Docker Compose standalone (v2 is included as plugin, but adding standalone for compatibility)
echo ""
echo "Step 7: Installing Docker Compose standalone..."
DOCKER_COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep 'tag_name' | cut -d\" -f4)
curl -L "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Add current user to docker group (if not root)
if [ -n "$SUDO_USER" ]; then
    echo ""
    echo "Step 8: Adding $SUDO_USER to docker group..."
    usermod -aG docker $SUDO_USER
    echo "Note: User $SUDO_USER has been added to docker group."
    echo "Please log out and log back in for group changes to take effect."
fi

# Start and enable Docker service
echo ""
echo "Step 9: Starting and enabling Docker service..."
systemctl start docker
systemctl enable docker

# Verify installation
echo ""
echo "Step 10: Verifying installation..."
echo ""
echo "Docker version:"
docker --version

echo ""
echo "Docker Compose version:"
docker-compose --version

echo ""
echo "Docker Compose Plugin version:"
docker compose version

# Test Docker
echo ""
echo "Step 11: Testing Docker with hello-world..."
docker run hello-world

echo ""
echo "=========================================="
echo "Installation completed successfully!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. If you added a user to docker group, log out and log back in"
echo "2. Verify Docker is running: sudo systemctl status docker"
echo "3. Test without sudo: docker ps"
echo ""

