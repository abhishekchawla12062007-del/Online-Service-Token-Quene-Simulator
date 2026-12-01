# JAVA-P079: Online Service Token Queue Simulator

A multithreaded Java simulation engine with a built-in Web Dashboard (`HttpServer`), interactive CLI, and `--demo` runner for managing online service counters, synchronized sequential token allocation, category-based & priority-ordered waiting queues, concurrent worker threads, and Stream-powered analytics reports.

---

## Functional Requirements & Java Concept Mapping

| Functional Requirement | Java Concepts Used | Implementation |
|---|---|---|
| **1. Service Counter Management** | `OOP`, `Enum`, `HashMap` | Counters (`ServiceCounter`) hold unique IDs, one or more supported `ServiceCategory` values, and operating statuses (`OPEN`, `BUSY`, `PAUSED`, `CLOSED`) stored in a synchronized `HashMap<String, ServiceCounter>`. |
| **2. Sequential Token Generation** | `Synchronization`, `OOP` | `TokenAllocator.allocateToken(...)` synchronizes shared sequence state (`synchronized`) to guarantee strictly unique, monotonic token numbers (`T-0001`, `T-0002`, ...) even under multithreaded request bursts. |
| **3. Category & Priority Waiting Queues** | `Queue`, `HashMap`, `Comparator` | `QueueManager` maintains `HashMap<ServiceCategory, Queue<ServiceToken>>` backed by `PriorityQueue` (using `TokenPriorityComparator`: `VIP > SENIOR_CITIZEN > REGULAR` with FIFO sequence tie-breaking) or `LinkedList` (`STRICT_FIFO`), plus priority bucket views (`HashMap<TokenPriority, Queue<ServiceToken>>`). |
| **4. Concurrent Counter Processing** | `Thread`, `Runnable`, `Synchronization` | Each active counter runs on its own `Thread` (`CounterWorker implements Runnable`), pulling tokens via `wait()` / `notifyAll()` on `queueLock` without busy waiting, and `CustomerArrivalTask implements Runnable` simulates concurrent customer arrival threads. |
| **5. Counter, Queue & Service-Time Reports** | `Streams`, `HashMap` | `ReportService` uses Java `Stream` pipelines (`groupingBy`, `counting`, `averagingDouble`, `summarizingDouble`, `sorted`) and a min-heap slot projector to generate Counter-wise Completed Requests, Waiting Queue Lengths, and Estimated Service-Time reports. |

---

## Project Structure

```
JAVA-P079-TokenQueueSimulator/
├── src/com/tokenqueue/
│   ├── Main.java                             # Interactive CLI & --demo runner
│   ├── comparator/
│   │   └── TokenPriorityComparator.java      # Priority rank + FIFO sequence tie-breaker
│   ├── engine/
│   │   ├── TokenAllocator.java               # Synchronized shared token sequence generator
│   │   ├── QueueManager.java                 # Synchronized HashMap<ServiceCategory, Queue<ServiceToken>>
│   │   ├── CounterWorker.java                # Runnable counter simulation worker
│   │   ├── CustomerArrivalTask.java          # Runnable concurrent arrival producer
│   │   └── SimulationEngine.java             # Thread lifecycle orchestration
│   ├── exception/
│   │   ├── QueueSimulatorException.java
│   │   ├── DuplicateCounterException.java
│   │   ├── CounterNotFoundException.java
│   │   └── InvalidRequestException.java
│   ├── model/
│   │   ├── ServiceCategory.java
│   │   ├── CounterStatus.java
│   │   ├── TokenPriority.java
│   │   ├── TokenStatus.java
│   │   ├── QueueDispatchMode.java
│   │   ├── ServiceRequest.java
│   │   ├── ServiceToken.java
│   │   ├── ServiceCounter.java
│   │   └── SimulationEvent.java
│   ├── report/
│   │   ├── CounterReportRow.java
│   │   ├── QueueLengthReportRow.java
│   │   ├── ServiceTimeReportRow.java
│   │   ├── TokenWaitEstimate.java
│   │   └── FullSimulationReport.java
│   ├── service/
│   │   ├── CounterService.java
│   │   ├── TokenService.java
│   │   └── ReportService.java
│   ├── util/
│   │   ├── TableFormatter.java
│   │   └── SampleDataSeeder.java
│   └── web/
│       ├── TokenQueueWebServer.java          # Built-in Java HttpServer REST API & static host
│       └── JsonUtil.java                     # Zero-dependency JSON parser & serializer
├── web/
│   ├── index.html                            # Real-time Web Dashboard UI
│   ├── css/styles.css
│   └── js/app.js
├── tests/com/tokenqueue/
│   └── TokenQueueSimulatorTest.java          # 9 automated unit, concurrency, Stream & Web API suites
├── build.sh
├── run.sh
├── run-web.sh
├── test.sh
└── README.md
```

---

## Build, Test & Run

### 1. Compile the Project
```bash
./build.sh
```

### 2. Run Automated Tests (Unit, Contention, Threads, Streams & Web API)
```bash
./test.sh
```

### 3. Launch the Frontend Web Dashboard (Same Java Backend)
```bash
./run-web.sh          # Opens on http://localhost:8080 (or ./run-web.sh 9090)
# Or via Main:
./run.sh --web
```

### 4. Run the Automated Multithreaded Console Demo
```bash
./run.sh --demo
```

### 5. Run the Interactive Simulator CLI
```bash
./run.sh
```

---

## Presentation Materials

- **PowerPoint Deck (`.pptx`)**: `presentation/JAVA-P079-TokenQueueSimulator.pptx` (12 slides with architecture diagrams, code snippets, demo metrics & speaker notes)
- **Interactive Browser Slides**: `presentation/slides.html` (keyboard-navigable HTML deck)
- **Speaker Script & Q&A Guide**: `PRESENTATION_SLIDES.md`
"# Online-Service-Token-Quene-Simulator" 
