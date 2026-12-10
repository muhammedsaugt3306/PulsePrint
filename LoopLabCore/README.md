# LoopLabCore

A platform-independent Swift package for Loop Lab's signal interpretation and constrained composition model.

This first prototype is deliberately not an audio renderer and does not include SmartSpectra. It lets us test musical rules, signal confidence/freshness gates, expression-command deduplication and deterministic arrangement before connecting camera capture or AVAudioEngine.

Synthetic signal fixtures are for unit tests only. They are not live Presage data and must never be presented as contest proof.

Run tests with: swift test
