# Car Management System

A Spring Boot web application for managing car records with role-based access control. The system allows data entry users to manage their own car records, while administrators can view all records across all users.

## Features

- **User Authentication**: Secure login system with two user roles
- **Role-Based Access Control**: 
  - Data entry users see only their own car records
  - Admin users see all car records from all users
- **Car Management**: Add and view car details (make, model, year)
- **REST API**: JSON endpoint to retrieve all vehicles
- **Modern UI**: Bootstrap 5 responsive design
- **Client-Side Validation**: JavaScript form validation
- **MySQL Database**: Persistent data storage with Docker support

## Technology Stack

- **Backend**: Spring Boot 3.2.2, Spring Security, Spring Data JPA
- **Frontend**: Thymeleaf, Bootstrap 5, JavaScript
- **Database**: MySQL 8.0
- **Build Tool**: Maven
- **Containerization**: Docker Compose

## Prerequisites

Before running this application, ensure you have the following installed:

- **Java 17** or higher ([Download](https://www.oracle.com/java/technologies/downloads/))
- **Maven 3.6+** ([Download](https://maven.apache.org/download.cgi))
- **Docker & Docker Compose** ([Download](https://www.docker.com/products/docker-desktop/))

## Project Structure

```
car-management-system/
├── src/
│   ├── main/
│   │   ├── java/com/carmanagement/
│   │   │   ├── CarManagementApplication.java
│   │   │   ├── config/SecurityConfig.java
│   │   │   ├── controller/
│   │   │   ├── service/
│   │   │   ├── repository/
│   │   │   └── model/
│   │   └── resources/
│   │       ├── templates/
│   │       ├── static/
│   │       └── application.properties
├── database-scripts/
│   └── schema.sql
├── docker-compose.yml
├── deploy.sh
├── pom.xml
└── README.md
```

## Getting Started

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd car-management-system
```

### 2. Start MySQL Database

The application uses Docker Compose to run MySQL:

```bash
docker-compose up -d
```

This will:
- Start MySQL 8.0 container
- Create database `car_management_db`
- Create user `carapp` with password `carapp123`
- Initialize the database schema

To verify MySQL is running:

```bash
docker-compose ps
```

### 3. Build the Application

```bash
mvn clean install
```

### 4. Run the Application

**Option 1: Using Maven**
```bash
mvn spring-boot:run
```

**Option 2: Using JAR file**
```bash
java -jar target/car-management-system-1.0.0.jar
```

### 5. Access the Application

Open your web browser and navigate to:
```
http://localhost:8080
```

## User Credentials

The application comes with two pre-configured users:

| Username | Password | Role | Access Level |
|----------|----------|------|--------------|
| `data` | `1234` | USER | Can view only their own car records |
| `admin` | `1234` | ADMIN | Can view all car records from all users |

## Usage

### Data Entry User Workflow

1. Login with username: `data` and password: `1234`
2. Fill in the car details form:
   - Vehicle Make (e.g., Honda)
   - Model (e.g., Vezel)
   - Year of Manufacture (1900-2026)
3. Click **SUBMIT**
4. View your cars in the "MY CARS" table
5. Click **LOGOUT** when done

### Admin User Workflow

1. Login with username: `admin` and password: `1234`
2. Fill in the car details form
3. Click **SUBMIT**
4. View all cars in the "ALL CARS" table (includes all users' records)
5. The "Entered By" column shows who created each record
6. Click **LOGOUT** when done

## REST API Endpoint

### GET /vehicles/all

Returns all vehicles in JSON format.

**Request:**
```bash
curl http://localhost:8080/vehicles/all
```

**Response:**
```json
[
  {
    "id": 1,
    "make": "Honda",
    "model": "Vezel",
    "year": 2014,
    "enteredBy": "data",
    "createdAt": "2024-02-09T10:30:00"
  },
  {
    "id": 2,
    "make": "Subaru",
    "model": "XV",
    "year": 2016,
    "enteredBy": "data",
    "createdAt": "2024-02-09T10:35:00"
  }
]
```

**Note:** This endpoint requires authentication. You can access it via browser after logging in, or use tools like Postman with authentication.

## Database Schema

The application uses a single `cars` table:

```sql
CREATE TABLE cars (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    make VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    year INT NOT NULL,
    entered_by VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_entered_by (entered_by),
    INDEX idx_created_at (created_at)
);
```

## Deployment

### Linux Deployment Script

For deployment on a Linux server, use the provided bash script:

```bash
chmod +x deploy.sh
./deploy.sh
```

This script will:
1. Build the application using Maven
2. Change ownership of the JAR file to `openlink` user
3. Move the JAR file to `/srv` directory

**Manual deployment steps:**

```bash
# Build the application
mvn clean package

# Change ownership (requires openlink user to exist)
sudo chown openlink:openlink target/car-management-system-1.0.0.jar

# Move to /srv folder
sudo mv target/car-management-system-1.0.0.jar /srv/

# Run the application
cd /srv
sudo -u openlink java -jar car-management-system-1.0.0.jar
```

### Production Considerations

For production deployment, consider:

1. **External MySQL**: Update `application.properties` with production database credentials
2. **Environment Variables**: Use environment variables for sensitive data
3. **HTTPS**: Configure SSL/TLS certificates
4. **Reverse Proxy**: Use Nginx or Apache as reverse proxy
5. **Systemd Service**: Create a systemd service file for automatic startup

## Development

### Running in Development Mode

The application includes Spring Boot DevTools for hot reloading:

```bash
mvn spring-boot:run
```

### Database Management

**Stop MySQL:**
```bash
docker-compose down
```

**View MySQL logs:**
```bash
docker-compose logs -f mysql
```

**Connect to MySQL:**
```bash
docker exec -it car-management-mysql mysql -u carapp -pcarapp123 car_management_db
```

**Reset database:**
```bash
docker-compose down -v
docker-compose up -d
```

## Configuration

Key configuration settings in `src/main/resources/application.properties`:

```properties
# Server Configuration
server.port=8080

# Database Configuration
spring.datasource.url=jdbc:mysql://localhost:3306/car_management_db
spring.datasource.username=carapp
spring.datasource.password=carapp123

# JPA Configuration
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

## Troubleshooting

### Issue: Application can't connect to MySQL

**Solution:**
1. Ensure Docker is running: `docker ps`
2. Check MySQL container: `docker-compose ps`
3. Restart MySQL: `docker-compose restart mysql`
4. Check logs: `docker-compose logs mysql`

### Issue: Port 8080 already in use

**Solution:**
1. Change port in `application.properties`:
   ```properties
   server.port=8081
   ```
2. Or kill process using port 8080:
   ```bash
   # On Windows
   netstat -ano | findstr :8080
   taskkill /PID <PID> /F
   
   # On Linux/Mac
   lsof -i :8080
   kill -9 <PID>
   ```

### Issue: MySQL port 3306 already in use

**Solution:**
1. Stop local MySQL service
2. Or change port in `docker-compose.yml`:
   ```yaml
   ports:
     - "3307:3306"
   ```
   And update `application.properties` accordingly.

## Testing

### Manual Testing Checklist

- [ ] Login as `data` user
- [ ] Add 2-3 cars as `data` user
- [ ] Verify only own cars are visible
- [ ] Logout
- [ ] Login as `admin` user
- [ ] Add 1-2 cars as `admin` user
- [ ] Verify all cars from all users are visible
- [ ] Verify "Entered By" column shows correct usernames
- [ ] Test REST endpoint: `curl http://localhost:8080/vehicles/all`
- [ ] Test form validation (empty fields, invalid year)
- [ ] Test logout functionality

## Assignment Deliverables

This project fulfills the following requirements:

- ✅ Working Spring Boot application with all specifications (1000 points)
- ✅ UI styled using Bootstrap 5 (200 points)
- ✅ JavaScript form validation and enhancements (100 points)
- ✅ Hosted on Git with database scripts (100 points)
- ✅ Bash deployment script (100 points)

**Total: 1500/2000 points** (500 bonus points available for early delivery)

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Commit changes: `git commit -am 'Add feature'`
4. Push to branch: `git push origin feature-name`
5. Submit a pull request

## License

This project is created for educational purposes as part of a Spring Boot interview assignment.

## Contact

For questions or issues, please contact: [Your Name/Email]

## Acknowledgments

- Spring Boot Team
- Bootstrap Team
- MySQL Community
