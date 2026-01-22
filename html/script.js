// Clock In System UI Script
// Watermark: Soft1vy / Leah's Workshop

let currentScreen = 'login';
let playerName = '[Player Name]';

// Initialize when UI loads
window.addEventListener('load', function() {
    console.log('UI Loaded');
});

// Listen for NUI messages
window.addEventListener('message', function(event) {
    const data = event.data;
    console.log('NUI Message Received:', data);
    
    if (data.action === 'openUI') {
        console.log('Opening UI for player:', data.playerName);
        playerName = data.playerName;
        const greeting = data.greeting;
        
        // Show the UI body
        document.body.classList.add('show-ui');
        console.log('UI body shown');
        
        // Set player name
        document.getElementById('playerName').textContent = greeting + ' ' + playerName;
        document.getElementById('loginGreeting').textContent = greeting;
        document.getElementById('mainGreeting').textContent = greeting + ' ' + playerName + ', what do you want to do today?';
        
        // Show login screen
        showScreen('login');
        console.log('Login screen displayed');
    }
    
    if (data.action === 'closeUI') {
        closeUI();
    }
    
    if (data.action === 'showMainScreen') {
        showScreen('main');
    }
    
    if (data.action === 'showLoginAnimation') {
        showLoginAnimation();
    }
    
    if (data.action === 'showClockTime') {
        displayClockTime(data);
    }
    
    if (data.action === 'showError') {
        showError(data.message);
    }
    
    if (data.action === 'showScreen') {
        showScreen(data.screen);
    }
});

// Show specific screen
function showScreen(screenName) {
    // Hide all screens
    const screens = document.querySelectorAll('.screen');
    screens.forEach(screen => {
        screen.classList.remove('active');
    });
    
    // Show requested screen
    if (screenName === 'login') {
        document.getElementById('loginScreen').classList.add('active');
    } else if (screenName === 'main') {
        document.getElementById('mainScreen').classList.add('active');
    } else if (screenName === 'checktime') {
        document.getElementById('checkTimeScreen').classList.add('active');
    } else if (screenName === 'loading') {
        document.getElementById('loadingScreen').classList.add('active');
    }
    
    currentScreen = screenName;
}

// Handle login click
function handleLogin() {
    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            action: 'loginClick'
        })
    }).catch(e => console.log(e));
}

// Show login animation
function showLoginAnimation() {
    showScreen('loading');
    
    const messages = [
        'Authenticating credentials...',
        'Verifying access levels...',
        'Loading user profile...',
        'Synchronizing data...'
    ];
    
    let messageIndex = 0;
    const messageInterval = setInterval(() => {
        if (messageIndex < messages.length) {
            document.getElementById('loadingText').textContent = messages[messageIndex];
            messageIndex++;
        }
    }, 500);
    
    // After 2.5 seconds, show main screen
    setTimeout(() => {
        clearInterval(messageInterval);
        showScreen('main');
    }, 2500);
}

// Handle clock in
function handleClockIn() {
    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            action: 'clockIn'
        })
    }).catch(e => console.log(e));
}

// Handle clock out
function handleClockOut() {
    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            action: 'clockOut'
        })
    }).catch(e => console.log(e));
}

// Handle check time
function handleCheckTime() {
    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            action: 'checkTime'
        })
    }).catch(e => console.log(e));
}

// Display clock time data
function displayClockTime(data) {
    const totalHours = parseFloat(data.totalHours) || 0;
    const isClockedIn = data.isClockedIn || false;
    const clockHistory = data.clockHistory || [];
    
    document.getElementById('totalHours').textContent = totalHours.toFixed(2);
    
    const statusElement = document.getElementById('clockStatus');
    if (isClockedIn) {
        statusElement.textContent = 'Clocked In';
        statusElement.className = 'value status-clocked-in';
    } else {
        statusElement.textContent = 'Clocked Out';
        statusElement.className = 'value status-clocked-out';
    }
    
    // Display history
    const historyElement = document.getElementById('clockHistory');
    
    if (clockHistory.length === 0) {
        historyElement.innerHTML = '<p class="no-data">No clock in data available</p>';
    } else {
        let historyHTML = '';
        clockHistory.forEach((entry, index) => {
            const clockInTime = new Date(entry.clockInTime * 1000).toLocaleString();
            const clockOutTime = entry.clockOutTime ? new Date(entry.clockOutTime * 1000).toLocaleString() : 'Still clocked in';
            const hours = parseFloat(entry.hours).toFixed(2);
            
            historyHTML += `
                <div class="history-item">
                    <div class="time">Session ${index + 1}</div>
                    <div>In: ${clockInTime}</div>
                    <div>Out: ${clockOutTime}</div>
                    <div class="hours">Duration: ${hours} hours</div>
                </div>
            `;
        });
        historyElement.innerHTML = historyHTML;
    }
    
    showScreen('checktime');
}

// Handle go back
function handleGoBack() {
    showScreen('main');
}

// Handle logout
function handleLogout() {
    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            action: 'logout'
        })
    }).catch(e => console.log(e));
}

// Show error message
function showError(message) {
    document.getElementById('errorMessage').textContent = message;
    showScreen('error');
    
    // Auto go back after 3 seconds
    setTimeout(() => {
        showScreen('main');
    }, 3000);
}

// Close UI
function closeUI() {
    // Hide the UI body
    document.body.classList.remove('show-ui');
    
    // Reset to login screen
    showScreen('login');
    
    // Send message to client
    fetch(`https://${GetParentResourceName()}/closeUI`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    }).catch(e => console.log(e));
}

// Get parent resource name (FiveM function)
function GetParentResourceName() {
    return 'Leah_Clockin'; // Match your resource name
}

// Handle keyboard shortcuts
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        closeUI();
    }
});
