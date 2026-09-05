# NexCart – Environment Setup

## Objective
Prepare the local Windows environment for NexCart application development.

## Verified versions
- Java 21.0.12.1 LTS
- Maven 3.9.9
- Git 2.49.0.windows.1
- Node.js 22.14.0
- npm 10.9.2
- Python 3.14.2

## Important fix
Maven initially used Java 11. The active JAVA_HOME/session configuration was corrected so Maven uses Java 21. Java 11 remains installed for legacy practice.

## Verification
```powershell
java -version
mvn -version
git --version
node --version
npm --version
python --version
```

## Checkpoint
Environment setup complete.
