# Car Management System - Setup Guide for Testing

Hey! Thanks for testing my Spring Boot application. This guide will walk you through everything you need to do to get it running on your computer.

## What This Application Does

This is a car management system where:
- **Regular users** can add and view their own cars
- **Admin users** can see all cars from everyone
- There's a REST API endpoint that returns all cars as JSON
- The UI is built with Bootstrap and has form validation

## Step 1: Install Required Software (One-Time Setup)

You need to install 3 things. Don't worry, it's straightforward!

### A) Install Java 17

**Why?** Spring Boot runs on Java.

**How to install:**

**Windows:**
1. Go to https://adoptium.net/temurin/releases/
2. Download "Windows x64 JDK" (the .msi installer)
3. Run the installer
4. **IMPORTANT:** Check the box that says "Add to PATH" during installation
5. Open Command Prompt and type: `java -version`
6. You should see something like "openjdk version 17..."

**Mac:**
```bash
brew install openjdk@17
```

**Linux:**
```bash
sudo apt update
sudo apt install openjdk-17-jdk
```

### B) Install Maven

**Why?** Maven builds and runs the Spring Boot application.

**How to install:**

**Windows:**
1. Go to https://maven.apache.org/download.cgi
2. Download "Binary zip archive" (apache-maven-3.x.x-bin.zip)
3. Extract to `C:\Program Files\Maven`
4. Add to PATH:
   - Search "Environment Variables" in Windows
   - Click "Environment Variables"
   - Under "System Variables", find "Path"
   - Click "Edit" → "New"
   - Add: `C:\Program Files\Maven\bin`
   - Click OK on all windows
5. **Restart Command Prompt**
6. Type: `mvn -version`
7. You should see Maven version info

**Mac:**
```bash
brew install maven
```

**Linux:**
```bash
sudo apt update
sudo apt install maven
```

### C) Install Docker Desktop

**Why?** We use Docker to run MySQL database easily without installing MySQL directly.

**How to install:**

1. Go to https://www.docker.com/products/docker-desktop/
2. Download for your operating system
3. Install and start Docker Desktop
4. Wait for it to say "Docker is running"
5. In terminal/command prompt, type: `docker --version`
6. You should see "Docker version..."

