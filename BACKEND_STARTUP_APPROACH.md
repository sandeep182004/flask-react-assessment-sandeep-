# Backend Startup Approach Documentation

## (a) Approach

### Initial Exploration
1. **Project Structure Analysis**: Examined the codebase to understand:
   - Flask + React application architecture
   - Backend located in `src/apps/backend/`
   - Configuration files in `config/` directory
   - Presence of both `gunicorn_config.py` (Linux/Mac) and `start_backend.ps1` (Windows)

2. **Configuration Discovery**:
   - Found `Pipfile` indicating Python dependencies managed via pipenv
   - Discovered `development.yml` with MongoDB and Supabase configuration
   - Identified environment variable usage (`APP_ENV`)

3. **Startup Script Analysis**:
   - Reviewed `start_backend.ps1` - Windows-specific startup script
   - Examined `Makefile` which shows `run-engine-winx86` uses waitress
   - Noted that gunicorn is not Windows-compatible (hence waitress for Windows)

### Problem Solving
1. **Initial Attempts**:
   - Tried running the PowerShell script directly
   - Attempted `python -m waitress-serve` (incorrect syntax)
   - Discovered waitress must be invoked as `waitress-serve.exe` directly

2. **Solution Implementation**:
   - Set `APP_ENV=development` to use development configuration
   - Set `PYTHONPATH` to backend directory for proper module resolution
   - Used direct invocation: `waitress-serve.exe --listen 127.0.0.1:8080 server:app`
   - Started server in background for continuous operation

3. **Verification**:
   - Checked port 8080 listening status
   - Tested HTTP connectivity to `/swagger` endpoint
   - Confirmed server responding with status 200

---

## (b) Key Decisions

### 1. **Windows Compatibility - Waitress over Gunicorn**
   - **Decision**: Used Waitress WSGI server instead of Gunicorn
   - **Rationale**: 
     - Gunicorn doesn't support Windows natively (requires WSL or Linux-like environment)
     - Waitress is the recommended Windows-compatible alternative for Flask
     - The project already had `start_backend.ps1` script designed for Windows
     - Makefile includes `run-engine-winx86` specifically for Windows

### 2. **Direct Executable Invocation**
   - **Decision**: Used `waitress-serve.exe` directly instead of `python -m waitress-serve`
   - **Rationale**:
     - Waitress installs as a console script/executable in Windows
     - Direct invocation is more reliable and matches Windows conventions
     - Avoids Python module path resolution issues

### 3. **Environment Configuration**
   - **Decision**: Set `APP_ENV=development` explicitly
   - **Rationale**:
     - Ensures correct configuration file (`development.yml`) is loaded
     - Provides MongoDB connection string and Supabase credentials
     - Enables development-friendly features (bootstrap tasks, test user creation)

### 4. **PYTHONPATH Configuration**
   - **Decision**: Set `PYTHONPATH` to backend directory
   - **Rationale**:
     - Allows Python to resolve imports from `src/apps/backend/`
     - Necessary for `server:app` module resolution
     - Ensures all backend modules can be imported correctly

### 5. **Background Execution**
   - **Decision**: Started server in background process
   - **Rationale**:
     - Allows server to run continuously
     - Doesn't block terminal for other operations
     - Standard practice for long-running server processes

### 6. **Port and Binding**
   - **Decision**: Used `127.0.0.1:8080` (localhost only)
   - **Rationale**:
     - Matches configuration in `gunicorn_config.py` (port 8080)
     - Localhost binding is secure for development
     - Can be changed to `0.0.0.0` if network access needed

---

## (c) Trade-offs and Technical Debt

### Trade-offs

#### 1. **Temporal Server Warning - Accepted**
   - **Trade-off**: Started backend without Temporal server running
   - **Impact**: 
     - Backend logs a CRITICAL error about Temporal server unavailable
     - Some distributed workflow features may not work
     - Core API functionality remains operational
   - **Reasoning**: 
     - Temporal is optional for basic API functionality
     - Can be started separately if needed via `npm run serve:temporal`
     - Documented in getting-started.md as optional dependency

