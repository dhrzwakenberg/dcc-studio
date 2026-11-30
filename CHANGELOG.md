# Changelog

## Unreleased

- Imported the exact CrazyflieDroneCoding baseline `25a1a5e2fd6661123e56abac97e5e026ab8514fa` with its 15-commit ancestry and tagged it `baseline-import`.
- Renamed the application, desktop display name and browser titles to DCC Studio.
- Removed the embedded assistant, chat UI, Ollama startup and installation, assistant API routes and settings. Retained the educational notes and the existing AI-deck camera paths.
- Declared Pillow as a direct dependency of the camera code and added it to startup checks.
- Updated the deployment updater to use the configured DCC Studio `origin` and require a clean `main` with an existing virtual environment. Ignored the generated clean-start stamp.
- Documented the development workflow, existing architecture, migration findings and future integration boundaries.
