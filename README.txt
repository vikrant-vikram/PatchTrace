PatchTrace PoV  (Dockerized real-fire edition)
===============================================
Tells you whether a piece of Python code is patched against an injection bug —
by actually FIRING the exploit at it inside a throwaway, fully isolated
container and reporting what really happened, with execution traces.

The engine ships as compiled bytecode only (no source). You run one command.


REQUIREMENTS
------------
- Docker (Docker Engine on Linux, or Docker Desktop on macOS / Windows).
- Nothing else. Python and all dependencies live inside the image.


GETTING STARTED
---------------
1. Unpack this folder.
2. Make the launcher runnable (first time):   chmod +x run.sh
3. Run it:

     ./run.sh --file path/to/function.py        verify one function slice
     ./run.sh --help                            full usage
     ./run.sh --scope                           what it covers + its limits
     ./run.sh --self-test                        built-in self-check (prints OK)
     ./run.sh --compare vuln.py repaired.py      differential proof (strongest)

   The FIRST run builds the image automatically (one-time, ~1 min). After that
   each run is instant.

   Try the bundled samples:

     ./run.sh --file samples/sql_vulnerable.py        -> not_patched (real secret row leaked)
     ./run.sh --file samples/command_vulnerable.py    -> not_patched (command really ran)
     ./run.sh --compare samples/sql_vulnerable.py samples/sql_repaired.py -> patch_confirmed


WHAT "REAL-FIRE" MEANS
----------------------
Unlike a static checker, the slice is actually executed and the exploit is
actually performed — but only inside a disposable container that is:
  - network-isolated      (--network none)
  - read-only root fs      (only a tmpfs /tmp is writable)
  - all Linux capabilities dropped, no privilege escalation
  - CPU / memory / PID capped, and auto-destroyed after each run

So the proof is a REAL observed effect, safely contained:
  SQL      the injection really runs and returns the planted secret row
  SHELL    the injected command really executes (drops a benign sentinel file)
  CODE     eval/exec really runs the injected code (drops the sentinel)
  PATH     open() really reads a file outside the intended directory
The injected effects are deliberately inert (touch a file, read a world-readable
file, select a seeded row) and the whole filesystem is thrown away afterwards.


WHAT YOU GET BACK
-----------------
A JSON report with:
  status                  not_patched | patched | inconclusive
                          (compare mode: patch_confirmed | not_patched | inconclusive)
  oracle_verdict          the EXPLOITED/SAFE finding
  attacker_payload        the exact probe fired
  proof_of_vulnerability  the real observed side effect (leaked row / sentinel /
                          disclosed bytes) — this is the proof
  execution_trace         line-by-line trace of the slice as it ran
  execution_mode          "contained-real-fire"
  contained_sandbox       true          (never escapes the container)

Exit codes:  patched / patch_confirmed = 0,  not_patched = 1,  inconclusive = 2.


SCOPE (short)
-------------
Covers one Python function at a time, for these sinks:
  PATH traversal, XSS, SQL injection, COMMAND/SHELL injection, open REDIRECT,
  SSRF, CODE injection, TEMPLATE (SSTI), XML (XXE), REGEX (ReDoS),
  REFLECTION, ARCHIVE (zip/tar-slip).

"patched" means the exploit was neutralised in this slice — NOT a proof of full
patch correctness. "inconclusive" means the slice couldn't be driven to its sink
here (results are never guessed). Run `./run.sh --scope` for the full text.


FILES
-----
  run.sh        the launcher (builds the image once, then runs it hardened)
  Dockerfile    the image definition (pins Python 3.13; installs deps)
  app/          the engine, compiled to bytecode (.pyc) — no source
  samples/      sample target files to try
