#!/bin/bash

# Git Update Script for Laravel Project
# Updates the repository with optional branch checkout

set -e  # Exit on any error

# Repository directory path
REPO_DIR="/var/www/html/vision-lms/public"

# Check if directory exists
if [ ! -d "$REPO_DIR" ]; then
    echo "Error: Repository directory does not exist: $REPO_DIR"
    exit 1
fi

# Change to repository directory
cd "$REPO_DIR"

# Check if it's a git repository
if [ ! -d ".git" ]; then
    echo "Error: $REPO_DIR is not a git repository"
    exit 1
fi

# Get the branch name from argument or use current branch
if [ -n "$1" ]; then
    BRANCH_NAME="$1"
    echo "Requested branch: $BRANCH_NAME"
else
    BRANCH_NAME=$(git branch --show-current)
    echo "No branch specified, using current branch: $BRANCH_NAME"
fi

# Fetch latest changes from remote
echo ""
echo "Fetching latest changes from remote..."
git fetch origin

# Check if branch exists locally
if git show-ref --verify --quiet refs/heads/"$BRANCH_NAME"; then
    echo "Branch '$BRANCH_NAME' exists locally"
    # Checkout the branch
    echo "Checking out branch: $BRANCH_NAME"
    git checkout "$BRANCH_NAME"
else
    # Check if branch exists on remote
    if git show-ref --verify --quiet refs/remotes/origin/"$BRANCH_NAME"; then
        echo "Branch '$BRANCH_NAME' exists on remote, creating local tracking branch"
        git checkout -b "$BRANCH_NAME" "origin/$BRANCH_NAME"
    else
        echo "Error: Branch '$BRANCH_NAME' does not exist locally or on remote"
        echo "Available branches:"
        git branch -a
        exit 1
    fi
fi

# Pull latest changes
echo ""
echo "Pulling latest changes for branch: $BRANCH_NAME"
git pull origin "$BRANCH_NAME"

# Show current status
echo ""
echo "=========================================="
echo "Git update completed successfully!"
echo "=========================================="
echo "Current branch: $(git branch --show-current)"
echo "Latest commit: $(git log -1 --oneline)"
echo ""

