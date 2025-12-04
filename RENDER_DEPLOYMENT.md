# Render Deployment Guide

This guide will help you deploy the Ledgit application to Render.

## Prerequisites

1. A Render account (sign up at https://render.com)
2. Your Rails master key (found in `config/master.key` or set via `RAILS_MASTER_KEY` environment variable)
3. Git repository with your code pushed

## Deployment Steps

### 1. Create a PostgreSQL Database on Render

1. Go to your Render dashboard
2. Click "New +" → "PostgreSQL"
3. Configure:
   - **Name**: `ledgit-db` (or any name, but update `render.yaml` if different)
   - **Database**: `ledgit_production`
   - **User**: `ledgit_user` (or your preferred username)
   - **Plan**: Choose a plan (Starter is fine for initial deployment)
4. Note the connection details (host, username, password)

### 2. Deploy the Web Service

#### Option A: Using render.yaml (Recommended)

1. Push your code to GitHub/GitLab/Bitbucket
2. In Render dashboard, click "New +" → "Blueprint"
3. Connect your repository
4. Render will automatically detect `render.yaml` and create the services

#### Option B: Manual Setup

1. In Render dashboard, click "New +" → "Web Service"
2. Connect your Git repository
3. Configure the service:
   - **Name**: `ledgit`
   - **Environment**: `Ruby`
   - **Build Command**: `./bin/render-build`
   - **Start Command**: `bundle exec puma -C config/puma.rb`
   - **Plan**: Choose a plan

### 3. Set Environment Variables

In your Render web service settings, add these environment variables:

**Required:**
- `RAILS_ENV`: `production`
- `RAILS_MASTER_KEY`: Your Rails master key (from `config/master.key`)
- `RAILS_HOST`: Your Render app URL (e.g., `ledgit.onrender.com`)

**Database Variables (Auto-set if using render.yaml with database reference):**
- `DATABASE_HOST`: Your PostgreSQL host
- `DATABASE_USERNAME`: Your PostgreSQL username
- `DATABASE_PASSWORD`: Your PostgreSQL password

**Optional:**
- `RAILS_MAX_THREADS`: `5` (default)
- `RAILS_LOG_LEVEL`: `info` (default)
- `PORT`: `10000` (Render sets this automatically)

### 4. Multiple Databases Setup

This app uses multiple PostgreSQL databases:
- `ledgit_production` (primary)
- `ledgit_production_cache` (for caching)
- `ledgit_production_queue` (for background jobs)
- `ledgit_production_cable` (for Action Cable)

The `bin/render-release` script automatically creates these databases if they don't exist. If the script can't create them (e.g., psql not available), Rails will attempt to create them during `db:prepare`.

**Manual Database Creation (if needed):**

If you need to create the additional databases manually:

1. Connect to your PostgreSQL database using Render's database dashboard or a PostgreSQL client
2. Run these SQL commands:

```sql
CREATE DATABASE ledgit_production_cache;
CREATE DATABASE ledgit_production_queue;
CREATE DATABASE ledgit_production_cable;
```

### 5. First Deployment

1. After setting up the service, Render will automatically:
   - Run the build command (`./bin/render-build`)
   - Run the release command (`./bin/render-release`) which creates databases and runs migrations
   - Start the web service

2. Monitor the deployment logs to ensure:
   - Dependencies install successfully
   - TailwindCSS builds correctly
   - Assets precompile
   - Databases are created/migrated
   - Server starts without errors

### 6. Verify Deployment

1. Visit your Render app URL
2. Check that the application loads
3. Test user registration/login
4. Verify database connections are working

## Troubleshooting

### Database Connection Issues

- Verify all database environment variables are set correctly
- Check that the database user has permissions to create databases
- Ensure the database host is accessible from Render's network

### Build Failures

- Check that `RAILS_MASTER_KEY` is set correctly
- Verify Ruby version matches `.ruby-version` (3.4.4)
- Ensure all gems install successfully

### Asset Compilation Issues

- Check TailwindCSS build completes successfully
- Verify Node.js is available in the build environment (Render provides this)

### Migration Issues

- Check logs for specific migration errors
- Ensure all databases exist before migrations run
- Verify database user has CREATE DATABASE permissions

## Updating Your Deployment

After pushing changes to your repository:

1. Render automatically detects changes
2. Runs the build command
3. Runs the release command (migrations)
4. Deploys the new version

## Additional Configuration

### Custom Domain

1. In your Render service settings, go to "Custom Domains"
2. Add your domain
3. Update `RAILS_HOST` environment variable to match

### SSL/HTTPS

Render automatically provides SSL certificates for all services. No additional configuration needed.

### Background Jobs

If you need to run background jobs separately, you can create a separate service:

1. Create a new "Background Worker" service
2. Use the same repository
3. Set start command: `bundle exec rails solid_queue:start`
4. Link to the same database

## Support

For Render-specific issues, check:
- Render Documentation: https://render.com/docs
- Render Status: https://status.render.com

For application-specific issues, check the application logs in Render dashboard.

