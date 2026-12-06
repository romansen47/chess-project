# Chess Analysis Tool

Chess Analysis Tool (CAT) is a local chess application centered on engine-assisted game review, PGN analysis, understandable move-quality annotations, and an embedded searchable chess database. It also supports normal play, including human-vs-engine and engine-vs-engine games.

CAT is intended to sit between lightweight online analysis and large professional chess suites: **more depth and control than a typical web analysis, with substantially less overhead than a traditional all-in-one chess database environment.** Games, engine configuration, analysis data, and the local database remain on the user's machine.

## Who is CAT for?

CAT is primarily aimed at chess players who want to analyze seriously without turning their analysis workflow into a large software ecosystem.

It may be especially useful for:

- **Club players and ambitious hobby players** who want to review games with engine lines, deeper replay analysis, and compact move-quality annotations.
- **Players with their own PGN collections** who want a searchable local database and position statistics without depending on a cloud service.
- **Engine enthusiasts** who want to configure and compare UCI engines such as Stockfish and Lc0, maintain reusable engine profiles, and run engine-assisted or engine-vs-engine play.
- **Offline- and privacy-oriented users** who prefer their games, database, and analysis configuration to stay on their own machine.
- **Technically interested chess players** who want the reasoning behind move annotations to remain visible and testable.

CAT is not intended to replace every feature of mature professional suites. Its focus is a compact local workflow built around PGN, UCI engines, a searchable database, and explainable analysis.

## Highlights

- Interactive board with legal move handling and game clocks.
- Live engine evaluation with principal variations and a selectable bundled Stockfish.js 19 Lite engine that runs on the browser device by default.
- Deeper replay analysis of complete games.
- Explainable move annotations: `!`, `!!`, `?`, and `??`.
- Configurable UCI engines and reusable engine profiles.
- Human-vs-engine and engine-vs-engine play.
- Import and export of individual games in PGN format.
- Embedded SQLite chess database with PGN library import, search, stored-game loading, and position statistics.
- Browser UI with English, German, French, Italian, and Spanish localization.
- Optional runtime debug mode with diagnostic analysis-PGN export.

## Download

