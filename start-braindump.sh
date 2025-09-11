#!/bin/bash

echo "🧠 Claude Code PM Assistant - Guided Brain Dump"
echo "================================================"
echo ""
echo "I'm going to help you get everything out of your head"
echo "and transform it into an organized action plan!"
echo ""

# Check if Claude Code is available
if command -v claude &> /dev/null; then
    echo "🤖 Starting your personalized braindump session..."
    echo ""
    
    # Start guided braindump session
    claude --agent braindump-initiator "I need to do a brain dump. Help me get everything out of my head - work projects, personal tasks, deadlines, stress, everything that's cluttering my mental space. Guide me through this process and ask follow-up questions to make sure I get it all out."
    
else
    echo "❌ Claude Code not found!"
    echo ""
    echo "To use the guided braindump feature, please:"
    echo "1. Install Claude Code from https://claude.ai/code"
    echo "2. Run this script again"
    echo ""
    echo "Or use the manual version:"
    echo "   ./daily-review.sh"
fi