# Initial technical review

Reviewed source `25a1a5e2fd6661123e56abac97e5e026ab8514fa` from [CrazyflieDroneCoding](https://github.com/BasDijkstra1/CrazyflieDroneCoding/commit/25a1a5e2fd6661123e56abac97e5e026ab8514fa). The local import retains all 15 commits reachable from that revision, their trees, authorship and notices. `main` and `baseline-import` resolve to that commit. The development branch is `chore/initial-migration`. With direct Git transport unavailable, the import used GitHub's Git data, verified each reconstructed object against its SHA and checked the resulting repository with `git fsck --full --strict`. The original repository is configured as fetch-only `upstream` with a disabled push URL.

The application is a local aiohttp server with a static JavaScript frontend. The Hub shares flight and telemetry flows between the real Crazyradio adapter and the real-time simulator. A separate accelerated simulator tests room exploration and mapping. See [ARCHITECTURE.md](../ARCHITECTURE.md) for module ownership, persistent settings, command flow and the script runtime.

## Findings

Severity reflects impact under the existing trust and deployment model. Critical findings require mitigation before exposing the affected functionality. High findings should be resolved before an unattended classroom rollout.

| Severity | Finding and evidence | Recommended solution |
| --- | --- | --- |
| Critical | [gui/api.py](../gui/api.py) and [gui/server.py](../gui/server.py) expose script execution and drone control to reachable clients. [gui/scripts.py](../gui/scripts.py) runs arbitrary Python as the app user with the inherited environment. Host and Origin checks do not establish user identity. Impact becomes critical if Studio is reachable from an untrusted peer. | Keep classroom instances on loopback and use a dedicated unprivileged account. Agree on operator roles and an execution boundary before any network deployment. Treat script policy and flight authority as an architecture issue. |
| High | [gui/scripts.py](../gui/scripts.py) relies on POSIX process-group signaling. Windows tests reproduced emergency stop and regular stop failures, with deletion then blocked for the active script. [gui/api.py](../gui/api.py) also exits with a nonzero status on Windows after admin shutdown. | Define Ubuntu process-group behavior and decide the Windows support scope. Validate termination and cleanup with process-tree tests in simulation before approving hardware use. |
| High | [gui/admin.py](../gui/admin.py) has an enabled-by-default shared credential and a managed preset option. Existing protections include scrypt, a failed-attempt delay and in-memory expiring sessions. | Decide first-run setup or a managed credential provisioning flow. Keep password hashes and presets out of Git. |
| High | [gui/cleanstart.py](../gui/cleanstart.py) deletes stored settings, sessions, waypoints, cache and non-example scripts on a new Linux boot when enabled. The default is enabled. A machine-specific `.last_boot` was tracked in the import. | Agree on lab reset versus persistent developer profiles. Test backup and restore and document what each profile erases. The stamp is now ignored. |
| High | The baseline [update.sh](../update.sh) reset `origin` to the upstream GitHub repository and followed its main branch, allowing later changes into rolled-out copies. | Fixed in the migration. Require a configured Studio origin, clean main, existing venv and fast-forward only. Validate the updater on a disposable Ubuntu checkout before deployment. |
| Medium | [gui/server.py](../gui/server.py), [gui/hub.py](../gui/hub.py), [gui/drone_link.py](../gui/drone_link.py) and [gui/mission.py](../gui/mission.py) coordinate asyncio with worker threads and share mutable state. Command parsing, scheduling, status and actuator paths are intertwined. | Establish a simulator-backed inventory of command contracts and add tests for concurrent command, disconnect, mission stop and shutdown before proposing boundaries. |
| Medium | [gui/scripts.py](../gui/scripts.py) checks the current process before asynchronous setup and process creation. Concurrent run requests can pass the check before either stores the process. `CF_SIM` relies on script cooperation, and output pumping assumes supported line lengths. | Test concurrency and noisy output in simulation. Design exclusive process ownership and cleanup together with the script and emergency-stop review. |
| Medium | [gui/api.py](../gui/api.py) implements a sandboxed online manual proxy. Redirects are followed before the final destination is checked. [web/panels.js](../web/panels.js) also opens URLs configured by the admin. | Validate each redirect before requesting it and test timeout, content-size bounds and offline behavior. Consider a packaged course manual as a separate integration. |
| Medium | [requirements.txt](../requirements.txt) leaves most packages unpinned and cflib broadly ranged. Pillow was directly used by [gui/aideck.py](../gui/aideck.py) but only arrived transitively. No CI or tested course wheelhouse is tracked. | Pillow is explicit now. Record a known-good Ubuntu 24.04/Python 3.12 dependency set, exercise a clean install, and add simulator-only CI and an offline wheelhouse. |
| Medium | [test_panel.py](../test_panel.py) uses fixed ports and a generated test script in the checkout. [test_scan.py](../test_scan.py) exits successfully when skipping for missing cflib. The hardware-only diagnostics are named like tests. | Isolate fixtures and ports and make skip status explicit in automation. Keep hardware diagnostics out of default test collection. |
| Medium | [install_ubuntu.sh](../install_ubuntu.sh), [deploy/](../deploy/) and [launcher.py](../launcher.py) span system packages, udev, polkit, systemd and browser kiosk behavior. Installer/service behavior and the space-containing install path require target-laptop checks. | Test on a disposable course laptop with a human-approved service install. Keep the existing service identifier for installed workstations. |
| Medium | The pinned source has no root license file. The vendored Three.js files retain their upstream license headers. | Have the maintainers confirm the first-party license and all required third-party notices before publishing. Preserve commit attribution and existing notices. |
| Low | [web/waypoints.html](../web/waypoints.html) is reachable through the main waypoint tab and the CLI utilities remain documented. Their age is insufficient evidence for deletion. | Keep those working entry points. Review overlap with students and instructors before retiring either editor or CLI workflows. |

## Changes applied

- Removed `gui/assistant.py`, `web/helper.js`, assistant-only CSS and admin controls, the chat and model-check endpoints, startup warm-up, and Ollama/model setup. Existing admin JSON is loaded through the retained settings allowlist, so old assistant keys are ignored. The normal settings save omits those obsolete keys.
- Kept the five [educational notes](../knowledge/), with one stale assistant reference corrected. See [INTEGRATION.md](INTEGRATION.md) for their proposed destinations.
- Kept AI-deck detection, drivers, camera endpoint, viewer and simulator unchanged. Updated the visible name to DCC Studio and kept service and config identifiers compatible.
- Updated deployment references, declared the camera's Pillow dependency and removed the generated stamp from version control. Flight, interlocks, safety rules and hardware-control code stayed at the pinned revision.

## Validation on Windows with Python 3.12.8

| Check | Result |
| --- | --- |
| Python syntax and application imports | 47 tracked Python sources compiled. Core app, aiohttp, cflib, NumPy, Matplotlib and Pillow imports passed. |
| JavaScript syntax | 11 tracked JavaScript sources passed `node --check`. |
| Dependencies | `pip check` passed in the test venv, which reused installed system packages. Tests used aiohttp 3.14.5, cflib 0.1.34, Matplotlib 3.11.2, NumPy 2.2.2 and Pillow 12.1.0. |
| `python test_alles.py` | 24/24 passed. Covers safety rules, simulator missions, map exports, manual limits, mock motor checks and the simulated AI-deck JPEG stream. |
| `python test_scan.py` | 9/9 passed with mocked radios. |
| `python test_panel.py` | 57/61 passed. Admin settings, waypoints, script execution and output, legacy route removal, and Host/Origin controls passed. Emergency script stop, regular script stop, consequential script deletion and clean shutdown exit status failed. The same four failures reproduced on `baseline-import` (64/68). |
| `python simulate.py --pattern grid` | Passed. Generated a map and report with 93% coverage in this run. |
| Real-time app startup and protocol | Started with `--sim` on loopback. A same-session smoke check fetched the app, admin, waypoint page and local JavaScript/Three.js, checked both retired endpoints returned 404, and received WebSocket config, script status and telemetry. |
| Existing admin JSON | A fixture with retired settings retained its configured port, saved a new fullscreen setting and omitted the retired keys. |
| Browser rendering and interaction | Browser timed out reaching the isolated loopback server. UI rendering and browser interactions remain unverified. |
| Ubuntu installer, update, service and physical diagnostics | Target Ubuntu runtime was unavailable. Installation, update and service operations were reviewed statically. Hardware diagnostics, real radios, motor activity and physical flights were excluded. |
| Repository integrity and diff | SHA, tree, ancestry, branches, tag, object graph and whitespace checked. Upstream push transport disabled. |

## Proposed GitHub issues

| Priority | Issue | Acceptance criteria |
| --- | --- | --- |
| Critical | Define local trust, operator access and script isolation | Approve the trusted deployment model, decide authentication and execution boundaries, and preserve the existing emergency controls in simulator tests. |
| High | Verify script termination and admin shutdown across platforms | Prove child processes terminate on stop, timeout, emergency and server shutdown. Document the supported Windows behavior and pass the full panel suite on Ubuntu. |
| High | Require first-run or managed admin provisioning | Establish a unique credential or managed preset during rollout. Validate migration, recovery and logout behavior. |
| High | Define lab reset and developer retention profiles | Specify which learner files reset on reboot and test persistence, backup and reset. |
| Medium | Reproduce installation and run simulator CI on Ubuntu 24.04 | Record a validated dependency snapshot and offline wheels. Run the safe suites and browser smoke from a clean checkout. Verify `update.sh` in a disposable deployment. |
| Medium | Serialize script starts and test lifecycle races | Confirm one running child per runner and reliable status, cancellation and cleanup. |
| Medium | Document WebSocket command contracts and lifecycle | Record command payloads, expected replies and ownership. Test malformed messages, disconnect, mission stop and shutdown without hardware. |
| Medium | Harden the optional manual proxy | Validate redirect destinations before requesting them and cover offline and size-limit behavior. |
| Medium | Confirm publication license and vendor notices | Maintainers select the first-party terms and verify attribution for vendored code and adapted tutorial notes. |
| Low | Version the Studio integration contracts | Agree on a local course manifest, Buzz events, optional read-only Brain context and data boundaries. |

## Human review and next development steps

1. Have a maintainer review the local branch against `baseline-import`. Confirm the DCC Studio GitHub destination, visibility, license and permission to publish.
2. Run the full simulator, web and browser checks on the Ubuntu course laptop. Approve any privileged service installation separately. Keep deployment readiness pending until the Ubuntu checks and the classroom trust model have been reviewed.
3. Approve decisions about operator access, student script isolation, Windows process-control support and reset behavior before changing these paths. Schedule any hardware validation with the responsible flight supervisor after the simulator checks.
4. Turn the approved backlog items into separate GitHub issues. Start with classroom access, process shutdown and repeatable installation before adding a Buzz adapter.
