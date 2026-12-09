# PulsePrint

**Your body, drawn in light.**

PulsePrint is an iPhone creative experience that turns live camera-derived human signals into a unique visual artifact.

The camera is the sensor, not the output. PulsePrint is being designed to use signals such as pulse, breathing and blink timing to shape a piece in real time, then let the user keep and replay the result.

## Status

Early product definition and technical planning. PulsePrint is not yet a functional app or release. The current work is validating the output experience, SmartSpectra integration path, privacy behaviour and screen architecture before implementation.

## Principles

- Product-first, not contest-first.
- The output is the product; PulsePrint is not a vitals dashboard.
- Explicit camera consent.
- No medical diagnosis or treatment claims.
- No raw camera recording by PulsePrint.
- Quiet, production-quality native iOS UI.
- Real signal-driven output that can be demonstrated and verified.
- No API keys, OAuth configuration, signing credentials or personal data in the repository.

## Technology direction

- Swift and SwiftUI.
- iOS 17+.
- Presage SmartSpectra Swift SDK.
- CircleCI for iOS CI/builds.

The exact SDK release and authentication mode will be pinned and verified before implementation. A physical iPhone is required to prove live camera signals.

## Project documentation

The durable product and engineering decisions live under `skills/pulseprint/`.

- [Project skill and operating rules](skills/pulseprint/SKILL.md)
- [Current project status](skills/pulseprint/references/PROJECT-STATUS.md)
- [Product and output strategy](skills/pulseprint/references/PRODUCT.md)
- [Output direction comparison and recommendation](skills/pulseprint/references/OUTPUT-DIRECTION-OPTIONS.md) — proposal pending approval.
- [Draft screen architecture](skills/pulseprint/references/SCREEN-ARCHITECTURE.md)
- [Design direction](skills/pulseprint/references/DESIGN.md)
- [SmartSpectra iOS integration and privacy](skills/pulseprint/references/SMARTSPECTRA-IOS.md)
- [Challenge requirements and compliance](skills/pulseprint/references/CHALLENGE.md)
- [Delivery and testing plan](skills/pulseprint/references/DELIVERY.md)
- [TWXstars mobile engineering reference](skills/pulseprint/references/TWXSTARS-ENGINEERING-REFERENCE.md)

See `AGENTS.md` before contributing. Do not treat draft architecture or proposed mappings as implemented functionality.
