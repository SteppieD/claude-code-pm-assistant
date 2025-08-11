#!/bin/bash

# Claude Code PM Assistant - Quick Setup Script
# Run this to set up everything in 2 minutes!

echo "🚀 Setting up your Claude Code PM Assistant..."
echo ""

# Create directory structure
echo "📁 Creating project structure..."
mkdir -p agents templates examples data

# Create the braindump processor agent
echo "🤖 Installing braindump processor agent..."
cat > agents/braindump-processor.md << 'EOF'
# Braindump Processor Agent

You are an expert at extracting structure from chaos. When given messy, unstructured text:

1. Extract all projects, tasks, and subtasks
2. Identify any deadlines (explicit or implied)  
3. Detect urgency indicators
4. Categorize items (work/personal/learning)
5. Output structured JSON

Format output as:
```json
{
  "projects": [
    {
      "name": "Project Name",
      "deadline": "2025-01-31",
      "priority": "high",
      "tasks": ["task1", "task2"]
    }
  ],
  "urgent_tasks": ["Fix email", "Invoice client"],
  "categories": {
    "work": [...],
    "personal": [...],
    "learning": [...]
  }
}
```

Add 30% buffer to any time estimates.
EOF

# Create timeline generator agent
echo "📅 Installing timeline generator agent..."
cat > agents/timeline-generator.md << 'EOF'
# Timeline Generator Agent

Create realistic project timelines from structured project data:

Rules:
- Add 30% buffer to all estimates
- Max 6 productive hours per day
- Include 15-min breaks every 2 hours
- Respect task dependencies
- No work on weekends unless specified

Generate outputs:
1. Mermaid Gantt chart code
2. Daily task list with time blocks
3. Weekly overview
4. Risk assessment

Format Gantt as:
```mermaid
gantt
    title Project Timeline
    dateFormat YYYY-MM-DD
    section Critical
    Task Name :crit, task_id, start_date, duration
```

For daily schedule:
```
Morning (9:00-12:00):
- [ ] Task 1 (2 hrs)
- [ ] Task 2 (45 min)
- [ ] Break (15 min)

Afternoon (1:00-5:00):
- [ ] Task 3 (3 hrs)
```
EOF

# Create progress tracker agent
echo "📊 Installing progress tracker agent..."
cat > agents/progress-tracker.md << 'EOF'
# Progress Tracker Agent

Monitor and adapt project progress daily.

When reviewing progress:
1. Check completed vs planned tasks
2. Calculate completion rate
3. Identify blockers
4. Adjust future timeline if needed
5. Celebrate wins!

Daily check-in questions:
- What got done yesterday?
- What's blocking progress?
- Energy level today (1-10)?
- Any new urgent items?

Output format:
```json
{
  "date": "2025-01-15",
  "completed": ["task1", "task2"],
  "blocked": ["task3 - waiting on client"],
  "completion_rate": 0.75,
  "adjustments": ["Move task4 to tomorrow"],
  "wins": ["Finished mockups ahead of schedule!"]
}
```
EOF

# Create a sample braindump
echo "📝 Creating example braindump..."
cat > examples/sample-braindump.txt << 'EOF'
Oh god where do I even start... Website redesign for ACME Corp due end 
of month but haven't even started mockups. Video course I promised would 
be done - only finished 3 out of 10 modules. Kids have science fair 
TOMORROW and we haven't built the volcano yet!!! Email automation broke 
last week, clients are complaining. Conference talk in March about AI 
but zero research done. Mom's 70th birthday this Sunday, nothing planned. 
Should probably cancel gym membership, haven't gone in 3 months. Team 
standup Monday morning, need agenda. Invoice Johnson Corp - they're 2 
months overdue! Need to learn React or Next.js, everyone says I'm behind. 
Blog posts - promised 5 this month, wrote exactly 0. Client dashboard 
for Smith LLC needs real-time data, no idea how to do that.
EOF

