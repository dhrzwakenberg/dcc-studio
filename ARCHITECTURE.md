# DCC Studio architecture

DCC Studio runs a local Python 3.12 process and serves the interface to a browser. The same application coordinates the Crazyradio driver or the real-time simulator. The learner-facing interface and errors are in Dutch.

```mermaid
flowchart TD
    Web["Browser UI"] <-->|HTTP and WebSocket| Server["aiohttp server"]
    Server --> Hub["Hub and mission"]
    Server --> Runner["Python script runner"]
    Hub --> Link["Drone link"]
    Link --> Radio["Crazyradio via cflib"]
    Link --> Sim["Real-time simulator"]
    Link --> Camera["AI-deck camera"]
    Hub --> Data["Telemetry and maps"]
```

| Location | Responsibility |
| --- | --- |
| [start_interface.py](start_interface.py), [launcher.py](launcher.py), [open_panel.py](open_panel.py) | CLI options, package checks and browser launch. The desktop launcher reuses a running service or starts the app. |
| [gui/server.py](gui/server.py), [gui/api.py](gui/api.py) | aiohttp routing, WebSocket dispatch, telemetry broadcast, settings, waypoints, scripts, camera JPEG, replay and admin. |
| [web/](web/) | Static HTML and CSS, JavaScript modules and vendored Three.js. The main view renders drone cards, sensor and motor data, a 3D view and a live map. Scripts, waypoint and admin views operate against the local server. |
| [gui/hub.py](gui/hub.py), [gui/drone_link.py](gui/drone_link.py), [gui/mission.py](gui/mission.py) | Shared controller, per-drone state and connections, preflight and manual control, and mission coordination. The Web UI and [main.py](main.py) share the Hub. |
| [drivers/](drivers/) | Driver selection via `scan` and `open_link`. The hardware adapter wraps cflib. The real-time adapter supplies simulated Crazyflie objects, firmware parameters, decks and sensor readings. |
| [core/](core/) | State, flight rules, exploration patterns, deck capabilities, data logging, maps and reports. [simulate.py](simulate.py) advances a separate virtual clock using the shared core logic and simulated room. |
| [gui/aideck.py](gui/aideck.py), [drivers/sim_aideck.py](drivers/sim_aideck.py) | AI-deck TCP image stream, Bayer conversion and JPEG encoding, plus a simulated local camera. The browser fetches frames from `/api/camera/{drone}`. |
| [gui/scripts.py](gui/scripts.py), [cf_script.py](cf_script.py), [scripts/](scripts/) | Script storage, execution and status, helper API, and examples. |
| [deploy/](deploy/) | Ubuntu systemd service, launcher and USB permissions. The service ID remains `crazyflie-panel.service` for existing installations. |

## Runtime paths

The browser sends commands such as connect, move, land and mission start to `/ws`. The server sends an initial `config` and `script_status` message, then publishes `state` messages at up to 15 Hz and pushes script output separately. Blocking radio work uses worker threads. Missions and link callbacks also use threads, with shared state and queues between them.

For live flight, DroneLink handles the selected backend, estimator settling and preflight. It and the mission use the corresponding command path for manual or autonomous control. [core/safety.py](core/safety.py) checks room and drone separation, telemetry freshness, battery, stop requests and time. [core/flight.py](core/flight.py) uses these decisions in the autonomous loop. Manual motion has its own limits and watchdog in DroneLink. Mission logs feed [build_map.py](build_map.py) for reports and map exports.

The script runner launches a separate Python process as the Studio user and sends stdout, stderr and exit events to the browser. `CF_DRONES` provides configured URIs, and `CF_SIM` tells cooperative scripts they run in simulation. That flag is advisory for arbitrary Python. The demo scripts that need real hardware check it before connecting. The permission boundary is the local account. Admin authentication covers settings, password changes and shutdown. See the [initial review](docs/INITIAL_REVIEW.md) for the HTTP and execution trust boundaries.

## Configuration and files

| Source | Contents |
| --- | --- |
| `config.py` and local `settings.json` | Room, drones, positions, heights, mission pattern and limits. `CF_SETTINGS_FILE` overrides the path. |
| `gui/admin.py`, local `admin.json`, optional `deploy/admin_preset.json` | Bind address, port, manual URL, script directory, fullscreen and first-boot policy. Settings in the local file override preset defaults. A managed password hash in the preset takes priority. `CF_ADMIN_FILE` and `CF_ADMIN_PRESET` override paths. |
| `data/` or `CF_DATA_DIR` | `route.json`, flight sessions, CSV telemetry, images, exports and reports, also served under `/data/`. |
| `cache/`, `.last_boot`, learner scripts | Local runtime state. On Linux, clean start can erase learner state after a change in the OS boot ID. |

The online manual is optional and opened from the browser. Static UI assets and simulator code are available locally. The [integration notes](docs/INTEGRATION.md) describe the component boundaries.
