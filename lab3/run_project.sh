#!/bin/bash

echo "=================================================="
echo "  STARTING LAB 3 PROJECT - WEB SERVLET AND JSP    "
echo "=================================================="
echo

# 1. Check if Java is installed
if ! command -v java &> /dev/null; then
    echo "[ERROR] Java is not installed. Please install JDK first."
    exit 1
fi

# 2. Check if maven is pre-installed, otherwise download it
if command -v mvn &> /dev/null; then
    echo "[OK] Found pre-installed Maven."
    MVN_CMD="mvn"
else
    if [ ! -d "maven/apache-maven-3.9.9" ]; then
        echo "[*] Downloading Apache Maven 3.9.9..."
        curl -L -o maven.zip "https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip"
        if [ $? -ne 0 ]; then
            echo "[ERROR] Failed to download Maven."
            exit 1
        fi
        echo "[*] Extracting Maven..."
        mkdir -p maven
        tar -xf maven.zip -C maven
        if [ $? -ne 0 ]; then
            echo "[ERROR] Failed to extract Maven."
            exit 1
        fi
        rm maven.zip
        echo "[OK] Maven download and extraction completed!"
    fi
    MVN_CMD="maven/apache-maven-3.9.9/bin/mvn"
fi

# 3. Check and Install MySQL Server & Client if missing
if ! command -v mysql &> /dev/null; then
    echo "[*] MySQL is not installed in this container. Installing MySQL Server & Client..."
    sudo apt-get update && sudo apt-get install -y mysql-server
    if [ $? -ne 0 ]; then
        echo "[*] Failed to install mysql-server. Trying mariadb-server..."
        sudo apt-get install -y mariadb-server
    fi
fi

# 4. Start MySQL Service
echo "[*] Starting MySQL service..."
sudo service mysql start

# 5. Configure MySQL root user to use password 'Vietnam@123'
echo "[*] Configuring MySQL root user password..."
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'Vietnam@123'; FLUSH PRIVILEGES;" 2>/dev/null
if [ $? -ne 0 ]; then
    # Fallback for newer MySQL or MariaDB versions
    sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'Vietnam@123'; FLUSH PRIVILEGES;" 2>/dev/null
fi

DB_PASSWORD="Vietnam@123"

# 6. Import Databases using sudo (bypasses Unix socket permission issues)
echo "[*] Importing 'northwind' database..."
sudo mysql < my_sql_northwind.sql
if [ $? -ne 0 ]; then
    echo "[*] Failed using local socket. Trying TCP connection..."
    mysql -h 127.0.0.1 -u root -p"${DB_PASSWORD}" < my_sql_northwind.sql
    if [ $? -ne 0 ]; then
        echo "[ERROR] Database import failed."
        exit 1
    fi
fi

echo "[*] Importing 'school' database..."
sudo mysql < taouser_mysql.sql
if [ $? -ne 0 ]; then
    mysql -h 127.0.0.1 -u root -p"${DB_PASSWORD}" < taouser_mysql.sql
fi
echo "[OK] Databases imported successfully!"

# 7. Update password in Java files
echo "[*] Updating database password in DBContext files..."
sed -i "s/private final String PASSWORD = \".*\";/private final String PASSWORD = \"$DB_PASSWORD\";/g" src/main/java/context/DBContext.java
sed -i "s/private final String PASSWORD = \".*\";/private final String PASSWORD = \"$DB_PASSWORD\";/g" src/main/java/context/DBContext1.java

# 8. Run project via jetty:run
echo
echo "=================================================="
echo "  Running project at: http://localhost:8080        "
echo "=================================================="
echo
$MVN_CMD jetty:run