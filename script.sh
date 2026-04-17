#!/bin/bash

# WhatsApp broadcast script for Sawan Kirpal Ruhani Mission

get_token() {
  TOKEN=$(jq -r '.gateway.auth.token' ~/.openclaw/openclaw.json 2>/dev/null)
  if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
    echo "Error: Could not retrieve gateway token" >&2
    return 1
  fi
  echo "$TOKEN"
}

# Image to attach (local path or URL)
MEDIA="/Users/sahilgulihar/.claude/image-cache/8c5e4eba-88c6-49bf-bbfa-9356453925d5/2.png"

MESSAGE="Sawan Kirpal Ruhani Mission invites you to a talk on Emotional Wellness through Gratitude & Positivity.

Sat, 18 Apr | 5-6 PM
Meeting Hall, Kirpal Bagh
Map: https://maps.app.goo.gl/7VeHweidAQqjXAhHA

Learn to boost wellness & practice live meditation. Free & open to all!

Register: https://shorturl.at/DGc9d
For queries, contact: 7827130004, 9990698913

We look forward to welcoming you!"

# List of recipient numbers (E.164 format)
RECIPIENTS=(

  # Add more numbers here, e.g.:
  # "+919876543210"
  # "+919812345678"
)

TOKEN=$(get_token)
if [ $? -ne 0 ]; then
  exit 1
fi

# Export token for openclaw commands
export OPENCLAW_GATEWAY_TOKEN="$TOKEN"

for phone in "${RECIPIENTS[@]}"; do
  echo "Sending to $phone..."
  openclaw message send \
    --channel whatsapp \
    --target "$phone" \
    --message "$MESSAGE" \
    --media "$MEDIA"
  if [ $? -eq 0 ]; then
    echo "Sent to $phone"
  else
    echo "Failed to send to $phone, retrying with fresh token..."
    TOKEN=$(get_token)
    export OPENCLAW_GATEWAY_TOKEN="$TOKEN"
    openclaw message send \
      --channel whatsapp \
      --target "$phone" \
      --message "$MESSAGE" \
      --media "$MEDIA"
    if [ $? -eq 0 ]; then
      echo "Sent to $phone on retry"
    fi
  fi
  sleep 2  # Rate limiting
done

echo "Broadcast complete!"
