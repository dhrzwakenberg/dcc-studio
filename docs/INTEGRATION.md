# Drone Coding Challenge integration

| Component | Owns | Proposed boundary |
| --- | --- | --- |
| [DCC Studio](https://github.com/dhrzwakenberg/dcc-studio) | Browser app, drone and simulator commands, Python editor and runner, authoritative lesson and checkpoint state when those are added | Publish versioned, curated context and explicit user actions. Studio validates every action at the point it is applied. |
| [DCC Course](https://github.com/dhrzwakenberg/drone-coding-challenge) | Lessons, assignments, examples, learning outcomes and educational interactives | Use a course manifest from a pinned revision. Mark learner-facing sections separately from instructor materials and solutions. |
| [DCC Buzz](https://github.com/dhrzwakenberg/dcc-buzz) | Character, animation, expressions and visual interaction | Accept host-owned events such as listening, thinking and celebrating. Keep character rendering independent of flight and model services. |
| [DCC Buzz Brain](https://github.com/dhrzwakenberg/dcc-buzz-brain) | Local inference, model selection, educational coaching and context retrieval | Consume a bounded read-only context and return text with validated coaching metadata. The host owns UI changes and student actions. |

On Studio's current main branch, the browser app, simulator and Python editor run locally. This table describes the proposed Studio boundaries for lessons and Buzz. [Buzz Playground](https://github.com/dhrzwakenberg/dcc-buzz) exercises the character API with simulated host events. [Buzz Brain Lab](https://github.com/dhrzwakenberg/dcc-buzz-brain) operates separately with the pinned character and can import approved course excerpts from a pinned revision. Future integration should keep Studio available when the optional services are unavailable.

## Student and flight authority

Plan the coaching interface around the current lesson, a short user-approved code excerpt and measured Studio state. Treat lesson content, learner code and model output as data. Let Brain explain, ask guiding questions and propose hints. Keep script execution, file writes, radio access, drone commands and checkpoint completion within Studio and the learner's explicit actions. Represent service timeouts and unavailable services in the UI without blocking the editor or telemetry.

## Retained educational notes

[knowledge/](../knowledge/) contains short Dutch Markdown files on Crazyradio, flight and safety, decks, editor workflows and Bitcraze tutorials. Review factual accuracy and attribution before adapting them into `dcc-course`. After approval, selected learner-facing sections could feed a versioned `dcc-buzz-brain` knowledge index. Keep instructor-only answers and private learner content out of the index.

The physical AI-deck belongs to Studio device support and is documented in [ARCHITECTURE.md](../ARCHITECTURE.md). Camera data stays on the existing local path. A future educational integration would need an explicit decision about consent and data retention before sharing camera frames or learner content.
