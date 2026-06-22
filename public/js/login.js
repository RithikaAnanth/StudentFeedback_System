document.getElementById('loginForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    
    const userType = document.getElementById('userType').value;
    const username = document.getElementById('username').value;
    const password = document.getElementById('password').value;

    try {
        const response = await fetch('/api/login', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ userType, username, password })
        });

        const data = await response.json();

        if (response.ok) {
            // Store user data in localStorage
            localStorage.setItem('user', JSON.stringify(data.user));
            localStorage.setItem('userType', userType);
            
            // Redirect based on user type
            switch(userType) {
                case 'admin':
                    window.location.href = '/admin.html';
                    break;
                case 'student':
                    window.location.href = '/student.html';
                    break;
                case 'instructor':
                    window.location.href = '/instructor.html';
                    break;
            }
        } else {
            alert(data.error || 'Login failed');
        }
    } catch (error) {
        console.error('Error:', error);
        alert('An error occurred during login');
    }
}); 