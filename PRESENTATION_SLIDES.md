# JAVA-P079: Online Service Token Queue Simulator
## Presentation Companion Script & Architectural Defense

- **PowerPoint Deck (`.pptx`)**: [`presentation/JAVA-P079-TokenQueueSimulator.pptx`](file:///Users/aaryanpanchal/.gemini/antigravity/scratch/JAVA-P079-TokenQueueSimulator/presentation/JAVA-P079-TokenQueueSimulator.pptx)
- **Interactive Browser Deck**: [`presentation/slides.html`](file:///Users/aaryanpanchal/.gemini/antigravity/scratch/JAVA-P079-TokenQueueSimulator/presentation/slides.html)

---

## Slide-by-Slide Speaker Notes

### Slide 1 — Title Slide
Introduce **JAVA-P079: Online Service Token Queue Simulator**, a pure Java SE 27 concurrent simulation engine covering **OOP, Queue, HashMap, Thread, Runnable, Synchronization, and Streams** with zero external dependencies, a built-in `HttpServer` Web UI, interactive CLI, `--demo`, and 9 passing test suites (898 assertions).

### Slide 2 — Problem Statement & Motivation
Explain the five operational bottlenecks in virtual/online service centers—token sequence races under concurrent arrivals, head-of-line blocking across disparate task durations, priority inversion, unsafe shared-queue polling, and lack of real-time wait projections—and show how each maps cleanly to a core Java mechanism.

### Slide 3 — Requirements Traceability Matrix
Walk through FR1–FR5:
- **FR1**: `ServiceCounter`, `CounterStatus`, `ServiceCategory`, `CounterService`
- **FR2**: `ServiceRequest`, `ServiceToken`, `TokenAllocator`, `TokenService`
- **FR3**: `QueueManager`, `TokenPriorityComparator`, `QueueDispatchMode`
- **FR4**: `CounterWorker`, `CustomerArrivalTask`, `SimulationEngine`
- **FR5**: `ReportService`, `FullSimulationReport`

### Slide 4 — Layered System Architecture
Show the 4-layer separation: Web UI / REST Server (`web/`, `TokenQueueWebServer`, `JsonUtil`) & CLI (`Main`, `TableFormatter`, `SampleDataSeeder`) -> Application Services (`CounterService`, `TokenService`, `ReportService`) -> Concurrency Engine (`SimulationEngine`, `CounterWorker`, `CustomerArrivalTask`, `QueueManager`, `TokenAllocator`) -> Domain Models & Checked Exceptions.

### Slide 5 — FR1: ServiceCounter & Deferred State Machine
Highlight how `ServiceCounter` validates IDs and multi-category `LinkedHashSet<ServiceCategory>` assignments, and explain why `requestStatusChange(PAUSED/CLOSED)` stores `pendingStatus` when the counter is `BUSY` so in-flight customers always complete cleanly.

### Slide 6 — FR2 & FR4: Synchronized Sequential Token Allocation
Explain how `TokenAllocator.allocateToken(...)` is `synchronized` and paired with `TokenService.submissionLock` using an acyclic lock hierarchy (`submissionLock -> TokenAllocator -> queueLock`) so 16+ concurrent arrival threads produce gap-free sequences `T-0001..T-0800` with zero deadlocks.

### Slide 7 — FR3: Category Queues (`HashMap`) & Priority Rules
Show `HashMap<ServiceCategory, Queue<ServiceToken>>` isolating all 5 service categories (`ACC`, `BIL`, `TEC`, `DOC`, `GEN`), backed by either `PriorityQueue` (`TokenPriorityComparator`: `VIP > SENIOR_CITIZEN > REGULAR` + sequence FIFO tie-breaker) or `LinkedList` (`STRICT_FIFO`), toggleable live.

### Slide 8 — FR4: Concurrent `Thread` / `Runnable` Workers & `wait()` / `notifyAll()`
Walk through `CounterWorker.run()`: acquiring tokens under `queueLock` (with `wait()` when idle or `PAUSED`), sleeping **outside** the lock for true parallel execution, completing tokens with `notifyAll()`, and handling interrupts via `handleInterruptedToken(..., requeue=true)`.

### Slide 9 — FR5: Java Stream Analytics & Min-Heap Wait Projections
Show how `ReportService` transforms point-in-time snapshots via `Stream` pipelines (`Collectors.groupingBy(..., HashMap::new, ...)`, `DoubleSummaryStatistics`) and runs a greedy min-heap slot simulation (`PriorityQueue<Double>`) to estimate clearance and next-token wait times across parallel open/busy counters.

### Slide 10 — Automated `--demo` Showcase
Present the live observed run from `./run.sh --demo`: 4 `ArrivalThread`s issuing 16 tokens, 6 `CounterWorker` threads processing concurrently (`C-05` initially `PAUSED`, leaving `DOC` unserviced until resumed to `OPEN`), and `C-04` serving `VIP -> SENIOR -> REGULAR`.

### Slide 11 — Verification & Automated Test Results
Summarize all 9 suites (898 assertions) verified via `./test.sh`, including the 800-token high-contention test, deferred pause test, interrupt re-queue test, Stream report math verification, and live Web Server REST API + frontend delivery test.

### Slide 12 — Summary & Run Commands
Provide quick commands (`./test.sh`, `./run-web.sh`, `./run.sh --demo`, `./run.sh`) and open for live walkthrough.

---

## Viva / Evaluator Q&A Prep

1. **Why use `synchronized` + `HashMap` instead of only `ConcurrentHashMap`?**
   - Compound invariants span multiple structures atomically (checking counter status, polling across multiple supported category queues, marking the token `SERVING`, transitioning counter to `BUSY`, and updating `activeTokensByCounter`), which require a shared monitor (`queueLock`) with `wait()`/`notifyAll()` condition signaling.
2. **How do you guarantee no deadlocks occur?**
   - Lock acquisition follows a strict DAG: `EngineLock -> QueueLock`, and `SubmissionLock -> TokenAllocator` / `SubmissionLock -> QueueLock`. Workers never acquire `SubmissionLock` or `TokenAllocator`, and `Thread.sleep` always executes outside `queueLock`.
3. **How do you prevent `ConcurrentModificationException` while reports run during live simulation?**
   - `QueueManager` returns detached snapshot copies (`snapshot()`) under `queueLock`, so `ReportService` runs Java Stream pipelines on immutable/detached snapshots.
4. **How is FIFO preserved inside the same priority tier?**
   - `TokenPriorityComparator` compares `priority.getRank()` first, and breaks ties using `Long.compare(first.getSequenceNumber(), second.getSequenceNumber())`.
