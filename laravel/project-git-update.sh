#!/bin/bash

# Git Update Script for Laravel Project
# This script helps developers update the Laravel project directory easily
# Usage: ./project-git-update.sh [branch-name] [--cache-clear] [--migrate]

set -e  # Exit on any error

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Repository directory path
REPO_DIR="/laravel/laravel-app/vision-lms/"

# Flags for optional tasks
CLEAR_CACHE=false
RUN_MIGRATE=false

# Parse arguments
BRANCH_NAME=""
for arg in "$@"; do
    case $arg in
        --cache-clear)
            CLEAR_CACHE=true
            ;;
        --migrate)
            RUN_MIGRATE=true
            ;;
        --help|-h)
            echo "Usage: $0 [branch-name] [options]"
            echo ""
            echo "Options:"
            echo "  --cache-clear   Clear Laravel cache after git update"
            echo "  --migrate       Run database migrations after git update"
            echo "  --help, -h      Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0                    # Update current branch"
            echo "  $0 main               # Update main branch"
            echo "  $0 develop --cache-clear  # Update develop branch and clear cache"
            echo "  $0 main --cache-clear --migrate  # Update with cache clear and migrations"
            exit 0
            ;;
        -*)
            # Skip flags, already processed
            ;;
        *)
            # Assume it's a branch name if not a flag
            if [ -z "$BRANCH_NAME" ]; then
                BRANCH_NAME="$arg"
            fi
            ;;
    esac
done

echo -e "${BLUE}=========================================="
echo "Laravel Project Git Update Script"
echo "==========================================${NC}"

# Check if directory exists
if [ ! -d "$REPO_DIR" ]; then
    echo -e "${RED}Error: Repository directory does not exist: $REPO_DIR${NC}"
    exit 1
fi

# Change to repository directory
cd "$REPO_DIR"

# Check if it's a git repository
if [ ! -d ".git" ]; then
    echo -e "${RED}Error: $REPO_DIR is not a git repository${NC}"
    echo "Please initialize Git first or check the directory path."
    exit 1
fi

# Check if there are uncommitted changes
if [ -n "$(git status --porcelain)" ]; then
    echo -e "${YELLOW}Warning: You have uncommitted changes in your working directory.${NC}"
    echo "Current status:"
    git status --short
    echo ""
    read -p "Do you want to stash changes before updating? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Stashing changes..."
        git stash push -m "Auto-stash before git update $(date +%Y-%m-%d_%H:%M:%S)"
        STASHED=true
    else
        echo -e "${YELLOW}Continuing with uncommitted changes...${NC}"
        STASHED=false
    fi
else
    STASHED=false
fi

# Get the branch name from argument or use current branch
if [ -z "$BRANCH_NAME" ]; then
    BRANCH_NAME=$(git branch --show-current)
    if [ -z "$BRANCH_NAME" ]; then
        echo -e "${RED}Error: No branch specified and no current branch found.${NC}"
        exit 1
    fi
    echo -e "${BLUE}No branch specified, using current branch: ${GREEN}$BRANCH_NAME${NC}"
else
    echo -e "${BLUE}Requested branch: ${GREEN}$BRANCH_NAME${NC}"
fi

# Fetch latest changes from remote
echo ""
echo -e "${BLUE}Fetching latest changes from remote...${NC}"
if ! git fetch origin 2>&1; then
    echo -e "${YELLOW}Warning: Failed to fetch from origin. Continuing with local repository...${NC}"
fi

# Check if branch exists locally
if git show-ref --verify --quiet refs/heads/"$BRANCH_NAME"; then
    echo -e "${GREEN}Branch '$BRANCH_NAME' exists locally${NC}"
    # Checkout the branch
    echo "Checking out branch: $BRANCH_NAME"
    git checkout "$BRANCH_NAME"
else
    # Check if branch exists on remote
    if git show-ref --verify --quiet refs/remotes/origin/"$BRANCH_NAME"; then
        echo -e "${YELLOW}Branch '$BRANCH_NAME' exists on remote, creating local tracking branch${NC}"
        git checkout -b "$BRANCH_NAME" "origin/$BRANCH_NAME"
    else
        echo -e "${RED}Error: Branch '$BRANCH_NAME' does not exist locally or on remote${NC}"
        echo "Available branches:"
        git branch -a
        exit 1
    fi
fi

# Pull latest changes
echo ""
echo -e "${BLUE}Pulling latest changes for branch: ${GREEN}$BRANCH_NAME${NC}"
if ! git pull origin "$BRANCH_NAME"; then
    echo -e "${RED}Error: Failed to pull changes. There may be conflicts.${NC}"
    if [ "$STASHED" = true ]; then
        echo "Restoring stashed changes..."
        git stash pop
    fi
    exit 1
fi

# Restore stashed changes if any
if [ "$STASHED" = true ]; then
    echo ""
    echo -e "${BLUE}Restoring stashed changes...${NC}"
    if ! git stash pop; then
        echo -e "${YELLOW}Warning: Could not restore stashed changes automatically.${NC}"
        echo "You can restore them manually with: git stash list"
    fi
fi

# Show current status
echo ""
echo -e "${GREEN}=========================================="
echo "Git update completed successfully!"
echo "==========================================${NC}"
echo -e "Current branch: ${GREEN}$(git branch --show-current)${NC}"
echo -e "Latest commit: ${BLUE}$(git log -1 --oneline)${NC}"
echo ""

# Run optional Laravel tasks
if [ "$CLEAR_CACHE" = true ] || [ "$RUN_MIGRATE" = true ]; then
    echo -e "${BLUE}Running Laravel maintenance tasks...${NC}"
    echo ""
    
    # Check if we're in a Docker container or need to use docker exec
    if [ -f "/.dockerenv" ] || [ -n "$DOCKER_CONTAINER" ]; then
        # We're inside a container, run commands directly
        PHP_CMD="php"
    else
        # We're on the host, try to use docker exec
        if command -v docker &> /dev/null; then
            if docker ps --format '{{.Names}}' | grep -q "laravel_php"; then
                PHP_CMD="docker exec laravel_php php"
                echo -e "${BLUE}Using Docker container: laravel_php${NC}"
            else
                echo -e "${YELLOW}Warning: laravel_php container not found. Trying direct commands...${NC}"
                PHP_CMD="php"
            fi
        else
            PHP_CMD="php"
        fi
    fi
    
    # Clear Laravel cache
    if [ "$CLEAR_CACHE" = true ]; then
        echo -e "${BLUE}Clearing Laravel cache...${NC}"
        $PHP_CMD artisan cache:clear 2>/dev/null || echo -e "${YELLOW}Warning: cache:clear failed${NC}"
        $PHP_CMD artisan config:clear 2>/dev/null || echo -e "${YELLOW}Warning: config:clear failed${NC}"
        $PHP_CMD artisan route:clear 2>/dev/null || echo -e "${YELLOW}Warning: route:clear failed${NC}"
        $PHP_CMD artisan view:clear 2>/dev/null || echo -e "${YELLOW}Warning: view:clear failed${NC}"
        echo -e "${GREEN}Cache cleared.${NC}"
        echo ""
    fi
    
    # Run migrations
    if [ "$RUN_MIGRATE" = true ]; then
        echo -e "${BLUE}Running database migrations...${NC}"
        if $PHP_CMD artisan migrate --force; then
            echo -e "${GREEN}Migrations completed.${NC}"
        else
            echo -e "${RED}Error: Migrations failed.${NC}"
        fi
        echo ""
    fi
fi

echo -e "${GREEN}All tasks completed!${NC}"
echo ""

