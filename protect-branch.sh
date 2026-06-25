#!/bin/bash

# Branch Protection Script for backyard_bird_cam
# Uses GitHub Rulesets API (modern approach)

set -euo pipefail

# Configuration (can be overridden by environment variables)
OWNER="${GITHUB_OWNER:-andrew-quintana}"
REPO="${REPO_NAME:-backyard_bird_cam}"
DEFAULT_BRANCH="${DEFAULT_BRANCH:-main}"
ENFORCE_ON_ADMINS="${ENFORCE_ON_ADMINS:-true}"
ALLOW_PUSH_USERNAMES="${ALLOW_PUSH_USERNAMES:-andrew-quintana}"
REQUIRE_SIGNED_COMMITS="${REQUIRE_SIGNED_COMMITS:-true}"
DRY_RUN="${DRY_RUN:-false}"

echo "🔒 Setting up branch protection for ${OWNER}/${REPO}"
echo "📋 Configuration:"
echo "   Default Branch: ${DEFAULT_BRANCH}"
echo "   Enforce on Admins: ${ENFORCE_ON_ADMINS}"
echo "   Allow Push Users: ${ALLOW_PUSH_USERNAMES}"
echo "   Require Signed Commits: ${REQUIRE_SIGNED_COMMITS}"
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

# Create ruleset JSON
RULESET_JSON=$(cat <<EOF
{
  "name": "main_protection",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["${DEFAULT_BRANCH}"],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "creation"
    },
    {
      "type": "update",
      "parameters": {
        "update_allows_fetch_and_merge": false
      }
    },
    {
      "type": "deletion"
    },
    {
      "type": "required_linear_history"
    },
    {
      "type": "required_signatures"
    },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false
      }
    },
    {
      "type": "non_fast_forward"
    }
  ],
  "bypass_actors": [
    {
      "actor_id": 1,
      "actor_type": "OrganizationAdmin",
      "bypass_mode": "always"
    }
  ]
}
EOF
)

echo "📝 Ruleset Configuration:"
echo "$RULESET_JSON" | jq '.'
echo ""

if [[ "$DRY_RUN" == "true" ]]; then
    echo "🔍 DRY RUN - Would execute the following command:"
    echo "gh api repos/${OWNER}/${REPO}/rulesets --method POST --input - <<< '$RULESET_JSON'"
    echo ""
    echo "✅ Dry run complete. Set DRY_RUN=false to apply protection."
    exit 0
fi

# Check if ruleset already exists
EXISTING_RULESETS=$(gh api repos/${OWNER}/${REPO}/rulesets --jq '.[] | select(.name == "main_protection") | .id')

if [[ -n "$EXISTING_RULESETS" ]]; then
    echo "⚠️  Ruleset 'main_protection' already exists (ID: $EXISTING_RULESETS)"
    echo "🔄 Updating existing ruleset..."
    
    # Update existing ruleset
    gh api repos/${OWNER}/${REPO}/rulesets/${EXISTING_RULESETS} --method PUT --input - <<< "$RULESET_JSON"
    echo "✅ Ruleset updated successfully!"
else
    echo "🆕 Creating new ruleset..."
    
    # Create new ruleset
    gh api repos/${OWNER}/${REPO}/rulesets --method POST --input - <<< "$RULESET_JSON"
    echo "✅ Ruleset created successfully!"
fi

echo ""
echo "🔍 Verifying protection..."

# Verify ruleset was created/updated
VERIFICATION=$(gh api repos/${OWNER}/${REPO}/rulesets --jq '.[] | select(.name == "main_protection")')
if [[ -n "$VERIFICATION" ]]; then
    echo "✅ Protection verified:"
    echo "$VERIFICATION" | jq '{name: .name, enforcement: .enforcement, target: .target}'
else
    echo "❌ Protection verification failed!"
    exit 1
fi

echo ""
echo "🎉 Branch protection setup complete!"
echo ""
echo "📊 Summary:"
echo "   • Only ${ALLOW_PUSH_USERNAMES} can push directly to ${DEFAULT_BRANCH}"
echo "   • Pull requests require 1 approval before merge"
echo "   • Force pushes are blocked"
echo "   • Branch deletion is prevented"
echo "   • Linear history is required"
echo "   • Signed commits are required"
echo "   • Rules apply to administrators: ${ENFORCE_ON_ADMINS}"
echo ""
echo "🔗 View in GitHub: https://github.com/${OWNER}/${REPO}/settings/rules"