**Important:** Make sure Docker Desktop is running (you'll see the whale icon in your taskbar/menu bar)

## Step 2: Get the Project

If I sent you a zip file:
1. Extract the zip file to a folder (e.g., `C:\Projects\car-management-system`)
2. Open Command Prompt or Terminal
3. Navigate to that folder: `cd C:\Projects\car-management-system`

If I gave you a GitHub link:
```bash
git clone <github-url>
cd car-management-system
```

## Step 3: Start the Database

Open your terminal in the project folder and run:

```bash
docker-compose up -d
```

**What this does:** Starts a MySQL database in a Docker container.

**Verify it's running:**
```bash
docker ps
```

You should see a container named `car-management-mysql` with status "Up".

**Troubleshooting:**
- If you get "port 3306 already in use", you have MySQL running locally. Stop it first.
- If Docker Desktop isn't running, start it and wait a minute, then try again.

## Step 4: Build and Run the Application

Still in the project folder, run:

```bash
mvn clean install
```

**What this does:** Downloads all dependencies and compiles the code. First time takes 2-5 minutes.

**Then start the application:**
```bash
mvn spring-boot:run
```

**What you should see:**
- Lots of text scrolling
- Eventually: `Started CarManagementApplication in X seconds`
- Last line should say something like "Tomcat started on port(s): 8080"

**Keep this terminal window open!** The application is running here.

## Step 5: Test the Application

Open your web browser and go to:
```
http://localhost:8080
```

You should see a login page!

### Test Scenario 1: Data Entry User (Regular User)

**Login:**
- Username: `data`
- Password: `1234`
- Click LOGIN

**You should see:**
- A form titled "CAR DETAILS FORM"
- A table below titled "MY CARS" (empty at first)

**Add some cars:**

1. **First car:**
   - Vehicle: `Honda`
   - Model: `Vezel`
   - Year: `2014`
   - Click SUBMIT

2. **Second car:**
   - Vehicle: `Subaru`
   - Model: `XV`
   - Year: `2016`
   - Click SUBMIT

3. **Third car:**
   - Vehicle: `Toyota`
   - Model: `Corolla`
   - Year: `2020`
   - Click SUBMIT

**Verify:**
- ✅ You should see all 3 cars in the "MY CARS" table
- ✅ Each new car appears immediately after submitting
- ✅ The table shows: Vehicle, Model, and Year columns

**Test form validation:**
- Try submitting with empty fields → Should show error
- Try year `1899` → Should show error
- Try year `2027` → Should show error

**Logout:**
- Click the "LOGOUT" button in the top right

### Test Scenario 2: Admin User

**Login again:**
- Username: `admin`
- Password: `1234`
- Click LOGIN

**Add a car as admin:**
- Vehicle: `Mkokoteni`
- Model: `Dandora Hybrid`
- Year: `2021`
- Click SUBMIT

**Verify:**
- ✅ The table title should say "ALL CARS" (not "MY CARS")
- ✅ You should see ALL 4 cars (your 3 from before + this new one)
- ✅ There should be an extra column called "ENTERED BY"
- ✅ First 3 cars show "data" in the "Entered By" column
- ✅ Last car shows "admin" in the "Entered By" column

This proves that:
- Regular users see only their cars
- Admin users see everyone's cars
- Data isolation is working correctly!

**Logout** when done.

### Test Scenario 3: REST API Endpoint

While logged in (as either user), open a new browser tab and go to:
```
http://localhost:8080/vehicles/all
```

**You should see:**
- JSON array with all the cars
- Something like:
```json
[
  {
    "id": 1,
    "make": "Honda",
    "model": "Vezel",
    "year": 2014,
    "enteredBy": "data",
    "createdAt": "2024-02-09T..."
  },
  ...
]
```

**Alternative test (using curl):**
Open a new terminal and run:
```bash
curl http://localhost:8080/vehicles/all
```

**Note:** You need to be logged in first for this to work (Spring Security requirement).

## Step 6: Stop Everything When Done

**Stop the application:**
- Go to the terminal where it's running
- Press `Ctrl + C`

**Stop the database:**
```bash
docker-compose down
```

## Common Issues and Solutions

### Issue: "mvn: command not found"
**Solution:** Maven isn't installed or not in PATH. Go back to Step 1B.

### Issue: "Docker daemon is not running"
**Solution:** Start Docker Desktop application and wait for it to fully start.

### Issue: "Port 8080 already in use"
**Solution:** Something else is using port 8080. Either:
- Stop that application, OR
- Edit `src/main/resources/application.properties` and change `server.port=8080` to `server.port=8081`
- Then access at `http://localhost:8081`

### Issue: Application starts but can't connect to database
**Solution:**
1. Make sure Docker is running: `docker ps`
2. Restart MySQL: `docker-compose restart mysql`
3. Check MySQL logs: `docker-compose logs mysql`

### Issue: Page shows "Whitelabel Error Page"
**Solution:** This usually means the URL is wrong. Make sure you're at `http://localhost:8080` (or 8081 if you changed it).

## Quick Testing Checklist

Use this to verify everything works:

- [ ] Application starts without errors
- [ ] Login page loads at http://localhost:8080
- [ ] Can login as `data` user
- [ ] Can add cars as `data` user
- [ ] See only own cars in "MY CARS" table
- [ ] Form validation works (try empty fields, invalid year)
- [ ] Can logout
- [ ] Can login as `admin` user
- [ ] Can add cars as `admin` user
- [ ] See ALL cars in "ALL CARS" table
- [ ] "Entered By" column shows correct usernames
- [ ] REST endpoint returns JSON at /vehicles/all
- [ ] UI looks professional with Bootstrap styling

## Expected Final Result

When everything works, you should have:
- ✅ 3 cars entered by "data" user
- ✅ 1 car entered by "admin" user
- ✅ Data user sees only their 3 cars
- ✅ Admin user sees all 4 cars
- ✅ REST endpoint returns all 4 cars as JSON
- ✅ Nice-looking Bootstrap UI
- ✅ Form validation working

## Screenshots to Send Me

Please take screenshots of:
1. The login page
2. "MY CARS" view (logged in as `data`)
3. "ALL CARS" view (logged in as `admin`)
4. The REST endpoint JSON response

Send these to me along with any issues you encountered!

## Technical Details (For Your Reference)

**Technology Stack:**
- Backend: Spring Boot 3.2.2 with Spring Security
- Frontend: Thymeleaf templates + Bootstrap 5
- Database: MySQL 8.0 (in Docker)
- Build: Maven

**Architecture:**
- Layered architecture (Controller → Service → Repository → Entity)
- Role-based access control with Spring Security
- JPA for database operations

**Users:**
- `data` user has ROLE_USER
- `admin` user has ROLE_ADMIN and ROLE_USER

## Questions?

If you run into any issues:
1. Check the "Common Issues" section above
2. Look at the terminal output for error messages
3. Send me the error message and I'll help!

Thanks for testing! 🚀