Pre-built CAT releases are published on the [GitHub Releases page](https://github.com/romansen47/chess-project/releases).

A release contains:

- `cat-<tag>.jar` — executable CAT application;
- `cat-<tag>.jar.sha256` — SHA-256 checksum for the JAR;
- `stockfish.js-v19.0.0-source.tar.gz` — corresponding source archive for the bundled Stockfish.js 19.0.0 browser fallback;
- `stockfish.js-v19.0.0-source.tar.gz.sha256` — SHA-256 checksum for that source archive;
- `LICENSE` — Apache License 2.0 for CAT's own source code.

For example, release `v0.3.0` is started with:

```bash
java -jar cat-v0.3.0.jar
```

Then open:

```text
http://127.0.0.1:8080
```

If you build CAT yourself with Maven instead of downloading a release, the executable JAR is created at:

```text
chess-api/target/chess-app.jar
```

## Quick start

### Requirements

For a released CAT JAR:

- Java 21;
- a modern web browser;
- a local UCI engine only when native-engine features such as computer play or deep game analysis are required.

Live evaluation uses the bundled single-threaded Stockfish.js 19 Lite browser engine by default. The evaluation-bar context menu can select a native backend profile instead; unavailable backend evaluation still falls back safely to the browser engine.

For building from source, additionally install:

- Maven;
- Node.js **20.19 or newer** and npm, because the Maven build invokes the frontend build. CI and release builds currently pin **Node.js 24.21.0 LTS / npm 11.19.0** for reproducibility.

### Clone

The project uses Git submodules:

```bash
git clone --recurse-submodules <repository-url>
cd chess-project
```

For an existing clone:

```bash
git submodule update --init --recursive
```

### Build

Build and test the complete project:

```bash
mvn clean install
```

The executable Spring Boot JAR is produced at:

```text
chess-api/target/chess-app.jar
```

The Maven reactor also runs `npm ci` and `npm run build` in `chess-frontend` and embeds the resulting frontend into the JAR.

### Run

Start a locally built application:

```bash
java -jar chess-api/target/chess-app.jar
```

Then open:

```text
http://127.0.0.1:8080
```

A released artifact can be started in the same way, for example:

```bash
java -jar cat-v0.3.0.jar
```

Configured native engine executables run as child processes of CAT. The user running the Java process must therefore have permission to execute those engines and read their companion files. The bundled browser fallback is separate and runs in the browser only for live evaluation.

### Debug mode

Debug-only functionality is disabled by default.

Enable it with the JVM system property:

```bash
java -DdebugMode -jar chess-api/target/chess-app.jar
```

or explicitly:

```bash
java -DdebugMode=true -jar chess-api/target/chess-app.jar
```

Disable it explicitly with:

```bash
java -DdebugMode=false -jar chess-api/target/chess-app.jar
```

The JVM property must appear **before** `-jar`.

The only debug-only UI function at present is **Export analysis PGN**. It becomes available after a completed game analysis and exports the engine diagnostics used to understand and regression-test CAT's annotations.

## First-time setup

Native-engine setup is optional if only browser position/live evaluation is needed. Computer play and whole-game analysis still require an appropriate backend UCI engine and profile.

### 1. Configure UCI engines

Open **Engine Settings**.

CAT separates an engine executable from a reusable engine profile:

- **Engines** registers executable UCI engines.
- **Profiles** combines one registered engine with concrete UCI option values.
- **Defaults** assigns profiles to White CPU, Black CPU, position/live evaluation, and game analysis.

CAT can scan its configured discovery directory for Stockfish and Lc0. Other engines can be selected explicitly.

A practical engine installation should keep required companion files together with the executable. Lc0, for example, normally needs a neural-network weights file and may require platform-specific runtime libraries.

### 2. Create profiles

Create at least one profile for every engine/setup you want to use. A profile is the appropriate place for UCI options such as threads, hash size, neural-network-specific settings, or other engine options.

Profiles can then be reused without re-entering the engine options for every game or analysis.

### 3. Assign defaults

Under **Engine Settings → Defaults**, assign the desired profiles for:

- White CPU;
- Black CPU;
- position/live evaluation;
- game analysis.

The analysis dialog still allows the analysis profile to be selected explicitly for each run.

## Using CAT


### Live broadcast viewer (experimental)

Select **Live Broadcast** in the toolbar, enter a Lichess broadcast or
public HTTPS PGN URL, and choose a game. CAT checks the source every 15
seconds while the viewer is open. It preserves PGN clock annotations, shows
the selected game on the existing board, and uses the existing browser/live
evaluation mechanism. Click a move to inspect an earlier position; choose
**Follow live** to resume the current game. **Stop** ends polling. Opening a
different local game or starting a full analysis also stops the broadcast.

Supported sources:

- Lichess tournament page:
  `https://lichess.org/broadcast/<slug>/<8-character-id>`
- Lichess round page:
  `https://lichess.org/broadcast/<tournament-slug>/<round-slug>/<8-character-id>`
- Lichess API downloads:
  `https://lichess.org/api/broadcast/round/<id>.pgn` and
  `https://lichess.org/api/broadcast/<id>.pgn`
- Direct **public HTTPS** URLs ending in `.pgn` (optional query string).

The backend provides read-only `GET /api/broadcast/pgn?url=...`, and
`POST /api/broadcast/game?refresh=false|true` for selecting an individual
game without repeatedly saving it to SQLite. Normal **Import New Game**
continues to store PGN in the local database; broadcasts are transient
until explicitly saved or imported. CAT intentionally does **not** scrape
websites or fetch arbitrary private-network resources.

**Authentication:** Public Lichess broadcasts are attempted anonymously by
default. If a token is required or to improve the rate-limit allowance, set
the backend property `cat.broadcast.lichess-token`, for example with JVM
option `-Dcat.broadcast.lichess-token=<personal-token>` placed before `-jar`.
Do not commit the token to Git. The backend never sends it to the browser or
to non-Lichess hosts. Lichess may restrict anonymous requests further.

**Operational limits:** One source is polled per browser session, downloads
are bounded at 2 MiB and 10 seconds, and HTTP 429 responses defer the next
attempt for at least 60 seconds. If the source has multiple games, select
the desired board; only that game is imported. Polling is used instead of the
Lichess streaming API for this first version. Broadcasts without any moves
cannot yet be selected. During historical browsing, automatic updates and
live evaluation are paused; resume via **Follow live**. The live clock counts
down between PGN updates using the last received `%clk` annotation. Because
the PGN does not identify the exact time CAT received or the move occurred,
its running value is an approximation (and can lag the event by transmission
delay); historical clocks remain exact static PGN values. Incoming moves play
the existing CAT move/capture sound once per refreshed snapshot; opening a
broadcast does not play all previously recorded moves. The UI does not
persist broadcast subscriptions across page reloads.

The source contract and UI logic are implemented in
`chess-api/.../BroadcastSourceService.java` and
`chess-frontend/src/chess/broadcast/`. Regression tests cover URL handling,
rejection of multi-game imports, refresh behavior and PGN splitting.

### Analyze a PGN game

1. Open **Data → Import New Game**.
2. Select a PGN containing exactly one game.
3. CAT opens the game and also stores it in the local database.
4. Click **Analyze**.
5. Select an engine profile.
6. Choose the search mode:
   - **Depth > 0**: analyze every position to the selected depth.
   - **Depth = 0**: use **Time per position** instead.
7. Start the game analysis and wait for the complete replay.
8. After completion, inspect the move list, annotations, engine variations, evaluation, and database continuations.

A running analysis shows the active engine's UCI communication directly below
the evaluation history. The protocol window is available only while game
analysis is running and disappears when the replay completes or is cancelled.
A running analysis can be cancelled. A completed analysis can be run again
with different settings. Completed runs are retained in SQLite. Once at least
two compatible runs exist, **Compare analyses** overlays their evaluation
histories and exposes positions with different best moves, different principal
variations, large normalized-score gaps, or mate disagreement. Selecting an
older run as active does not delete or rewrite any other run.

Selecting a move in a completed analysis opens the stored analysis for that position. Live evaluation can refine the currently selected historical move with the same annotation classifier used by the finite analysis.

When debug mode is enabled, **Export analysis PGN** becomes visible after the analysis finishes. Without debug mode this control is not rendered.

### Read move annotations

CAT uses four symbols:

| Symbol | Meaning |
| --- | --- |
| `??` | Blunder: at least 25 points of normalized practical score lost relative to the best engine move. |
| `?` | Mistake: at least 10 points of normalized practical score lost. |
| `!!` | Extraordinary move: objectively sound and backed by a concrete material-sacrifice or deep-discovery signal. |
| `!` | Critical, non-trivial best move with a large gap to the second-best candidate. |

The symbols are **not** a direct translation of centipawn loss, and `!!` is intentionally not defined as "the engine proved this move brilliant."

The design principle is:

> CAT marks a move `!!` only when it can name a concrete extraordinary property of an objectively sound move.

The full algorithm is summarized below and documented in detail in [Game-analysis move annotations](docs/deep-analysis-move-annotations.md). The persistence and comparison model is documented in [Analysis runs and comparison](docs/analysis-runs-and-comparison.md).

### Play a game

Open **Data → New Game** and choose the clock settings.

CPU profile assignments come from **Engine Settings → Defaults**. The clock controls can be used to enable or disable computer play for White or Black. This allows human-vs-human, human-vs-engine, and engine-vs-engine use.

The evaluation bar can be enabled independently from the playing engines.

### Import and export the current game

The **Data** menu provides:

- **Export Current Game** — saves the currently represented game as PGN.
- **Import New Game** — accepts exactly one PGN game and opens it for analysis.
- **New Game** — starts a fresh game.
- **Terminate Program** — asks the backend to stop CAT and its managed UCI processes.

### Chess database

Open **Data → Chess Database** for the local PGN library.

The database workflow supports:

- importing PGN libraries containing one or many games;
- asynchronous import with progress and cancellation;
- searching stored games;
- opening stored games;
- querying position statistics and continuations.

Large PGN collections may take many minutes or several hours to import because CAT parses games, replays positions, checks duplicates, builds position statistics, and writes them to SQLite.

### Opening catalog

CAT ships with a pinned snapshot of `lichess-org/chess-openings`. During
backend startup, missing catalog entries are installed idempotently from the
JAR's bundled PGN resource. Runtime startup never downloads data and therefore
does not depend on GitHub, Lichess or general network availability.

The catalog is licensed under CC0 / public-domain dedication. Source,
revision, transformation and licensing details are recorded in
[Lichess opening catalog](docs/lichess-opening-catalog.md) and in the JAR's
`META-INF/THIRD-PARTY-NOTICES.txt`.

The application does not expose an opening-PGN upload or a manual Lichess
catalog import. Catalog updates are reviewed and shipped as part of a CAT
release.

### Engine Manager

**Engine Manager** is different from **Engine Settings**.

- **Engine Settings** configures engine definitions, reusable profiles, options, and default assignments.
- **Engine Manager** shows current and historical UCI engine processes and their UCI communication and can terminate an engine process.

### Other controls

The header also provides:

- board orientation switching;
- language selection;
- access to analysis controls while an imported game is active.

## Move-annotation model

The annotation classifier is deterministic chess-domain logic in the `chess` module. It does not start an engine itself; it classifies the finite engine data it receives.

The decision order is:

```text
played move
    |
    +-- winning-chance loss >= 25? ----------------------> ??
    |
    +-- winning-chance loss >= 10? ----------------------> ?
    |
    +-- stable in the human depth horizon? --------------> no: no positive symbol
    |
    +-- sound + extraordinary, not merely routine? ------> !!
    |
    +-- critical non-trivial best move? -----------------> !
    |
    +-- otherwise ---------------------------------------> no symbol
```

This ordering is important: a tactical idea or sacrifice cannot turn an objective mistake or blunder into `!!`.

The concise domain specification, including component responsibilities and
regression guarantees, lives in `chess/ANNOTATION_MODEL.md`.

### Normalized practical score

Engine scores are stored from White's point of view, then normalized to the player who made the move. Candidate moves retain the engine's authoritative MultiPV order; displayed numeric scores are not used to reorder them. This matters especially for WDL-based engines such as Leela, whose separately searched PV scores need not be strictly monotonic.

For annotation thresholds, CAT converts the engine evaluation into a normalized practical score with the logistic mapping implemented by `EvaluationScoring`. The mapping is not claimed to be a calibrated win probability. It prevents very large centipawn swings in positions that are already overwhelmingly won from automatically looking like equally large practical errors.

### `?` and `??`

The loss is:

```text
practicalScoreLoss =
    normalizedScore(best candidate)
    - normalizedScore(played move)
```

Current thresholds:

- `?`: at least **10 score points**;
- `??`: at least **25 score points**.

These objective negative annotations are evaluated before any positive annotation.

### Human decision horizon and routine moves

Positive symbols describe what a human could plausibly discover, rather than
allowing unlimited engine depth to redefine the annotation indefinitely.
Searches ending at depth 20 or below use their final result. Deeper searches
require at least three usable snapshots between depths 16 and 20, with the move
qualifying in at least 70% of them. A deeper objective refutation can still
veto praise, but a later rank fluctuation alone cannot remove a stable positive
assessment.

CAT also suppresses positive symbols for mechanically natural moves:

- the only legal move;
- a safe retreat by a piece newly attacked by the preceding move;
- an immediate equal-value recapture.

Promotions, castling and checking moves are not classified as routine by these
rules. A genuine material sacrifice can also override routine suppression.

### `!!`: extraordinary move

CAT no longer tries to infer an abstract notion of "brilliance." A `!!` must be objectively sound and must have one of two explainable properties.

At the stable human decision point, either property can qualify only when the
move:

- is in the **Top 3**;
- is within **10 percentage points** of the best move;
- has at least three usable candidates.

A material-sacrifice `!!` additionally requires that the final best line still gives the mover a normalized practical score of at least **15**.

#### A. Material sacrifice

A material sacrifice must represent at least **3 points** of net material investment.

CAT recognizes three concrete shapes:

- **Active investment** — the piece moved by the candidate move is later captured in the engine PV.
- **New material offer** — the move newly exposes a different piece to a legal capture.
- **Declined material save** — a different piece was already threatened and could legally have escaped, but the candidate deliberately leaves it available.

The active detector follows the moved piece for up to **6 plies**. After its capture, one immediate recovery move is credited so that ordinary exchanges are not mistaken for sacrifices. If the piece that accepted the sacrifice is captured only later in the same engine PV, that delayed causal recapture is also credited. The material investment is then frozen at the end of this exchange: unrelated material gains later in the PV cannot retrospectively reduce the sacrifice.

Passive offers are measured relative to the material balance **before** the root move and likewise credit an immediate legal recovery. A piece that was already unavoidably hanging does not earn sacrifice credit. Short forcing compensation is validated as a causal capture sequence: after the candidate piece restores the balance, an immediate capture of that recovery piece may be answered by any legal recapturing piece. Captures elsewhere and quiet continuations do not rewrite the settled exchange.

Kings are never sacrifice material. Promotions are excluded from moved-piece identity tracking.

Examples protected by regression tests include:

- Nezhmetdinov–Chernikov `12.Qxf6!!` — active net investment of 3.
- Byrne–Fischer `17...Be6!!` — declined material save / queen offer with net investment of 6.
- LCZero–Stockfish `21.Qxb4!!` — queen for two minor pieces, with a later unrelated pawn gain excluded from the sacrifice accounting.
- Mamedyarov–Aronian `19...Qd5` — no sacrifice annotation because `20.Qxb4 Qxf3` restores the material and `21.Qxf8+ Kxf8` closes the immediate exchange.

#### B. Deep discovery

Deep discovery asks one narrow question:

> Did deeper search make the **played move itself** substantially stronger?

This deliberately avoids the former problem where a move looked special merely because its alternatives became worse faster.

Requirements:

- the move is **rank 1** at the human decision point;
- early data is taken from the fixed shallow window **depth 5–8**;
- at least **2** usable early snapshots are required;
- the median early regret must be at least **1 percentage point**;
- the move's own practical strength must increase by at least **20 percentage points** from the early median to the final result.

The discovery window is deliberately **independent of final search depth and thinking time**. It is meant to approximate whether a move is already apparent to a shallow search, which is closer to the human-facing meaning of the annotation than asking what fraction of a long engine search has elapsed. Engine depth is not perfectly comparable across engine families, so this remains a heuristic; importantly, however, giving the same engine 30 seconds instead of a depth-15 limit no longer moves the definition of "early".

Kramnik–Leko `25...Qd3!!` is the key regression example: the move starts as a serious but not yet obvious candidate and becomes dramatically stronger with deeper search.

A move that merely rises in relative rank while its own evaluation deteriorates does **not** qualify.

### `!`: critical non-trivial best move

A `!` must be rank 1 at the stable human decision point and lead rank 2 by at least **15 normalized-score points**.

CAT suppresses `!` when the move was already trivially obvious early in the search:

- inspect the **30–50%** relative-depth window;
- require at least **2** usable snapshots before triviality can be established;
- an early snapshot is obvious when the move is already rank 1 and leads rank 2 by at least **10 percentage points**;
- if at least **70%** of the usable early snapshots are obvious, `!` is suppressed.

Because `!!` is evaluated before `!`, a best move that also has a qualifying extraordinary property receives `!!`.


Diagnostic PGN exports use `ChessAnalysisTool-Diagnostic-v3`. Besides positive annotations they now also serialize rejected deep-discovery candidates, including the fixed early window, usable sample count, early/final rank and strength, strength gain, and a rejection reason such as `earlyRegretTooSmall`, `strengthGainTooSmall`, or `insufficientEarlySnapshots`. This makes "why was this best move not marked !!?" directly inspectable without rerunning the classifier by hand.

### Regression protection

The general classifier rules are unit-tested with deterministic engine fixtures.

In addition, CAT has a **golden regression suite** built from the real Stockfish 19 / depth-15 diagnostic PGNs used while calibrating the current model. It protects critical classifications from:

- Kramnik–Leko;
- Nezhmetdinov–Chernikov;
- Byrne–Fischer.

These tests intentionally fail the build if a future algorithm change alters a protected result.

The test source contains an explicit warning: **do not simply update an expected value to make a failing build green.** First inspect the algorithm change, the chess position, and the original diagnostic engine values and decide explicitly whether the new classification is actually better.

See [Game-analysis move annotations](docs/deep-analysis-move-annotations.md) for the complete technical description and current golden cases.

## Crash diagnostics for live broadcasts (debugMode)

When investigating an unresponsive CAT server, start the **backend** with
`-DdebugMode` (or `-DdebugMode=true`). This enables a durable, append-only
diagnostic journal at `logs/cat-runtime-diagnostics.tsv`, relative to the
backend working directory. Override its location with
`-Dcat.diagnostics.path=C:\\logs\\cat-runtime-diagnostics.tsv`.
The journal begins automatically after Spring Boot starts and writes every
**two seconds**, as well as recording broadcast downloads/imports and native
engine capability probes. Each write closes the file, so the last successful
entries survive a JVM crash or a failed HTTP request. No broadcast PGN,
credentials or full URLs are logged.

While the backend is responsive, GET `/api/program/diagnostics` reports the
absolute journal path and latest memory, CPU, thread and native-engine-process
sample. Without debugMode this endpoint returns HTTP 404. The journal includes
timestamps, JVM heap and CPU, system memory, child process counts, engine PIDs,
and native-engine probing latencies. It does **not** disable or change engine
execution.

**Important:** a JVM-side sampler cannot run if the entire Windows host
freezes. Run the independent Windows watchdog on the **CAT server machine** in
a separate process before reproducing the issue:

```powershell
Start-Process powershell.exe -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','scripts\\monitor-cat.ps1'
```

The watchdog independently checks TCP port 8080 and records Java/Stockfish/
Lc0/PlentyChess process working sets and CPU time every two seconds at
`logs/cat-os-monitor.tsv`. Both files remain on disk when the browser loses
connection. Stop the watchdog after diagnosis using its PowerShell PID (the
first `START` line in the watchdog log); avoid running duplicates.

**Interpretation:** If the OS watchdog continues writing
`tcpReachable=False` while the CAT journal stops, the JVM or its HTTP service
is stalled. If both journals stop at the same time, suspect a system-wide
freeze or storage stall. If the CAT journal continues while only the remote
browser fails to connect, investigate connectivity/firewall. A successful
TCP connection does not by itself prove that the HTTP request is completing.

### Performance note

CAT currently probes native engines (including Lc0) when
`/api/engines/capabilities` is requested. The frontend polls that endpoint
periodically. Debug journal `ENGINE_PROBE_*` entries reveal exact probe
duration and frequency without guessing which engine caused the issue.

## Project structure

The project is composed of several Git submodules:

- `chess` — chess rules, notation, game loading/saving, UCI integration, and annotation domain logic.
- `chess-database` — embedded SQLite chess database and PGN library importer.
- `chess-api` — Spring Boot REST backend and application services.
- `chess-frontend` — React/Vite browser frontend.
- `spring-annotation-context-initializer-template` — reusable Spring annotation-context initializer dependency.

## UCI engines

The application works with backend UCI-compatible chess engines such as Stockfish and Leela Chess Zero (Lc0). For live evaluation only, CAT also bundles an unmodified Stockfish.js 19.0.0 Lite single-threaded browser engine. It is the local per-browser default and can be replaced by a configured backend profile at any time.

### Engine download pages

The following engines are commonly used with CAT. Download the build that matches your operating system and CPU/GPU capabilities:

| Engine | Download page |
| --- | --- |
| Stockfish | [Official Stockfish downloads](https://stockfishchess.org/download/) |
| Leela Chess Zero (Lc0) | [Official Lc0 downloads](https://lczero.org/play/download/) |
| Dragon by Komodo | [Official Komodo/Dragon site](https://komodochess.com/) |
| Fire | [Fire releases on GitHub](https://github.com/FireFather/fire/releases/latest) |
| Reckless | [Reckless releases on GitHub](https://github.com/codedeliveryservice/Reckless/releases/latest) |

Dragon/Komodo is a legacy/commercial case: sales were discontinued in 2026. The official site remains the authoritative source for any still-available downloads or access for existing customers.

CAT does not bundle the native engines listed above. Each native engine remains subject to its own license and distribution terms. The browser live-evaluation engine is the exception: CAT bundles Stockfish.js 19.0.0 Lite separately under GNU GPL v3, with its license, provenance metadata, checksums, and corresponding source information.

### Recommended locations

The conventional engine directory for this project is:

- Windows: `C:\\usr\\games`
- Unix/Linux: `/usr/games`

On Unix-like systems, `/usr/games` is also the application's default automatic discovery directory. Override it with:

```bash
java -Dchess.engine.discovery.directory=/path/to/engines -jar chess-api/target/chess-app.jar
```

Automatic discovery is deliberately conservative. Only executable files whose names contain `stockfish` or `lc0`, case-insensitively, are considered. A matching file must also start successfully and complete a UCI handshake.

Other UCI engines, and engines stored outside the discovery directory, can be added explicitly through **Engine Settings**.

### Engine configuration

Engine configuration is persisted by default in:

```text
~/.chess/engine-configs.json
```

Override it with:

```bash
java -Dchess.engine.config.file=/path/to/engine-configs.json -jar chess-api/target/chess-app.jar
```

## PGN and local database

There are two distinct PGN workflows:

- **Data → Import New Game** accepts exactly one game, opens it as the current analysis game, and stores it in the local database.
- **Data → Chess Database → Import PGN** accepts database libraries containing one or many games.

The embedded SQLite database is created by default at:

```text
~/.chess/database/chess.db
```

Override it with:

```bash
java -Dchess.database.path=/path/to/chess.db -jar chess-api/target/chess-app.jar
```

The backend currently permits multipart database uploads up to 20 GB. This is an upload limit, not a statement that such a collection can be imported quickly or with modest disk usage.

## Local application data

Unless overridden through system properties, persistent application data is stored below the current user's home directory:

```text
~/.chess/
├── engine-configs.json
└── database/
    └── chess.db
```

Backing up this directory preserves the local engine registry/profiles and chess database. Engine binaries themselves are not copied there.

## Frontend development

The production frontend is embedded in the Spring Boot JAR. For frontend development, Vite can be run separately:

```bash
cd chess-frontend
npm ci
npm run dev
```

Vite binds to `127.0.0.1` and proxies `/api` to the backend at `127.0.0.1:8080`. Start the backend separately before using API-dependent UI functions.

Available frontend scripts are:

```text
npm run dev
npm run build
npm run lint
npm run preview
```

## Continuous integration and releases

GitHub Actions validates the full Maven reactor, including all submodules and the frontend build.

Branch roles:

- `work` — active development branch.
- `master` — basis for releasable versions.

CI runs `mvn clean install` on pushes to `work` and `master`, pull requests targeting `master`, and manual workflow runs.

A release is created only by pushing a version tag such as `v0.3.0`. The release workflow verifies that the tagged commit belongs to `master`, runs the complete build and tests, and publishes:

- `cat-<tag>.jar`;
- `cat-<tag>.jar.sha256`;
- `stockfish.js-v19.0.0-source.tar.gz`;
- `stockfish.js-v19.0.0-source.tar.gz.sha256`;
- `LICENSE`.

The Stockfish source archive mirrors the exact upstream source release corresponding to the browser engine distributed inside CAT.

Typical release sequence:

```bash
git checkout master
git pull
git tag v0.3.0
git push origin v0.3.0
```

Do not create release tags directly from `work`.

## Analysis design documentation

The detailed move-annotation design, architecture, thresholds, diagnostics, tests, and known limitations are documented in:

[docs/deep-analysis-move-annotations.md](docs/deep-analysis-move-annotations.md)

## Development status

This project is under active development. Analysis workflows, engine management, database features, localization, and frontend structure may evolve. The golden annotation tests are intentionally conservative: changes to protected move classifications should be treated as review events rather than routine expectation updates.


## Imported comments and clocks

PGN library imports preserve comments and clock annotations. Historical clocks
follow the selected analysis move, and the mobile Moves tab includes its comment.
See [imported comments and clock times](docs/pgn-annotations-and-clocks.md) for
reimport rules and validation steps.

## Architecture documentation

The selectable browser evaluation and the responsibility boundaries around native and browser engines are documented in:

[Browser live-evaluation design](docs/browser-evaluation-fallback-design.md)

A project-wide architecture review and the identified structural hotspots are documented in:

[Architecture review](docs/architecture-review.md)

## License

CAT's own source code is licensed under the **Apache License, Version 2.0**. See [LICENSE](LICENSE).

Third-party software remains subject to its own license terms. CAT distributes the unmodified Stockfish.js 19.0.0 Lite single-threaded browser engine separately under GNU GPL v3. Its GPL text, upstream provenance, exact source commit, and binary checksums are kept under `chess-frontend/public/third-party/stockfish/19.0.0/`; CAT releases also publish the corresponding upstream source archive as a separate release asset.
