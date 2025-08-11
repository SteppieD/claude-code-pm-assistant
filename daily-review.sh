#!/bin/bash

echo "================================================"
echo "    🌅 Claude Code PM - Daily Review"
echo "================================================"
echo ""
echo "Let's organize your day! What's on your mind?"
echo "(Type everything, then press Ctrl+D when done)"
echo ""
echo "------------------------------------------------"

# Create temporary file for braindump
TEMP_FILE=$(mktemp)
cat > "$TEMP_FILE"

echo ""
echo "------------------------------------------------"
echo "🤖 Processing your braindump with Claude Code..."
echo ""

# Check if Claude is available
if command -v claude &> /dev/null; then
    # Process the braindump
    claude "Process this braindump and extract all projects, tasks, and deadlines. Output structured JSON." \
      --agent braindump-processor < "$TEMP_FILE"
    
    echo ""
    echo "📊 Opening your dashboard..."
    
    # Open dashboard in default browser
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open templates/dashboard.html
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xdg-open templates/dashboard.html
    else
        echo "Please open templates/dashboard.html in your browser"
    fi
else
    echo "⚠️  Claude Code not found. Please install it first:"
    echo "   Visit: https://claude.ai/code"
    echo ""
    echo "For now, here's your braindump saved to: braindump-$(date +%Y%m%d).txt"
    cp "$TEMP_FILE" "braindump-$(date +%Y%m%d).txt"
fi

# Clean up
rm "$TEMP_FILE"

echo ""
echo "✅ Daily review complete! Focus on your top 3 tasks."
echo ""