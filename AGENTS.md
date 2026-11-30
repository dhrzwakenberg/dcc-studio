# DCC Studio agent instructions

## Ecosystem context

Drone Coding Challenge (DCC) teaches beginners to program with the Bitcraze Crazyflie. Buzz is the learning assistant.

| Component | Responsibility |
| --- | --- |
| [DCC Course](https://github.com/dhrzwakenberg/drone-coding-challenge) | Dutch lessons, challenges, examples, illustrations and instructor materials. |
| **DCC Studio** | Local learning application, simulator, Python editor and drone services. |
| [DCC Buzz](https://github.com/dhrzwakenberg/dcc-buzz) | Buzz browser character, animation, expressions and Buzz Playground. |
| [DCC Buzz Brain](https://github.com/dhrzwakenberg/dcc-buzz-brain) | Local conversation and coaching, course context and Buzz Brain Lab. |

See the [shared DCC standards](https://github.com/dhrzwakenberg/drone-coding-challenge/blob/main/instructor/DCC-STANDARDS.md) (course repository access required).

Work in the repository assigned to the task. Changes across repositories require explicit approval.

## Repository responsibilities and sources of truth

Read [README.md](README.md), [ARCHITECTURE.md](ARCHITECTURE.md), [CONTRIBUTING.md](CONTRIBUTING.md), [integration notes](docs/INTEGRATION.md) and the relevant issue before editing. Use English identifiers and Dutch learner-facing copy.

- Preserve the Python 3.12, pip, `.venv` and aiohttp plus browser JavaScript stack. Get approval for architecture, new frameworks, public API changes and deployment changes outside the agreed issue.
- Keep the browser, command and storage boundaries clear. Preserve the Bitcraze AI-deck driver, camera stream and simulator. Studio owns flight authority, learner scripts and application state. Course content, the Buzz character and educational AI belong to their separate repositories.

## Development workflow

- Check the branch, working tree and relevant documentation before editing. Preserve existing collaborator changes and work from the agreed base.
- Keep one logical change per task. Use the repository's agreed branch and review workflow and focused English commit messages. Obtain approval before changing architecture, dependencies, public contracts, deployment or another repository.
- Human maintainers decide on integration and releases. Push changes only with authorization.
- Work from the agreed DCC Studio base. The initial `baseline-import` tag points to `25a1a5e2fd6661123e56abac97e5e026ab8514fa`. Treat `upstream` as a read-only reference. Use the DCC Studio remote only after publication is approved. Human maintainers own review, merging and releasing.

## Safety, security and validation

- Test with explicit `--sim`, loopback and disposable runtime data. Inspect scripts and tests before running them. Do not connect real hardware, spin motors, run a real flight or execute privileged installation or service commands without explicit approval.
- Treat changes to commands, interlocks, emergency stop, arming, estimator readiness, watchdogs, radio recovery and hardware-script isolation as safety-critical. Propose them for human review before editing.
- Avoid committing learner files, admin or preset hashes, logs, session data, model binaries and local environment files. Follow the repository's existing working conventions and retain source and third-party attribution.

Use the hardware-free checks in [CONTRIBUTING.md](CONTRIBUTING.md). The integration notes describe proposed course and Buzz boundaries; the Studio baseline has no such integration.

## Required handover

Report the scope, files and commits, validation commands and results, known gaps, decisions and any follow-up that needs human review. Review the diff before delivery.
