#!/bin/bash

echo "================================================"
echo "    🌅 Claude Code PM - Daily Review"
echo "================================================"
echo ""

# Check if Claude is available first
if command -v claude &> /dev/null; then
    echo "🤖 Starting guided braindump session..."
    echo ""
    
    # Use braindump-initiator agent to guide the user
    TEMP_FILE=$(mktemp)
    claude "Help this user do a complete brain dump. Guide them through getting everything out of their head - work, personal, deadlines, stress, everything. Be encouraging and ask follow-up questions to make sure they get it all out. Once they've dumped everything, just return their complete braindump text for processing." \
      --agent braindump-initiator > "$TEMP_FILE"
    
    # Check if we got any content
    if [[ ! -s "$TEMP_FILE" ]]; then
        echo ""
        echo "No braindump received. Let's try the manual approach:"
        echo "What's on your mind? (Type everything, then press Ctrl+D)"
        echo "------------------------------------------------"
        cat > "$TEMP_FILE"
    fi
else
    echo "Let's organize your day! What's on your mind?"
    echo "(Type everything, then press Ctrl+D when done)"
    echo ""
    echo "------------------------------------------------"
    
    # Create temporary file for braindump
    TEMP_FILE=$(mktemp)
    cat > "$TEMP_FILE"
fi

echo ""
echo "------------------------------------------------"
echo "🤖 Processing your braindump with Claude Code..."
echo ""

# Check if Claude is available
if command -v claude &> /dev/null; then
    # Create data directory if it doesn't exist
    mkdir -p data
    
    # Save braindump for reference
    BRAINDUMP_FILE="data/braindump-$(date +%Y%m%d-%H%M%S).txt"
    cp "$TEMP_FILE" "$BRAINDUMP_FILE"
    echo "📝 Braindump saved to: $BRAINDUMP_FILE"
    
    # Process the braindump and save JSON output
    JSON_OUTPUT="data/latest-projects.json"
    echo "🤖 Processing braindump..."
    
    if claude "Process this braindump and extract all projects, tasks, and deadlines. Output structured JSON following the format in agents/braindump-processor.md" \
      --agent braindump-processor < "$TEMP_FILE" > "$JSON_OUTPUT"; then
        
        echo "✅ Project data saved to: $JSON_OUTPUT"
        
        # Generate dynamic dashboard
        if command -v node &> /dev/null; then
            echo "🎨 Generating dynamic dashboard..."
            if node generate-dashboard.js; then
                echo "📊 Dashboard generated successfully!"
            else
                echo "⚠️  Dashboard generation failed, using fallback."
            fi
        else
            echo "⚠️  Node.js not found. Install Node.js for dynamic dashboards."
            echo "Using processed JSON data in: $JSON_OUTPUT"
        fi
        
        # Open dashboard in default browser
        echo "🌐 Opening your personalized dashboard..."
        if [[ "$OSTYPE" == "darwin"* ]]; then
            open templates/dashboard.html
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            xdg-open templates/dashboard.html
        else
            echo "Please open templates/dashboard.html in your browser"
        fi
        
    else
        echo "❌ Failed to process braindump. Check your input and try again."
        echo "Braindump saved to: $BRAINDUMP_FILE"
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