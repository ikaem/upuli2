#!/bin/bash

# GitHub Issue Retrieval Script
# Fetches issues from ikaem/upuli2 repository
# Supports: by number, search query, list recent
# Uses: gh CLI (with fallback to curl API)

set -e

REPO="ikaem/upuli2"
API_BASE="https://api.github.com/repos/${REPO}"

# Helper: Print formatted issue
print_issue() {
  local json=$1
  echo "[#$(echo "$json" | jq -r '.number')] $(echo "$json" | jq -r '.title')"
  echo "  State: $(echo "$json" | jq -r '.state')"
  echo "  Created: $(echo "$json" | jq -r '.created_at' | cut -d'T' -f1)"
  if [ "$(echo "$json" | jq -r '.assignee')" != "null" ]; then
    echo "  Assignee: $(echo "$json" | jq -r '.assignee.login')"
  fi
  echo "  Labels: $(echo "$json" | jq -r '[.labels[].name] | join(", ")')"
  echo "  Body: $(echo "$json" | jq -r '.body' | head -c 200)..."
  echo ""
}

# Helper: Try gh CLI first, fall back to API
get_with_auth() {
  local url=$1
  
  # Try gh CLI
  if command -v gh &> /dev/null; then
    if gh auth token &> /dev/null; then
      gh api "$url" 2>/dev/null && return 0
    fi
  fi
  
  # Fall back to curl + token
  local token
  if command -v gh &> /dev/null; then
    token=$(gh auth token 2>/dev/null || echo "")
  elif [ -n "$GITHUB_TOKEN" ]; then
    token="$GITHUB_TOKEN"
  fi
  
  if [ -n "$token" ]; then
    curl -s -H "Authorization: token $token" "$API_BASE$url"
  else
    curl -s "$API_BASE$url"
  fi
}

# Main logic
case "$1" in
  --number)
    NUMBER=$2
    echo "Fetching issue #$NUMBER from $REPO..."
    ISSUE=$(get_with_auth "/issues/$NUMBER")
    
    if echo "$ISSUE" | jq -e '.message' &>/dev/null; then
      echo "Error: $(echo "$ISSUE" | jq -r '.message')"
      exit 1
    fi
    
    print_issue "$ISSUE"
    ;;
    
  --search)
    QUERY=$2
    echo "Searching issues for: $QUERY"
    RESULTS=$(get_with_auth "/issues?q=$QUERY")
    
    COUNT=$(echo "$RESULTS" | jq -r 'if type=="array" then length else 0 end')
    echo "Found $COUNT matching issues:"
    echo ""
    
    echo "$RESULTS" | jq -r '.[] | @base64' | while read encoded; do
      ISSUE=$(echo "$encoded" | base64 -d)
      print_issue "$ISSUE"
    done
    ;;
    
  --recent)
    LIMIT=${2:-5}
    echo "Fetching $LIMIT recent issues..."
    ISSUES=$(get_with_auth "/issues?per_page=$LIMIT&sort=created&direction=desc")
    
    echo "$ISSUES" | jq -r '.[] | @base64' | while read encoded; do
      ISSUE=$(echo "$encoded" | base64 -d)
      print_issue "$ISSUE"
    done
    ;;
    
  *)
    echo "GitHub Issue Retrieval"
    echo ""
    echo "Usage:"
    echo "  $0 --number <num>     Get specific issue"
    echo "  $0 --search <query>   Search issues"
    echo "  $0 --recent [count]   List recent issues (default: 5)"
    echo ""
    echo "Examples:"
    echo "  $0 --number 5"
    echo "  $0 --search 'state:open label:bug'"
    echo "  $0 --recent 10"
    exit 1
    ;;
esac