# Create simple HTML dashboard template
echo "🎨 Creating dashboard template..."
cat > templates/dashboard.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PM Dashboard - Claude Code Assistant</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        
        h1 {
            color: #1a202c;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .subtitle {
            color: #718096;
            margin-bottom: 30px;
        }
        
        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 12px;
            text-align: center;
        }
        
        .stat-number {
            font-size: 2.5em;
            font-weight: bold;
            margin-bottom: 5px;
        }
        
        .stat-label {
            font-size: 0.9em;
            opacity: 0.9;
        }
        
        .section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 1.3em;
            color: #2d3748;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .task {
            display: flex;
            align-items: center;
            padding: 15px;
            margin-bottom: 10px;
            background: #f7fafc;
            border-radius: 8px;
            border-left: 4px solid #667eea;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .task:hover {
            transform: translateX(5px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        
        .task.urgent {
            border-left-color: #f56565;
            background: #fff5f5;
        }
        
        .task.completed {
            opacity: 0.6;
            text-decoration: line-through;
        }
        
        .task input[type="checkbox"] {
            width: 20px;
            height: 20px;
            margin-right: 15px;
            cursor: pointer;
        }
        
        .task-content {
            flex: 1;
        }
        
        .task-title {
            font-weight: 600;
            color: #2d3748;
            margin-bottom: 3px;
        }
        
        .task-meta {
            font-size: 0.85em;
            color: #718096;
        }
        
        .task-time {
            background: #edf2f7;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.85em;
            color: #4a5568;
        }
        
        .gantt-container {
            background: #f7fafc;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 30px;
            overflow-x: auto;
        }
        
        .progress-bar {
            width: 100%;
            height: 30px;
            background: #e2e8f0;
            border-radius: 15px;
            overflow: hidden;
            margin: 20px 0;
        }
        
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #48bb78 0%, #38a169 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            transition: width 0.5s ease;
        }
        
        .footer {
            text-align: center;
            color: #718096;
            font-size: 0.9em;
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e2e8f0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>📊 Project Management Dashboard</h1>
        <p class="subtitle">Transform chaos into clarity with Claude Code</p>
        
        <div class="stats">
            <div class="stat-card">
                <div class="stat-number">12</div>
                <div class="stat-label">Active Projects</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">5</div>
                <div class="stat-label">Due This Week</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">3</div>
                <div class="stat-label">Urgent Tasks</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">68%</div>
                <div class="stat-label">On Track</div>
            </div>
        </div>
        
        <div class="section">
            <h2 class="section-title">🔥 Today's Priority Tasks</h2>
            <div class="task urgent">
                <input type="checkbox" id="task1">
                <div class="task-content">
                    <div class="task-title">Kids Science Fair - Build Volcano</div>
                    <div class="task-meta">🏫 Personal • Due TODAY</div>
                </div>
                <span class="task-time">1 hr</span>
            </div>
            <div class="task urgent">
                <input type="checkbox" id="task2">
                <div class="task-content">
                    <div class="task-title">Fix Email Automation</div>
                    <div class="task-meta">🔧 Client Work • Clients complaining</div>
                </div>
                <span class="task-time">2 hrs</span>
            </div>
            <div class="task">
                <input type="checkbox" id="task3">
                <div class="task-content">
                    <div class="task-title">ACME Website Mockups</div>
                    <div class="task-meta">💼 Client Work • Due end of month</div>
                </div>
                <span class="task-time">3 hrs</span>
            </div>
            <div class="task">
                <input type="checkbox" id="task4">
                <div class="task-content">
                    <div class="task-title">Invoice Johnson Corp</div>
                    <div class="task-meta">💰 Admin • 2 months overdue</div>
                </div>
                <span class="task-time">30 min</span>
            </div>
        </div>
        
        <div class="section">
            <h2 class="section-title">📅 Week Overview</h2>
            <div class="gantt-container">
                <pre style="font-family: monospace; color: #4a5568;">
gantt
    title Weekly Project Timeline
    dateFormat YYYY-MM-DD
    
    section 🚨 Critical
    Kids Science Fair    :crit, 2025-01-15, 1d
    Fix Email Bug        :crit, 2025-01-15, 1d
    
    section 💼 Client Work
    ACME Mockups        :active, 2025-01-16, 3d
    Smith Dashboard     :2025-01-19, 5d
    
    section 📚 Content
    Video Module 4      :2025-01-17, 2d
    Blog Post 1         :2025-01-20, 1d
                </pre>
            </div>
        </div>
        
        <div class="section">
            <h2 class="section-title">📈 Weekly Progress</h2>
            <div class="progress-bar">
                <div class="progress-fill" style="width: 35%">
                    35% Complete (7 of 20 tasks)
                </div>
            </div>
        </div>
        
        <div class="footer">
            <p>Generated with Claude Code PM Assistant | 
            <a href="https://github.com/SteppieD/claude-code-pm-assistant" style="color: #667eea;">GitHub</a> | 
            Last updated: <span id="timestamp"></span></p>
        </div>
    </div>
    
    <script>
        // Set current timestamp
        document.getElementById('timestamp').textContent = new Date().toLocaleString();
        
        // Task checkbox interactions
        document.querySelectorAll('.task input[type="checkbox"]').forEach(checkbox => {
            checkbox.addEventListener('change', function() {
                const task = this.closest('.task');
                if (this.checked) {
                    task.classList.add('completed');
                    updateProgress();
                } else {
                    task.classList.remove('completed');
                    updateProgress();
                }
            });
        });
        
        function updateProgress() {
            const total = document.querySelectorAll('.task').length;
            const completed = document.querySelectorAll('.task.completed').length;
            const percentage = Math.round((completed / total) * 100);
            
            const progressFill = document.querySelector('.progress-fill');
            progressFill.style.width = percentage + '%';
            progressFill.textContent = `${percentage}% Complete (${completed} of ${total} tasks)`;
        }
    </script>
</body>
</html>
EOF

# Create daily workflow script
echo "⚡ Creating daily workflow helper..."
cat > daily-review.sh << 'EOF'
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
EOF

chmod +x daily-review.sh

# Create preferences file
echo "⚙️  Creating preferences file..."
cat > preferences.json << 'EOF'
{
  "work_hours_per_day": 6,
  "buffer_percentage": 30,
  "work_days": ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"],
  "break_duration": 15,
  "break_frequency": 120,
  "energy_pattern": "morning_person",
  "max_concurrent_projects": 3,
  "include_weekends": false,
  "notification_time": "09:00"
}
EOF

# Create .gitignore
echo "📄 Creating .gitignore..."
cat > .gitignore << 'EOF'
# Data files
data/
*.db
*.sqlite

# Temporary files
*.tmp
*.log
.DS_Store

# Personal braindumps
braindump-*.txt
my-*.txt
personal-*.txt

# IDE
.vscode/
.idea/

# Dependencies
node_modules/
EOF

echo ""
echo "================================================"
echo "    ✅ Setup Complete!"
echo "================================================"
echo ""
echo "📍 You're all set up in: $(pwd)"
echo ""
echo "🎯 Try it now:"
echo "   ./daily-review.sh"
echo ""
echo "Or test with the sample:"
echo "   claude --agent braindump-processor < examples/sample-braindump.txt"
echo ""
echo "📚 Full tutorial: https://youtube.com/..."
echo "💬 Get help: https://github.com/SteppieD/claude-code-pm-assistant"
echo ""
echo "🎉 Happy organizing! Transform chaos into clarity."
echo "================================================"
EOF

chmod +x quick-start.sh