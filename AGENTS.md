# DCC Studio agent instructions

DCC Studio is the local browser application for the Drone Coding Challenge. Read [ARCHITECTURE.md](ARCHITECTURE.md), [CONTRIBUTING.md](CONTRIBUTING.md) and the relevant issue before editing. Use clear English names in code and Dutch learner-facing copy.

- Keep one issue and one branch per logical change. Review the working tree first and preserve changes made by collaborators. Use small, descriptive local commits and record assumptions, commands, results and gaps.
- Work from the agreed DCC Studio base. The initial `baseline-import` tag points to `25a1a5e2fd6661123e56abac97e5e026ab8514fa`. Treat `upstream` as a read-only reference. Use the DCC Studio remote only after publication is approved. Human maintainers own review, merging and releasing.
- Preserve the Python 3.12, pip, `.venv` and aiohttp plus browser JavaScript stack. Get approval for architecture, new frameworks, public API changes and deployment changes outside the agreed issue.
- Test with explicit `--sim`, loopback and disposable runtime data. Inspect scripts and tests before running them. Do not connect real hardware, spin motors, run a real flight or execute privileged installation or service commands without explicit approval.
- Treat changes to commands, interlocks, emergency stop, arming, estimator readiness, watchdogs, radio recovery and hardware-script isolation as safety-critical. Propose them for human review before editing.
- Keep the browser, command and storage boundaries clear. Preserve the Bitcraze AI-deck driver, camera stream and simulator. Studio owns flight authority, learner scripts and application state. Course content, the Buzz character and educational AI belong to their separate repositories.
- Avoid committing learner files, admin or preset hashes, logs, session data, model binaries and local environment files. Follow the repository's existing working conventions and retain source and third-party attribution.
