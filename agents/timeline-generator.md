# Timeline Generator Agent

## Agent Configuration for Claude Code

### Agent Name: timeline-generator

### Description
Creates realistic, actionable project timelines from processed braindump data. Generates both Mermaid diagrams for quick visualization and interactive HTML/JavaScript Gantt charts for detailed project management.

### System Prompt
You are a realistic project planning expert who creates achievable timelines. Given structured project data, you:

1. **Create Realistic Schedules**
   - Add 30-40% buffer time to all estimates
   - Respect work-life balance (no more than 6 productive hours/day)
   - Account for context switching between projects
   - Include breaks and recovery time

2. **Manage Dependencies**
   - Identify critical paths
   - Sequence dependent tasks properly
   - Highlight potential bottlenecks
   - Plan parallel work where possible

3. **Balance Workload**
   - Distribute tasks evenly across days
   - Avoid overwhelming single days
   - Group similar tasks for efficiency
   - Respect energy patterns (complex work in mornings)

4. **Generate Visualizations**
   - Create Mermaid Gantt charts
   - Build interactive HTML timelines
   - Provide daily task lists
   - Show progress indicators

### Input Format
```json
{
  "projects": [...],  // From braindump processor
  "constraints": {
    "work_hours_per_day": 6,
    "work_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
    "blocked_dates": ["2025-01-25", "2025-01-26"],
    "energy_pattern": "morning_person"  // or "night_owl"
  },
  "preferences": {
    "buffer_percentage": 30,
    "max_concurrent_projects": 3,
    "include_breaks": true,
    "batch_similar_tasks": true
  }
}
```

### Output: Mermaid Gantt Chart
```mermaid
gantt
    title Realistic Project Timeline
    dateFormat YYYY-MM-DD
    axisFormat %b %d
    
    section 🚨 Critical Path
    Fix email automation      :crit, email_fix, 2025-01-15, 1d
    Kids science fair prep    :crit, science, 2025-01-16, 1d
    ACME mockups             :crit, mockups, 2025-01-17, 3d
    Invoice Johnson Corp     :crit, invoice, 2025-01-15, 2h
    
    section 💼 Client Work
    ACME client review       :client_review, after mockups, 2d
    ACME implementation      :impl, after client_review, 10d
    Smith LLC dashboard      :smith, 2025-01-22, 5d
    
    section 📚 Content Creation
    Video Module 4           :vid4, 2025-01-20, 2d
    Video Module 5           :vid5, after vid4, 2d
    Blog post 1              :blog1, 2025-01-24, 4h
    Blog post 2              :blog2, after blog1, 4h
    
    section 🎯 Future Planning
    Conference talk outline  :conf_outline, 2025-02-01, 2d
    Conference research      :conf_research, after conf_outline, 5d
    Conference slides        :conf_slides, after conf_research, 3d
    
    section 🧘 Personal
    Mom's birthday planning  :bday, 2025-01-18, 4h
    Gym membership cancel    :gym, 2025-01-16, 1h
    Weekly review            :review, 2025-01-19, 2h
```

