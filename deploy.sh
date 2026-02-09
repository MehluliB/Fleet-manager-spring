#!/bin/bash

# Car Management System - Deployment Script
# This script builds the application, changes ownership, and moves the JAR to /srv

echo "=========================================="
echo "Car Management System - Deployment Script"
echo "=========================================="
echo ""

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "Error: Maven is not installed. Please install Maven first."
    exit 1
fi

# Clean and build the application
echo "Step 1: Building the application..."
mvn clean package -DskipTests

# Check if build was successful
if [ $? -ne 0 ]; then
    echo "Error: Maven build failed!"
    exit 1
fi

echo "Build completed successfully!"
echo ""

# Find the JAR file
JAR_FILE=$(find target -name "*.jar" -not -name "*-sources.jar" -not -name "*-javadoc.jar" | head -n 1)

if [ -z "$JAR_FILE" ]; then
    echo "Error: No JAR file found in target directory!"
    exit 1
fi

echo "Found JAR file: $JAR_FILE"
echo ""

# Step 2: Change ownership to openlink user
echo "Step 2: Changing ownership to openlink user..."

if id "openlink" &>/dev/null; then
    sudo chown openlink:openlink "$JAR_FILE"
    echo "Ownership changed successfully!"
else
    echo "Warning: User 'openlink' does not exist on this system."
    echo "Skipping ownership change. You may need to create the user first:"
    echo "  sudo useradd -m openlink"
fi

echo ""

# Step 3: Move JAR to /srv folder
echo "Step 3: Moving JAR file to /srv folder..."

# Create /srv directory if it doesn't exist
if [ ! -d "/srv" ]; then
    echo "/srv directory does not exist. Creating it..."
    sudo mkdir -p /srv
fi

# Move the JAR file
sudo mv "$JAR_FILE" /srv/

if [ $? -eq 0 ]; then
    echo "JAR file moved to /srv successfully!"
    echo ""
    echo "=========================================="
    echo "Deployment completed successfully!"
    echo "=========================================="
    echo ""
    echo "JAR location: /srv/$(basename $JAR_FILE)"
    echo ""
    echo "To run the application:"
    echo "  cd /srv"
    echo "  java -jar $(basename $JAR_FILE)"
    echo ""
    echo "Or as a service user:"
    echo "  sudo -u openlink java -jar /srv/$(basename $JAR_FILE)"
else
    echo "Error: Failed to move JAR file to /srv!"
    exit 1
fi
