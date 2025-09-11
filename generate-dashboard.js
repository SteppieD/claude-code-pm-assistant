#!/usr/bin/env node

/**
 * Dynamic Dashboard Generator
 * Converts processed braindump JSON into interactive HTML dashboard
 */

const fs = require('fs');
const path = require('path');

function loadProjectData() {
  const dataFile = path.join(__dirname, 'data', 'latest-projects.json');
  
  if (!fs.existsSync(dataFile)) {
    console.error('❌ No project data found. Run daily-review.sh first.');
    process.exit(1);
  }
  
  try {
    return JSON.parse(fs.readFileSync(dataFile, 'utf8'));
  } catch (error) {
    console.error('❌ Invalid JSON data:', error.message);
    process.exit(1);
  }
}

function calculateStats(data) {
  const projects = data.projects || [];
  const tasks = data.standalone_tasks || [];
  const allTasks = [
    ...projects.flatMap(p => p.tasks || []),
    ...tasks
  ];
  
  const urgentTasks = allTasks.filter(t => 
    t.priority === 'critical' || t.priority === 'high'
  ).length;
  
  const dueSoon = allTasks.filter(t => {
    if (!t.deadline) return false;
    const deadline = new Date(t.deadline);
    const weekFromNow = new Date();
    weekFromNow.setDate(weekFromNow.getDate() + 7);
    return deadline <= weekFromNow;
  }).length;
  
  const totalHours = allTasks.reduce((sum, t) => sum + (t.estimated_hours || 0), 0);
  const completedTasks = allTasks.filter(t => t.status === 'completed').length;
  const onTrackPercent = allTasks.length > 0 ? 
    Math.round((completedTasks / allTasks.length) * 100) : 0;
  
  return {
    totalProjects: projects.length,
    totalTasks: allTasks.length,
    urgentTasks,
    dueSoon,
    totalHours,
    onTrackPercent
  };
}

function prioritizeTasksForToday(data) {
  const projects = data.projects || [];
  const tasks = data.standalone_tasks || [];
  const allTasks = [
    ...projects.flatMap(p => (p.tasks || []).map(t => ({...t, project: p.name, category: p.category}))),
    ...tasks.map(t => ({...t, project: null}))
  ];
  
  // Sort by priority and deadline
  const priorityOrder = { critical: 4, high: 3, medium: 2, low: 1 };
  
  return allTasks
    .filter(t => t.status !== 'completed')
    .sort((a, b) => {
      const aPriority = priorityOrder[a.priority] || 1;
      const bPriority = priorityOrder[b.priority] || 1;
      
      if (aPriority !== bPriority) return bPriority - aPriority;
      
      // If same priority, sort by deadline
      if (a.deadline && b.deadline) {
        return new Date(a.deadline) - new Date(b.deadline);
      }
      if (a.deadline) return -1;
      if (b.deadline) return 1;
      
      return 0;
    })
    .slice(0, 8); // Top 8 tasks for today
}

function generateGanttData(data) {
  const projects = data.projects || [];
  const tasks = data.standalone_tasks || [];
  
  let ganttSections = [];
  
  // Critical tasks first
  const criticalTasks = [
    ...projects.flatMap(p => (p.tasks || []).filter(t => t.priority === 'critical').map(t => ({...t, project: p.name}))),
    ...tasks.filter(t => t.priority === 'critical')
  ];
  
  if (criticalTasks.length > 0) {
    ganttSections.push({
      name: '🚨 Critical',
      tasks: criticalTasks.slice(0, 5)
    });
  }
  
  // Client work
  const clientWork = projects.filter(p => p.category === 'client_work').slice(0, 3);
  if (clientWork.length > 0) {
    ganttSections.push({
      name: '💼 Client Work',
      tasks: clientWork.flatMap(p => (p.tasks || []).slice(0, 2).map(t => ({...t, project: p.name})))
    });
  }
  
  // Content creation
  const contentWork = projects.filter(p => p.category === 'content_creation').slice(0, 2);
  if (contentWork.length > 0) {
    ganttSections.push({
      name: '📚 Content',
      tasks: contentWork.flatMap(p => (p.tasks || []).slice(0, 2).map(t => ({...t, project: p.name})))
    });
  }
  
  return ganttSections;
}

function formatDate(dateStr) {
  if (!dateStr) return 'No deadline';
  const date = new Date(dateStr);
  const today = new Date();
  const diffDays = Math.ceil((date - today) / (1000 * 60 * 60 * 24));
  
  if (diffDays === 0) return 'Today';
  if (diffDays === 1) return 'Tomorrow';
  if (diffDays === -1) return 'Yesterday';
  if (diffDays < 0) return `${Math.abs(diffDays)} days overdue`;
  if (diffDays <= 7) return `${diffDays} days`;
  
  return date.toLocaleDateString();
}

function getCategoryIcon(category) {
  const icons = {
    client_work: '💼',
    personal: '🏠',
    content_creation: '📝',
    learning: '📚',
    maintenance: '🔧',
    creative: '🎨'
  };
  return icons[category] || '📋';
}

function getPriorityClass(priority) {
  const classes = {
    critical: 'urgent',
    high: 'high',
    medium: 'medium',
    low: 'low'
  };
  return classes[priority] || 'medium';
}

