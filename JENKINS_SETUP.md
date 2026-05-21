# Jenkins Pipeline Setup Guide

This guide explains how to configure and run the Jenkins pipeline for the Financial Health Calculator project.

## Prerequisites

- Jenkins server running (version 2.350+)
- Docker plugin installed
- GitHub plugin installed
- Pipeline plugin installed
- Email extension plugin installed
- Git installed on Jenkins server

## Jenkins Configuration

### 1. Install Required Plugins

In Jenkins, go to **Manage Jenkins > Manage Plugins** and install:

```
- Pipeline
- Git
- GitHub
- Docker
- Docker Pipeline
- Email Extension Plugin
- HTML Publisher Plugin
- Cobertura Plugin
```

### 2. Configure System Email

1. Go to **Manage Jenkins > Configure System**
2. Scroll to **Extended E-mail Notification**
3. Set up SMTP server:
   - SMTP Server: `smtp.gmail.com`
   - SMTP Port: `587`
   - Use TLS: `true`
   - Default user name: `your-email@gmail.com`
   - Default user password: `your-app-password`

### 3. Create Credentials

Go to **Manage Jenkins > Manage Credentials > System > Global credentials**

Create these credentials:

#### a. Docker Registry Credentials
- Type: `Username with password`
- Username: `your-docker-username`
- Password: `your-docker-password`
- ID: `docker-registry-credentials`

#### b. Recipient Email
- Type: `Secret text`
- Secret: `your-email@gmail.com`
- ID: `recipient-email`

#### c. Sender Email
- Type: `Secret text`
- Secret: `noreply@your-domain.com`
- ID: `sender-email`

#### d. Sender Password
- Type: `Secret text`
- Secret: `your-email-password`
- ID: `sender-password`

### 4. Create Pipeline Job

1. Go to **New Item**
2. Enter job name: `Financial-Health-Calculator`
3. Select **Pipeline**
4. Click **OK**

### 5. Configure Pipeline Job

In the job configuration page:

#### a. General
- Check: **GitHub project**
- Project URL: `https://github.com/fabioagc/financial-helth-calculator`

#### b. Pipeline
- Definition: **Pipeline script from SCM**
- SCM: **Git**
- Repository URL: `https://github.com/fabioagc/financial-helth-calculator.git`
- Credentials: Select your GitHub credentials
- Branch Specifier: `*/main` or `*/claude/dockerfile-jenkins-pipeline-sXis4`
- Script Path: `Jenkinsfile`

#### c. Build Triggers
- Check: **GitHub hook trigger for GITScm polling**
- Or check: **Poll SCM** with schedule: `H/15 * * * *` (every 15 minutes)

#### d. Advanced Project Options
- Check: **Use timestamper**
- Timeout: `1 hour`

### 6. GitHub Webhook Setup (Optional)

To trigger builds automatically on push:

1. Go to your GitHub repository
2. Settings > Webhooks > Add webhook
3. Payload URL: `http://your-jenkins-server:8080/github-webhook/`
4. Content type: `application/json`
5. Events: `Just the push event`
6. Check: **Active**

## Pipeline Stages Explained

### Stage 1: Checkout
- Clones the repository
- Displays branch and build information

### Stage 2: Setup
- Creates artifact and report directories
- Displays environment information

### Stage 3: Install Dependencies
- Creates Python virtual environment
- Installs Python packages from requirements.txt
- Installs pytest and plugins
- Installs Node.js packages

### Stage 4: Test Backend
- Runs pytest with coverage
- Generates JUnit XML report
- Generates coverage report
- Generates HTML coverage report

### Stage 5: Test Frontend
- Runs npm build for React application
- Validates TypeScript compilation

### Stage 6: Build Application
- Builds Docker image with version tag
- Builds Docker image with latest tag
- Creates compressed package of application
- Displays image size information

### Stage 7: Archive Artifacts
- Copies test reports to artifacts directory
- Lists all created artifacts

