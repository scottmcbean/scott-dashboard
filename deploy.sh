#!/bin/bash
# Deploy Scott's Dashboard to GitHub Pages
# Run this script once to set up, then re-run anytime to update

GH="/tmp/gh/gh_2.89.0_macOS_arm64/bin/gh"
REPO="scottmcbean/scott-dashboard"
DIR="$(cd "$(dirname "$0")" && pwd)"

# Check if gh is authenticated
if ! $GH auth status &>/dev/null; then
  echo "Not authenticated. Logging in..."
  $GH auth login
fi

# Check if repo exists, create if not
if ! $GH repo view "$REPO" &>/dev/null; then
  echo "Creating repo $REPO..."
  $GH repo create "$REPO" --public --description "Scott's personal dashboard" --confirm
  echo "Enabling GitHub Pages..."
  sleep 2
  $GH api -X POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || true
fi

# Initialize git if needed
cd "$DIR"
if [ ! -d .git ]; then
  git init
  git remote add origin "https://github.com/$REPO.git"
fi

# Copy latest dashboard
cp "/Users/scottmcbean/Desktop/PKA/Scott Inbox/dashboard.html" "$DIR/index.html"

# Commit and push
git add -A
git commit -m "Update dashboard $(date +%Y-%m-%d)" 2>/dev/null || echo "No changes to commit"
git branch -M main
git push -u origin main

echo ""
echo "Dashboard deployed to: https://scottmcbean.github.io/scott-dashboard/"
echo "Done."