function generateHTML(data) {
  const stats = calculateStats(data);
  const todaysTasks = prioritizeTasksForToday(data);
  const ganttSections = generateGanttData(data);
  const timestamp = new Date().toLocaleString();
  const extractionDate = data.extraction_timestamp ? 
    new Date(data.extraction_timestamp).toLocaleString() : 
    'Unknown';
  
  // Generate Gantt chart text
  const ganttText = ganttSections.map(section => {
    const sectionTasks = section.tasks.slice(0, 4).map((task, i) => {
      const startDate = task.deadline ? 
        new Date(new Date(task.deadline).getTime() - (task.estimated_hours || 2) * 60 * 60 * 1000).toISOString().split('T')[0] :
        new Date().toISOString().split('T')[0];
      const duration = `${task.estimated_hours || 1}h`;
      
      return `    ${task.name || 'Untitled'} :${task.priority === 'critical' ? 'crit, ' : ''}${startDate}, ${duration}`;
    }).join('\n');
    
    return `    section ${section.name}\n${sectionTasks}`;
  }).join('\n\n');
  
  // Generate task HTML
  const tasksHTML = todaysTasks.map((task, i) => `
            <div class="task ${getPriorityClass(task.priority)}">
                <input type="checkbox" id="task${i + 1}" ${task.status === 'completed' ? 'checked' : ''}>
                <div class="task-content">
                    <div class="task-title">${task.name || 'Untitled Task'}</div>
                    <div class="task-meta">
                        ${getCategoryIcon(task.category)} ${task.category?.replace('_', ' ') || 'Uncategorized'} • 
                        ${formatDate(task.deadline)}
                        ${task.project ? ` • ${task.project}` : ''}
                    </div>
                </div>
                <span class="task-time">${task.estimated_hours ? `${task.estimated_hours}h` : '1h'}</span>
            </div>`).join('');

  return `<!DOCTYPE html>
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
        
        .task.high {
            border-left-color: #ed8936;
            background: #fffaf0;
        }
        
        .task.medium {
            border-left-color: #38b2ac;
            background: #f0fdfa;
        }
        
        .task.low {
            border-left-color: #48bb78;
            background: #f0fff4;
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

        .extraction-info {
            background: #e6fffa;
            border: 1px solid #38b2ac;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 20px;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>📊 Project Management Dashboard</h1>
        <p class="subtitle">Transform chaos into clarity with Claude Code</p>
        
        <div class="extraction-info">
            <strong>📅 Data processed:</strong> ${extractionDate} | 
            <strong>🎯 Total estimated work:</strong> ${stats.totalHours} hours
            ${data.emotional_context?.overall_stress ? ` | <strong>😰 Stress level:</strong> ${data.emotional_context.overall_stress}` : ''}
        </div>
        
        <div class="stats">
            <div class="stat-card">
                <div class="stat-number">${stats.totalProjects}</div>
                <div class="stat-label">Active Projects</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">${stats.dueSoon}</div>
                <div class="stat-label">Due This Week</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">${stats.urgentTasks}</div>
                <div class="stat-label">Urgent Tasks</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">${stats.onTrackPercent}%</div>
                <div class="stat-label">On Track</div>
            </div>
        </div>
        
        <div class="section">
            <h2 class="section-title">🔥 Today's Priority Tasks</h2>
            ${tasksHTML || '<p style="color: #718096; padding: 20px;">No tasks found. Try running daily-review.sh with your braindump!</p>'}
        </div>
        
        <div class="section">
            <h2 class="section-title">📅 Project Timeline</h2>
            <div class="gantt-container">
                <pre style="font-family: monospace; color: #4a5568; font-size: 0.85em;">
gantt
    title Your Project Timeline
    dateFormat YYYY-MM-DD
    
${ganttText || '    section 📝 No Data\n    Run daily review :2025-01-01, 1d'}
                </pre>
            </div>
        </div>
        
        <div class="section">
            <h2 class="section-title">📈 Progress Overview</h2>
            <div class="progress-bar">
                <div class="progress-fill" style="width: ${stats.onTrackPercent}%">
                    ${stats.onTrackPercent}% Complete (${stats.totalTasks - stats.urgentTasks} of ${stats.totalTasks} tasks)
                </div>
            </div>
        </div>
        
        <div class="footer">
            <p>Generated with Claude Code PM Assistant | 
            <a href="https://github.com/SteppieD/claude-code-pm-assistant" style="color: #667eea;">GitHub</a> | 
            Last updated: ${timestamp}</p>
        </div>
    </div>
    
    <script>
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
            const percentage = total > 0 ? Math.round((completed / total) * 100) : 0;
            
            const progressFill = document.querySelector('.progress-fill');
            if (progressFill) {
                progressFill.style.width = percentage + '%';
                progressFill.textContent = \`\${percentage}% Complete (\${completed} of \${total} tasks)\`;
            }
        }
        
        // Initialize completed tasks
        document.querySelectorAll('.task input[type="checkbox"]:checked').forEach(checkbox => {
            checkbox.closest('.task').classList.add('completed');
        });
        
        updateProgress();
    </script>
</body>
</html>`;
}

// Main execution
function main() {
  console.log('🚀 Generating dynamic dashboard...');
  
  const data = loadProjectData();
  const html = generateHTML(data);
  
  const outputFile = path.join(__dirname, 'templates', 'dashboard.html');
  fs.writeFileSync(outputFile, html);
  
  console.log('✅ Dashboard generated successfully!');
  console.log(`📊 Found ${data.projects?.length || 0} projects and ${data.standalone_tasks?.length || 0} standalone tasks`);
  console.log(`📁 Saved to: ${outputFile}`);
}

if (require.main === module) {
  main();
}

module.exports = { generateHTML, loadProjectData, calculateStats };