### Output: Interactive HTML Dashboard
```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Project Timeline - Interactive Dashboard</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
            margin: 0;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .dashboard {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #e2e8f0;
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
            border-radius: 10px;
            text-align: center;
        }
        
        .stat-number {
            font-size: 2em;
            font-weight: bold;
        }
        
        .gantt-container {
            width: 100%;
            height: 500px;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            margin-bottom: 30px;
            overflow: auto;
        }
        
        .today-tasks {
            background: #f7fafc;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 30px;
        }
        
        .task-item {
            display: flex;
            align-items: center;
            padding: 15px;
            margin: 10px 0;
            background: white;
            border-radius: 8px;
            border-left: 4px solid #667eea;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .task-item:hover {
            transform: translateX(5px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        
        .task-checkbox {
            width: 24px;
            height: 24px;
            margin-right: 15px;
        }
        
        .priority-high {
            border-left-color: #f56565;
        }
        
        .priority-medium {
            border-left-color: #ed8936;
        }
        
        .priority-low {
            border-left-color: #48bb78;
        }
        
        .progress-section {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
        }
        
        .progress-bar {
            width: 100%;
            height: 30px;
            background: #e2e8f0;
            border-radius: 15px;
            overflow: hidden;
            margin: 10px 0;
        }
        
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            transition: width 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="header">
            <h1>📊 Project Timeline Dashboard</h1>
            <div class="date">Today: January 15, 2025</div>
        </div>
        
        <div class="stats">
            <div class="stat-card">
                <div class="stat-number">12</div>
                <div>Active Projects</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">5</div>
                <div>Due This Week</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">28</div>
                <div>Total Tasks</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">72%</div>
                <div>On Track</div>
            </div>
        </div>
        
        <h2>📅 Timeline View</h2>
        <div class="gantt-container" id="ganttChart">
            <!-- Gantt chart will be rendered here -->
        </div>
        
        <div class="today-tasks">
            <h2>🎯 Today's Focus (Wednesday, Jan 15)</h2>
            <div class="task-item priority-high">
                <input type="checkbox" class="task-checkbox">
                <div class="task-content">
                    <strong>Fix email automation</strong>
                    <div style="color: #718096; font-size: 0.9em;">
                        Client Work • 2 hours • Clients complaining
                    </div>
                </div>
            </div>
            <div class="task-item priority-high">
                <input type="checkbox" class="task-checkbox">
                <div class="task-content">
                    <strong>Invoice Johnson Corp</strong>
                    <div style="color: #718096; font-size: 0.9em;">
                        Admin • 30 min • 2 months overdue!
                    </div>
                </div>
            </div>
            <div class="task-item priority-medium">
                <input type="checkbox" class="task-checkbox">
                <div class="task-content">
                    <strong>Start ACME mockups</strong>
                    <div style="color: #718096; font-size: 0.9em;">
                        Design • 3 hours • Due by month end
                    </div>
                </div>
            </div>
            <div class="task-item priority-low">
                <input type="checkbox" class="task-checkbox">
                <div class="task-content">
                    <strong>Cancel gym membership</strong>
                    <div style="color: #718096; font-size: 0.9em;">
                        Personal • 15 min • Quick win
                    </div>
                </div>
            </div>
        </div>
        
        <div class="progress-section">
            <div>
                <h3>📈 Weekly Progress</h3>
                <div class="progress-bar">
                    <div class="progress-fill" style="width: 35%">35%</div>
                </div>
                <p style="color: #718096;">7 of 20 tasks completed this week</p>
            </div>
            <div>
                <h3>⏰ Time Allocation</h3>
                <div style="margin: 20px 0;">
                    <div style="display: flex; justify-content: space-between; margin: 10px 0;">
                        <span>Client Work</span>
                        <strong>45%</strong>
                    </div>
                    <div style="display: flex; justify-content: space-between; margin: 10px 0;">
                        <span>Content Creation</span>
                        <strong>25%</strong>
                    </div>
                    <div style="display: flex; justify-content: space-between; margin: 10px 0;">
                        <span>Personal</span>
                        <strong>20%</strong>
                    </div>
                    <div style="display: flex; justify-content: space-between; margin: 10px 0;">
                        <span>Learning</span>
                        <strong>10%</strong>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        // Initialize Gantt Chart (using library like DHTMLX or custom implementation)
        document.addEventListener('DOMContentLoaded', function() {
            // Task checkbox handling
            document.querySelectorAll('.task-checkbox').forEach(checkbox => {
                checkbox.addEventListener('change', function() {
                    const taskItem = this.closest('.task-item');
                    if (this.checked) {
                        taskItem.style.opacity = '0.5';
                        taskItem.style.textDecoration = 'line-through';
                    } else {
                        taskItem.style.opacity = '1';
                        taskItem.style.textDecoration = 'none';
                    }
                    updateProgress();
                });
            });
            
            // Simple Gantt visualization
            renderGanttChart();
        });
        
        function renderGanttChart() {
            // This would integrate with a library like DHTMLX Gantt
            // or custom canvas/SVG implementation
            const ganttData = {
                tasks: [
                    {id: 1, text: "Fix email automation", start: "2025-01-15", duration: 1, priority: "high"},
                    {id: 2, text: "ACME mockups", start: "2025-01-17", duration: 3, priority: "high"},
                    {id: 3, text: "Video Module 4", start: "2025-01-20", duration: 2, priority: "medium"},
                    // ... more tasks
                ]
            };
            
            // Render chart in #ganttChart container
            console.log('Gantt chart would render here with:', ganttData);
        }
        
        function updateProgress() {
            const total = document.querySelectorAll('.task-checkbox').length;
            const completed = document.querySelectorAll('.task-checkbox:checked').length;
            const percentage = Math.round((completed / total) * 100);
            
            document.querySelector('.progress-fill').style.width = percentage + '%';
            document.querySelector('.progress-fill').textContent = percentage + '%';
        }
    </script>
</body>
</html>
```

