# ANIEI API

This is the backend API for the ANIEI project.

### > [Documentation](documentation/API.md)

### > [DB dictionary](documentation/DB.md)

## Setup Instructions

### Clone the Repository

```sh
git clone https://github.com/PureCilantro/apiANIEI.git
cd apiANIEI
```
### Install dependencies

```sh
npm install
```

### Start a mariaDB/mysql service
Create a database 'aniei' and a remote access user, set connection setting on .env
```dotenv
DB_HOST=localhost
DB_USER=remote
DB_PASS=remotePass
DB_NAME=aniei
DB_CONNLIMIT=10
PORT=3100
TOKEN=superDuperLong256bitSecretKeyKey #dev
```

### Create tables, indexes, audit tables and super dev users with the queries from [db.sql](https://github.com/PureCilantro/apiANIEI/blob/main/db.sql)
```sql
CREATE TABLE IF NOT EXISTS users (
  userID int NOT NULL AUTO_INCREMENT PRIMARY KEY,
  userKey text NOT NULL,
  name text NOT NULL,
  email text NOT NULL,
  password text NOT NULL,
  role TINYINT(1) NOT NULL,
  tempPW TINYINT(1) NOT NULL,
  lastLogin DATETIME,
  active TINYINT(1) NOT NULL,
);

...

INSERT INTO users (userID, userKey, name, email, password, role, tempPW,  lastLogin)
VALUES (1, 'babf93437afbfd627036fffe6f3ed7ea', 'PlatformAdmin', 'MasterAdmin', '$2b$12$F5Naa9gU9QRHabn3E4IJ.O5NyUFSqM.11vhMt2x2tu9BIBZq0yYSi', 0, 0, NULL);
INSERT INTO users (userID, userKey, name, email, password, role, tempPW,  lastLogin)
VALUES (2, '003f5b37fcd7a5408e4ca556011a835b', 'John Checker', 'email@example.com', '$2b$12$ikyBhbqBgZBPZcI8Ws1Dte.0C7jhZOAMIkyjHslyekHPnUrq4rmc2', 1, 1, NULL);
```

### Password for platform admin
> %UioGEZSHU/Nrb1>
### Password for user
> Pj)/nD5n]l`)p=t}
