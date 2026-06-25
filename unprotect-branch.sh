#!/bin/bash

# Branch Protection Removal Script for backyard_bird_cam
# Removes GitHub Rulesets protection

set -euo pipefail

# Configuration (can be overridden by environment variables)
OWNER="${GITHUB_OWNER:-andrew-quintana}"
REPO="${REPO_NAME:-backyard_bird_cam}"
DRY_RUN="${DRY_RUN:-false}"

echo "🔓 Removing branch protection from ${OWNER}/${REPO}"
echo "📋 Configuration:"
echo "   Owner: ${OWNER}"
echo "   Repository: ${REPO}"
echo "   Dry Run: ${DRY_RUN}"
echo ""

# Check if gh CLI is available
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI (gh) is not installed. Please install it first."
    exit 1
fi

# Check authentication
if ! gh auth status &> /dev/null; then
    echo "❌ Not authenticated with GitHub CLI. Please run 'gh auth login' first."
    exit 1
fi

# Find existing ruleset
RULESET_ID=$(gh api repos/${OWNER}/${REPO}/rulesets --jq '.[] | select(.name == "main_protection") | .id')

if [[ -z "$RULESET_ID" ]]; then
    echo "ℹ️  No 'main_protection' ruleset found. Nothing to remove."
    exit 0
fi

echo "🔍 Found ruleset 'main_protection' (ID: ${RULESET_ID})"

if [[ "$DRY_RUN" == "true" ]]; then
    echo "🔍 DRY RUN - Would execute the following command:"
    echo "gh api repos/${OWNER}/${REPO}/rulesets/${RULESET_ID} --method DELETE"
    echo ""
    echo "✅ Dry run complete. Set DRY_RUN=false to remove protection."
    exit 0
fi

# Confirm removal
echo "⚠️  This will remove all branch protection rules!"
read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Operation cancelled."
    exit 1
fi

# Remove ruleset
echo "🗑️  Removing ruleset..."
gh api repos/${OWNER}/${REPO}/rulesets/${RULESET_ID} --method DELETE

echo "✅ Branch protection removed successfully!"
echo ""
echo "🔍 Verifying removal..."

# Verify removal
VERIFICATION=$(gh api repos/${OWNER}/${REPO}/rulesets --jq '.[] | select(.name == "main_protection")')
if [[ -z "$VERIFICATION" ]]; then
    echo "✅ Protection removal verified!"
else
    echo "❌ Protection removal verification failed!"
    exit 1
fi

echo ""
echo "🎉 Branch protection has been completely removed!"
echo "🔗 View in GitHub: https://github.com/${OWNER}/${REPO}/settings/rules"