#### 2. **Development Configuration Only**
   - **Trade-off**: Using development configuration with hardcoded credentials
   - **Impact**:
     - MongoDB connection string exposed in `development.yml`
     - Supabase keys in configuration file
     - Not suitable for production deployment
   - **Reasoning**:
     - Appropriate for local development
     - Production should use environment variables via `custom-environment-variables.yml`
     - Follows standard development workflow

#### 3. **Manual Process (No Automation)**
   - **Trade-off**: Started server manually instead of using npm scripts
   - **Impact**:
     - Requires manual environment setup (APP_ENV, PYTHONPATH)
     - Doesn't leverage `npm run serve:backend` which uses Makefile
   - **Reasoning**:
     - Makefile requires Unix-like environment (WSL/Git Bash on Windows)
     - Direct PowerShell approach more reliable on native Windows
     - Could be improved with a better Windows-compatible script

#### 4. **No Process Management**
   - **Trade-off**: No process manager (PM2, Supervisor, etc.)
   - **Impact**:
     - Server won't auto-restart on crash
     - No easy way to stop/restart server
     - Process runs in background without visibility
   - **Reasoning**:
     - Simple development setup
     - Production deployments should use proper process managers
     - Can be enhanced with PM2 or Windows Service

### Technical Debt

#### 1. **Inconsistent Startup Methods**
   - **Issue**: Multiple ways to start backend (Makefile, PowerShell script, direct command)
   - **Debt**: 
     - Confusion about which method to use
     - `start_backend.ps1` exists but uses incorrect command syntax
     - Makefile doesn't work natively on Windows
   - **Recommendation**: 
     - Fix `start_backend.ps1` to use correct waitress invocation
     - Create unified startup script that works cross-platform
     - Document recommended approach in README

#### 2. **Missing Error Handling in Scripts**
   - **Issue**: `start_backend.ps1` doesn't handle all error cases
   - **Debt**:
     - No validation of virtual environment
     - No check for port availability
     - No verification of dependencies
   - **Recommendation**:
     - Add pre-flight checks
     - Validate environment setup
     - Provide clear error messages

#### 3. **Configuration Management**
   - **Issue**: Configuration scattered across multiple files
   - **Debt**:
     - Hard to track which config is active
     - Environment variables not consistently used
     - Secrets in version-controlled files
   - **Recommendation**:
     - Use `.env` file for local development (gitignored)
     - Document configuration hierarchy
     - Implement proper secret management

#### 4. **Dependency Management Fragmentation**
   - **Issue**: Both Pipfile and requirements.txt patterns present
   - **Debt**:
     - Virtual environment setup unclear
     - Pipfile present but project uses venv
     - No clear documentation on dependency installation
   - **Recommendation**:
     - Standardize on one dependency management approach
     - Document installation steps clearly
     - Add setup validation script

#### 5. **Windows vs Unix Differences**
   - **Issue**: Different commands needed for different platforms
   - **Debt**:
     - Makefile doesn't work on Windows natively
     - PowerShell scripts don't work on Unix
     - Documentation assumes Unix-like environment
   - **Recommendation**:
     - Use cross-platform tools (npm scripts with cross-env)
     - Document platform-specific requirements
     - Consider Docker for consistency

### Future Improvements

1. **Enhanced Startup Script**:
   ```powershell
   # Add dependency checks
   # Add port availability check
   # Add graceful shutdown handling
   # Add logging to file
   ```

2. **Process Management**:
   - Integrate PM2 for Windows
   - Add health check endpoints
   - Implement graceful shutdown

3. **Configuration**:
   - Create `.env.example` template
   - Document all required environment variables
   - Implement configuration validation

4. **Documentation**:
   - Add Windows-specific setup guide
   - Document all startup methods
   - Provide troubleshooting guide

---

## Summary

The approach successfully started the backend by:
1. Identifying Windows-specific requirements (Waitress)
2. Using correct command invocation syntax
3. Setting proper environment variables
4. Verifying server operation

Key decisions prioritized:
- Windows compatibility
- Development-friendly setup
- Simplicity over complexity

Trade-offs accepted:
- Temporal server optional
- Development configuration
- Manual process management

Technical debt identified for future improvement:
- Startup script inconsistencies
- Configuration management
- Cross-platform compatibility
- Process management

