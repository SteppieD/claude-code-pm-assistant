#!/bin/bash

echo "🧪 Testing PM Assistant Pipeline..."
echo ""

# Create test braindump
TEST_BRAINDUMP="Website for client ABC due Friday but haven't started. Video course module 4 needs recording. Kids soccer game Saturday morning. Email server down since yesterday - customers complaining. Need to invoice Smith LLC for last month's work. Learn TypeScript this week maybe?"

# Create test data
mkdir -p data

# Save test braindump
echo "$TEST_BRAINDUMP" > data/test-braindump.txt
echo "✅ Created test braindump"

# Create sample JSON (simulating Claude output)
cat > data/latest-projects.json << 'EOF'
{
  "extraction_timestamp": "2025-01-15T10:30:00Z",
  "summary": {
    "total_projects": 3,
    "total_tasks": 6,
    "urgent_items": 2,
    "overdue_items": 1,
    "stress_level": "medium"
  },
  "projects": [
    {
      "id": "p1",
      "name": "Client ABC Website",
      "category": "client_work",
      "priority": "critical",
      "deadline": "2025-01-17",
      "status": "not_started",
      "tasks": [
        {
          "id": "t1",
          "name": "Create website mockups",
          "estimated_hours": 4,
          "deadline": "2025-01-17",
          "priority": "critical",
          "dependencies": []
        },
        {
          "id": "t2",
          "name": "Client review meeting",
          "estimated_hours": 1,
          "deadline": "2025-01-18",
          "priority": "high",
          "dependencies": ["t1"]
        }
      ],
      "stakeholders": ["ABC Corp"]
    },
    {
      "id": "p2",
      "name": "Video Course Creation",
      "category": "content_creation",
      "priority": "medium",
      "status": "in_progress",
      "tasks": [
        {
          "id": "t3",
          "name": "Record Module 4",
          "estimated_hours": 3,
          "priority": "medium"
        }
      ]
    }
  ],
  "standalone_tasks": [
    {
      "id": "st1",
      "name": "Fix email server",
      "category": "maintenance",
      "priority": "critical",
      "estimated_hours": 2,
      "context": "Down since yesterday, customers complaining",
      "status": "overdue"
    },
    {
      "id": "st2",
      "name": "Invoice Smith LLC",
      "category": "client_work",
      "priority": "high",
      "context": "Last month's work",
      "estimated_hours": 0.5
    },
    {
      "id": "st3",
      "name": "Kids soccer game",
      "category": "personal",
      "priority": "high",
      "deadline": "2025-01-18",
      "estimated_hours": 3
    }
  ],
  "learning_goals": [
    {
      "name": "Learn TypeScript",
      "category": "professional_development",
      "priority": "low",
      "estimated_hours": 8
    }
  ],
  "emotional_context": {
    "overall_stress": "medium",
    "key_stressors": [
      "Client deadline approaching",
      "Server outage affecting customers"
    ]
  }
}
EOF

echo "✅ Created sample JSON data"

# Test dashboard generation
if command -v node &> /dev/null; then
    echo "🎨 Testing dashboard generation..."
    if node generate-dashboard.js; then
        echo "✅ Dashboard generated successfully!"
        
        # Check if dashboard exists and has content
        if [[ -f "templates/dashboard.html" ]]; then
            LINES=$(wc -l < templates/dashboard.html)
            if [[ $LINES -gt 100 ]]; then
                echo "✅ Dashboard has $LINES lines (looks good!)"
            else
                echo "⚠️  Dashboard seems too small ($LINES lines)"
            fi
        else
            echo "❌ Dashboard file not found"
            exit 1
        fi
    else
        echo "❌ Dashboard generation failed"
        exit 1
    fi
else
    echo "⚠️  Node.js not found - please install it to test"
    exit 1
fi

echo ""
echo "🎉 Pipeline test completed!"
echo ""
echo "To see your dashboard:"
echo "   open templates/dashboard.html"
echo ""
echo "To test with real braindump:"
echo "   ./daily-review.sh"