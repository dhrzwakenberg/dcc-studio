# Contributing to DCC Studio

Use Ubuntu 24.04 LTS, Python 3.12 and the pip-based `.venv` in the [README](README.md). Use the Windows commands there for local development when needed. Course deployments are reviewed on Ubuntu. See the [shared DCC standards](https://github.com/dhrzwakenberg/drone-coding-challenge/blob/main/instructor/DCC-STANDARDS.md) for naming, documentation and review conventions.

## Issue workflow

1. Agree on the problem, expected behavior and acceptance checks in one GitHub issue per logical change.
2. Start one feature or fix branch per issue from the approved DCC Studio base. Keep the `baseline-import` tag as a historical reference and treat `upstream` as read-only.
3. Make small commits that reviewers can validate independently. Preserve existing behavior unless the issue expressly changes it.
4. Inspect the diff. Report the exact commands, environment, results and gaps. Run simulator checks before asking a human to validate a hardware path.
5. A human reviews the work and decides whether to merge or release. Get approval for architecture changes, public API changes, safety-critical code, new frameworks and publication.

The course repository's Markdown workflow and beginner-facing progression informed these instructions. Keep code and shared docs in Git, and store learner data, admin presets and credentials locally.

## Hardware-free checks

Run the following from a disposable checkout with its own configuration. Use the Python executable from your venv.

```bash
python -m pip check
python test_alles.py
python test_scan.py
python test_panel.py
python simulate.py --pattern grid
python start_interface.py --sim --host 127.0.0.1 --no-browser
```

`test_alles.py` uses fake links and temporary data. `test_scan.py` uses cflib with mocked radios and can exit successfully when it skips for missing cflib, so read its summary. `test_panel.py` launches local simulator servers on ports 8097 and 8098, writes a test script, and tests process signals. Run it on Ubuntu for full process-control coverage. Use the simulator UI to check telemetry, the editor, waypoints and decks.

`test_sensors.py` opens a real radio link, and `zoek_en_test.py` can spin motors. The plain `start.sh`, `start.bat` and `main.py` entry points also use hardware by default. Use explicit simulation flags for development and agree separately on hardware checks. Installer, updater and service commands can modify the host or restart the app.
