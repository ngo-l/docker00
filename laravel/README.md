# Laravel Docker Stack

This Docker Compose setup provides a complete Laravel development environment with:
- **Nginx** web server
- **PHP 8.2** with FPM and Laravel extensions
- **MySQL 8.0** database

## Directory Structure

```
laravel/
├── docker-compose.yml
├── nginx/
│   ├── nginx.conf
│   ├── sites-available/
│   │   └── laravel.conf
│   └── ssl/              # Place SSL certificates here
├── php/
│   └── Dockerfile
├── laravel-app/          # Place your Laravel project here
└── mysql/
    └── data/             # MySQL data persistence
```

## Quick Start

1. **Place your Laravel project** in the `laravel-app/` directory

2. **Build and start the containers:**
   ```bash
   docker-compose up -d --build
   ```

3. **Access your application:**
   - HTTP: http://localhost
   - MySQL: localhost:3306

## Configuration

### Database Credentials
Default MySQL credentials (change in `docker-compose.yml` for production):
- Database: `laravel_db`
- User: `laravel_user`
- Password: `laravel_password`
- Root Password: `rootpassword`

### SSL Configuration
To enable HTTPS:
1. Place your SSL certificates in `nginx/ssl/`:
   - `cert.pem` (certificate)
   - `key.pem` (private key)
2. Uncomment the HTTPS server block in `nginx/sites-available/laravel.conf`
3. Restart Nginx: `docker-compose restart nginx`

### Laravel Environment
Make sure your Laravel `.env` file includes:
```env
DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=laravel_db
DB_USERNAME=laravel_user
DB_PASSWORD=laravel_password
```

## Commands

- **Start containers:** `docker-compose up -d`
- **Stop containers:** `docker-compose down`
- **View logs:** `docker-compose logs -f`
- **Rebuild PHP container:** `docker-compose build php`
- **Access PHP container:** `docker-compose exec php sh`
- **Access MySQL:** `docker-compose exec mysql mysql -u laravel_user -p`