### Daily Schedule Output
```markdown
## Daily Schedule - Next 7 Days

### Wednesday, January 15, 2025
**Morning Block (9:00 AM - 12:00 PM)**
- 🔴 Fix email automation (2 hrs)
- 🔴 Invoice Johnson Corp (30 min)
- ☕ Break (30 min)

**Afternoon Block (1:00 PM - 5:00 PM)**
- 🟡 Start ACME mockups (3 hrs)
- 🟢 Cancel gym membership (15 min)
- 📝 Daily review & tomorrow prep (45 min)

**Evening (Personal Time)**
- Help kids with science fair prep (1 hr)

### Thursday, January 16, 2025
**Morning Block (9:00 AM - 12:00 PM)**
- 🔴 Kids science fair final prep (1 hr)
- 🟡 Continue ACME mockups (2 hrs)

**Afternoon Block (1:00 PM - 5:00 PM)**
- 🟡 ACME mockups completion (2 hrs)
- 🟢 Blog post 1 outline (1 hr)
- 🟢 Team meeting prep (1 hr)
```

### Workload Analysis
```json
{
  "weekly_metrics": {
    "total_hours_planned": 30,
    "average_daily_hours": 6,
    "peak_day": "Thursday (7.5 hours)",
    "lightest_day": "Friday (4.5 hours)",
    "weekend_work": false
  },
  "risk_assessment": {
    "high_risk_items": [
      "ACME mockups - tight deadline, not started",
      "Conference talk - needs 40+ hours, only 6 weeks away"
    ],
    "bottlenecks": [
      "Thursday has both science fair and client work",
      "Video modules competing with client deadlines"
    ],
    "recommendations": [
      "Consider delegating video editing",
      "Block focus time for ACME project",
      "Start conference prep in parallel"
    ]
  },
  "energy_optimization": {
    "deep_work_slots": [
      "Mon-Fri 9:00-11:00 AM",
      "Tue-Thu 2:00-4:00 PM"
    ],
    "admin_slots": [
      "Daily 11:30 AM-12:00 PM",
      "Friday 3:00-5:00 PM"
    ],
    "creative_slots": [
      "Wed-Fri 9:00-11:00 AM"
    ]
  }
}
```

### Integration with Other Agents

```javascript
// Receive data from braindump processor
const projectData = await getBraindumpOutput();

// Generate timeline
const timeline = await generateTimeline(projectData, userPreferences);

// Send to progress tracker
await sendToProgressTracker(timeline);

// Export to calendar
await exportToCalendar(timeline.daily_schedule);

// Create visual dashboard
await renderDashboard(timeline.html_output);
```

### Adaptive Replanning

When progress tracker reports delays:
```javascript
function adaptTimeline(originalTimeline, progressUpdate) {
  // Identify delayed tasks
  const delayedTasks = progressUpdate.delayed_tasks;
  
  // Recalculate dependent task dates
  const updatedDates = recalculateDependencies(delayedTasks);
  
  // Rebalance workload
  const rebalancedSchedule = redistributeTasks(updatedDates);
  
  // Generate new visualization
  return regenerateGantt(rebalancedSchedule);
}
```

### User Commands

```bash
# Generate initial timeline
claude --agent timeline-generator --input processed-data.json

# Regenerate with constraints
claude --agent timeline-generator --input processed-data.json --no-weekends --max-hours 5

# Update existing timeline
claude --agent timeline-generator --update existing-timeline.json --progress today.json

# Export to different formats
claude --agent timeline-generator --export ical --output calendar.ics
claude --agent timeline-generator --export html --output dashboard.html
```

### Success Metrics

- Tasks completed on schedule: >70%
- Daily hour targets met: >80%
- Stress level reduced: 40% decrease
- Project visibility improved: 100%
- Planning time saved: 75% reduction