### Stage 8: Send Notification
- Sends success notification email with build details
- Includes build URL and status

## Post-Build Actions

### On Success
- Archives artifacts (reports, test results, packages)
- Publishes JUnit test results
- Publishes HTML coverage report

### On Failure
- Sends failure notification email
- Archives available artifacts

### Always
- Cleans up Docker resources

## Environment Variables

The pipeline uses these environment variables:

```groovy
DOCKER_REGISTRY          # Docker Hub credentials
DOCKER_IMAGE            # Image name: financial-health-calculator
DOCKER_HUB_REPO        # Docker Hub repo: fabioagc/financial-health-calculator
RECIPIENT_EMAIL         # Email for notifications
SMTP_SERVER            # SMTP server (default: smtp.gmail.com)
SMTP_PORT              # SMTP port (default: 587)
SENDER_EMAIL           # Sender email address
SENDER_PASSWORD        # Sender email password
ARTIFACTS_DIR          # Artifact directory: artifacts
REPORTS_DIR            # Report directory: reports
```

## Running the Pipeline

### Manual Trigger
1. Go to the job
2. Click **Build Now**
3. Monitor progress in **Console Output**

### Automatic Trigger
- Push code to repository
- Jenkins automatically triggers build via webhook

### View Results
1. Go to build number
2. Click **Console Output** to see logs
3. Check **Test Result** for JUnit report
4. Check **Coverage Report** for code coverage

## Troubleshooting

### Build Fails on Checkout
- Verify GitHub URL is correct
- Check GitHub credentials
- Verify branch name exists

### Tests Fail
```bash
# Run tests locally to debug
cd server
python -m pytest tests/ -v
```

### Docker Build Fails
```bash
# Check Docker daemon
docker ps

# Verify Dockerfile is valid
docker build -t test . --no-cache
```

### Email Not Sent
- Verify SMTP configuration
- Check email credentials
- Verify recipient email in environment variables
- Check Jenkins logs: **Manage Jenkins > System Log**

### Artifact Not Archived
- Verify artifact path in Jenkinsfile matches created path
- Check disk space on Jenkins server
- Review build logs for errors

## Security Best Practices

1. **Don't hardcode credentials** - Always use Jenkins Credentials
2. **Use HTTPS** - Configure Jenkins with SSL
3. **Restrict job permissions** - Use role-based access control
4. **Keep credentials secret** - Never log credentials
5. **Use environment variables** - Don't put secrets in Jenkinsfile
6. **Rotate tokens** - Regularly update Docker Hub and GitHub tokens

## Performance Optimization

### Docker Layer Caching
The Dockerfile uses multi-stage builds to optimize caching:
- Frontend build layers cached
- Backend dependencies cached separately
- Small final image size

### Pipeline Optimization
- Run independent stages in parallel when possible
- Cache Maven/npm dependencies
- Reuse Docker images

## Monitoring and Alerts

### Jenkins Metrics
- Monitor build duration trends
- Track failure rates
- Monitor disk usage

### Notification Enhancements
Consider adding:
- Slack notifications
- Microsoft Teams notifications
- PagerDuty alerts
- Custom webhooks

## Advanced Configuration

### Pipeline Parameters
Add build parameters in job configuration:

```groovy
pipeline {
    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'])
        string(name: 'VERSION', defaultValue: 'latest')
    }
}
```

### Parallel Stages
```groovy
parallel {
    stage('Test Backend') { ... }
    stage('Test Frontend') { ... }
}
```

### Conditional Execution
```groovy
when {
    branch 'main'
}
```

## References

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Jenkins Pipeline Syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [Docker Plugin](https://plugins.jenkins.io/docker-plugin/)
- [Email Extension Plugin](https://plugins.jenkins.io/email-ext/)

## Support

For issues or questions:

1. Check Jenkins logs: **Manage Jenkins > System Log**
2. Review build console output
3. Verify all credentials are configured
4. Consult Jenkins documentation

