# PortSentinel — Flutter Web Frontend Implementation Plan

## Project Overview

This is the **frontend half** of PortSentinel — a Flutter Web dashboard that consumes the FastAPI backend (already built) to discover devices on a local network and display vulnerability scan results as a security dashboard. This is a portfolio piece; the two repos communicate purely over HTTP using a fixed JSON contract.

Backend is complete and lives in a separate repo (`vigilantnet-backend`). This plan covers the frontend only.

## Tech Stack

- **Flutter Web**, CanvasKit renderer (better animation/chart rendering; SEO tradeoff is irrelevant for this project since it's a demo, not a content site)
- **flutter_riverpod** — state management
- **dio** — HTTP client (interceptor handles the `X-API-Key` header automatically)
- **go_router** — navigation between the 3 screens
- **fl_chart** — risk breakdown pie/bar chart
- **google_fonts** — Space Grotesk (display), Inter (body), IBM Plex Mono (technical data: IPs, ports, terminal log)
- Custom `CustomPainter` widgets for the signature radar-sweep animation — no Lottie or pre-made animation packages, kept custom and thematic

## Design System

**Palette** (reused from the developer's existing portfolio identity, appropriate here since this is a security tool and a dark/terminal aesthetic suits the subject matter):
- Background: near-black (`#0A0E0F`)
- Accent: phosphor-teal (`#2DD4BF`-range)
- Risk colors: Critical `#DC2626`, High `#F97316`, Medium `#EAB308`, Low `#22C55E`, Info `#3B82F6`

**Type:**
- Space Grotesk — headings, screen titles
- Inter — body text, labels
- IBM Plex Mono — IPs, ports, hostnames, terminal log lines (reinforces the "real tool" feel)

**Signature element:** a radar-sweep animation during device discovery — a rotating sweep line over a circular grid, with discovered devices "pinging" onto the display as they're found. This is the one bold visual moment; everything else stays disciplined and quiet around it.

**Scan-phase treatment:** a live-updating terminal-style log feed (monospace, teal-on-black) simulating scan output line by line, rather than a generic spinner — makes the 20–100 second wait feel active and authentic to real nmap output.

## Folder Structure

```
soc_dashboard_app/
├── lib/
│   ├── main.dart
│   ├── app.dart                       # MaterialApp + go_router setup
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   ├── models/
│   │   ├── device.dart
│   │   ├── discover_response.dart
│   │   ├── vulnerability.dart
│   │   └── scan_response.dart
│   ├── services/
│   │   └── api_client.dart            # dio setup, base URL, API key interceptor
│   ├── providers/
│   │   ├── discovery_provider.dart    # Riverpod state for /discover call
│   │   └── scan_provider.dart         # Riverpod state for /scan call
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── device_list_screen.dart
│   │   └── vulnerability_dashboard_screen.dart
│   └── widgets/
│       ├── radar_sweep.dart           # signature discovery animation (CustomPainter)
│       ├── terminal_log_feed.dart     # scan-phase animated log
│       ├── risk_pie_chart.dart        # fl_chart wrapper
│       ├── risk_badge.dart            # colored Critical/High/Medium/Low/Info pill
│       └── device_card.dart
├── pubspec.yaml
└── README.md
```

## Data Models (mirroring the backend's fixed JSON contract)

```dart
// device.dart
class Device {
  final String ip;
  final String hostname;
  final String status;

  Device({required this.ip, required this.hostname, required this.status});

  factory Device.fromJson(Map<String, dynamic> json) => Device(
    ip: json['ip'],
    hostname: json['hostname'],
    status: json['status'],
  );
}

// discover_response.dart
class DiscoverResponse {
  final String subnet;
  final String status;
  final double scanDurationSeconds;
  final List<Device> devicesFound;

  DiscoverResponse({
    required this.subnet,
    required this.status,
    required this.scanDurationSeconds,
    required this.devicesFound,
  });

  factory DiscoverResponse.fromJson(Map<String, dynamic> json) => DiscoverResponse(
    subnet: json['subnet'],
    status: json['status'],
    scanDurationSeconds: (json['scan_duration_seconds'] as num).toDouble(),
    devicesFound: (json['devices_found'] as List)
        .map((d) => Device.fromJson(d))
        .toList(),
  );
}

// vulnerability.dart
class Vulnerability {
  final int port;
  final String service;
  final String status;
  final String riskLevel;
  final String description;

  Vulnerability({
    required this.port,
    required this.service,
    required this.status,
    required this.riskLevel,
    required this.description,
  });

  factory Vulnerability.fromJson(Map<String, dynamic> json) => Vulnerability(
    port: json['port'],
    service: json['service'],
    status: json['status'],
    riskLevel: json['risk_level'],
    description: json['description'],
  );
}

// scan_response.dart
class ScanResponse {
  final String targetIp;
  final String status;
  final double scanDurationSeconds;
  final List<Vulnerability> vulnerabilitiesFound;

  ScanResponse({
    required this.targetIp,
    required this.status,
    required this.scanDurationSeconds,
    required this.vulnerabilitiesFound,
  });

  factory ScanResponse.fromJson(Map<String, dynamic> json) => ScanResponse(
    targetIp: json['target_ip'],
    status: json['status'],
    scanDurationSeconds: (json['scan_duration_seconds'] as num).toDouble(),
    vulnerabilitiesFound: (json['vulnerabilities_found'] as List)
        .map((v) => Vulnerability.fromJson(v))
        .toList(),
  );
}
```

## API Client

```dart
// api_client.dart
import 'package:dio/dio.dart';

class ApiClient {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String apiKey = 'changeme'; // move to a config/env approach later

  final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl))
    ..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['X-API-Key'] = apiKey;
        options.headers['Content-Type'] = 'application/json';
        return handler.next(options);
      },
    ));

  Future<DiscoverResponse> discover({String subnet = 'auto'}) async {
    final response = await _dio.post('/discover', data: {'subnet': subnet});
    return DiscoverResponse.fromJson(response.data);
  }

  Future<ScanResponse> scan(String target) async {
    final response = await _dio.post('/scan', data: {'target': target});
    return ScanResponse.fromJson(response.data);
  }
}
```

Error handling: catch `DioException` and branch on `error.response?.statusCode` to surface the 401/403/422/500 cases from the backend doc as clear, in-voice UI messages (not raw exception text) — e.g. 403 → "This target isn't on your local network, so scanning isn't allowed here."

## Screens

### 1. Home Screen
- App title/logo, brief one-line description of what the tool does
- Single primary action: "Scan Network" button
- On tap → navigate to Device List screen, which immediately triggers `/discover`

### 2. Device List Screen
- On entry: show the **radar sweep animation** (signature element) while `/discover` is in flight
- On response: sweep resolves into a list of device cards (IP, hostname, status dot), each discovered device "pinging" onto the radar as it resolves, then settling into a list below/beside it
- Tap a device → navigate to Vulnerability Dashboard, passing the selected IP, which immediately triggers `/scan`
- Handle empty state (no devices found) and error state (discovery failed) in the interface's own voice — explain what happened and what to try next, not a raw error dump

### 3. Vulnerability Dashboard Screen
- On entry: show the **terminal log feed** animation while `/scan` is in flight (this can take 20–100s per real backend timing, so the log feed matters for perceived responsiveness)
- On response:
  - Risk breakdown pie chart (fl_chart) — count of Critical/High/Medium/Low/Info
  - List of per-port cards below, each with a colored risk badge, port number + service (IBM Plex Mono), and the description text
  - Consider a "Scan again" action to re-trigger `/scan` on the same target

## Build Order (Phases)

1. **Phase 1 — Project setup + models.** `flutter create`, add packages, write the 4 data model classes above, verify they parse the exact sample JSON from the backend doc correctly (write a throwaway test or print statement against the real sample payloads).
2. **Phase 2 — API client + Riverpod providers.** Wire up `ApiClient`, build `discovery_provider.dart` and `scan_provider.dart` as `AsyncNotifier`s (or `FutureProvider.family` for the scan, since it's parameterized by target IP). Test against the running backend directly — no need for mock data since the backend already exists and works.
3. **Phase 3 — Theme.** Build out `app_colors.dart`, `app_text_styles.dart`, `app_theme.dart` per the design system above before touching screens, so every screen pulls from the same source of truth.
4. **Phase 4 — Home screen + navigation shell.** Get `go_router` working across all 3 routes with placeholder screens first (just enough to confirm navigation works end to end).
5. **Phase 5 — Device list screen + radar sweep.** Build the `CustomPainter` radar animation as its own isolated widget first (test it standalone with fake ping events), then wire it to real discovery state.
6. **Phase 6 — Vulnerability dashboard + terminal log feed + chart.** Build the terminal log widget standalone first (it can be a simulated/staged animation independent of real scan progress, since the backend doesn't stream partial results — it returns one JSON blob after the full scan completes). Then wire in `fl_chart` for the risk breakdown once real data is flowing.
7. **Phase 7 — Error/empty states + polish.** Handle all 4 backend error codes with clear in-voice messaging. Add reduced-motion consideration for the radar animation (respect `MediaQuery.disableAnimations`). Responsive check down to a reasonably narrow browser width.

## Important Technical Note on the Terminal Log Feed

The backend returns scan results as a **single JSON response after the full scan completes** — it does not stream live progress. So the "terminal log feed" during the scan phase is necessarily a **simulated/staged animation** (fake lines appearing on a timer) running concurrently with the real HTTP request, not literally reflecting real-time scan internals. This is a legitimate and common UX pattern (it's honest in spirit — a scan really is happening, the log just isn't a literal packet-level readout) but worth being clear-eyed about when explaining the project, including to anyone reviewing the code: the log content is illustrative, the wait time and completion are real.

## Open Questions / Decisions Still to Make

- Exact wording/pacing for the simulated terminal log lines during scan
- Whether to add a manual "enter target IP" option on the home screen (bypassing discovery) — previously flagged as undecided
- Whether risk cards should be expandable/collapsible for longer descriptions, or always fully shown
- Deployment target for the finished Flutter Web build (not decided yet — GitHub Pages, Vercel, or just documented as "run locally" for portfolio purposes)
