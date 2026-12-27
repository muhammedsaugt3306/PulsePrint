import SwiftUI
import LoopLabCore

struct LiveJamInstrumentEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var audioController: LiveJamAudioController
    let track: InstrumentTrack
    let paletteID: SoundPaletteID
    @Bindable var sensingService: SmartSpectraSensingService
    let mode: LiveJamMode

    private var selectedPalette: SoundPaletteDefinition? {
        SoundPaletteDefinition.definition(for: paletteID)
    }

    private var activeVoices: Set<InstrumentVoice> {
        Set((audioController.activeComposition?.events ?? []).compactMap { event in
            guard event.track == track else { return nil }
            return event.voice ?? InstrumentVoice.legacyVoice(for: event.midiNote, track: event.track)
        })
    }

    private var voices: [InstrumentVoice] {
        guard let selectedPalette, selectedPalette.isPlayable else { return [] }
        switch track {
        case .percussion:
            return selectedPalette.percussionVoices
        case .bass:
            return selectedPalette.bassVoices.filter { activeVoices.contains($0) }
        case .keys:
            return selectedPalette.keysVoices.filter { activeVoices.contains($0) }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    if track == .percussion {
                        drumPatternSelector
                    } else if track == .keys {
                        keysPhraseSelector
                    } else if track == .bass {
                        bassPhraseSelector
                    }
                    voicePatterns
                    if mode == .sensing { signalSource }
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)
                .padding(.bottom, 28)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .accessibilityIdentifier("liveJam.editor.scroll")
            .safeAreaInset(edge: .bottom, spacing: 0) {
                mixingControls
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(AccessibleSemanticColors.background(for: colorScheme))
            }
            .background(AccessibleSemanticColors.background(for: colorScheme))
            .navigationTitle(track.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("liveJam.editor.done")
                }
            }
        }
        .presentationDetents(track == .percussion || dynamicTypeSize.isAccessibilitySize ? [.large] : [.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var trackAudible: Bool {
        !audioController.isTrackMuted(track)
            && (audioController.soloedTrack == nil || audioController.isTrackSoloed(track))
    }

    private var mixingControls: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 8) { muteButton; soloButton }
            } else {
                HStack(spacing: 10) { muteButton; soloButton }
            }
        }
    }

    private var mixingEnabled: Bool {
        audioController.state == .playing || audioController.state == .paused
    }

    private var muteButton: some View {
        let muted = audioController.isTrackMuted(track)
        return Button {
            audioController.toggleMute(track)
        } label: {
            Text(muted ? "Unmute" : "Mute")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(muted ? Color.white : LoopLabTheme.interactiveBlue)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.vertical, 3)
                .background(muted ? LoopLabTheme.actionBlue : LoopLabTheme.secondarySurface,
                            in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(LoopLabPressButtonStyle())
        .disabled(!mixingEnabled)
        .accessibilityLabel(muted ? "Unmute \(track.displayName)" : "Mute \(track.displayName)")
        .accessibilityValue(muted ? "Muted" : "Not muted")
        .accessibilityIdentifier("liveJam.mute.\(track.rawValue)")
    }

    private var soloButton: some View {
        let soloed = audioController.isTrackSoloed(track)
        return Button {
            audioController.toggleSolo(track)
        } label: {
            Text(soloed ? "Unsolo" : "Solo")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(soloed ? Color.white : LoopLabTheme.interactiveBlue)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.vertical, 3)
                .background(soloed ? LoopLabTheme.actionBlue : LoopLabTheme.secondarySurface,
                            in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(LoopLabPressButtonStyle())
        .disabled(!mixingEnabled)
        .accessibilityLabel(soloed ? "Unsolo \(track.displayName)" : "Solo \(track.displayName)")
        .accessibilityValue(soloed ? "Soloed" : "Not soloed")
        .accessibilityIdentifier("liveJam.solo.\(track.rawValue)")
    }

    private var signalSource: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let source = liveSource(at: context.date.timeIntervalSince1970)
            VStack(alignment: .leading, spacing: 10) {
                Divider()
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(source.name)
                        Text(source.value)
                    }
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(source.name)
                        Spacer(minLength: 0)
                        Text(source.value).multilineTextAlignment(.trailing)
                    }
                }
            }
            .font(.subheadline)
            .foregroundStyle(LoopLabTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        }
    }

    private func liveSource(at now: TimeInterval) -> (name: String, value: String) {
        let snapshot = sensingService.latestSnapshot()
        let running = sensingService.phase == .running
        switch track {
        case .percussion:
            let ready = running && snapshot.validation?.blocks(.pulseRate) == false
                && snapshot.pulseRate?.value.isFinite == true
                && snapshot.pulseRate?.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) == true
            return ("Pulse", ready ? "Live · \(audioController.drumPatternLabel)" : "Waiting")
        case .bass:
            let ready = running && snapshot.validation?.blocks(.abdomenBreathing) == false
                && audioController.abdomenTraceStatus == .ready
                && audioController.lastProcessedAbdomenTraceTimestamp.map { now >= $0 && now - $0 <= 1.5 } == true
            return ("Abdomen", ready ? "Live · \(audioController.bassPhraseLabel)" : "Waiting")
        case .keys:
            let breathReady = running && snapshot.validation?.blocks(.breathingRate) == false
                && snapshot.breathingRate?.value.isFinite == true
                && snapshot.breathingRate?.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) == true
            let chestReady = breathReady && snapshot.validation?.blocks(.chestBreathing) == false
                && audioController.chestTraceStatus == .ready
                && audioController.lastProcessedChestTraceTimestamp.map { now >= $0 && now - $0 <= 1.5 } == true
            return (chestReady ? "Breath & chest" : "Breath",
                    breathReady ? "Live · \(audioController.keysEnergyLabel)" : "Waiting")
        }
    }

    private var voicePatterns: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(voices) { voice in
                LiveJamVoicePatternLane(
                    voice: voice,
                    events: audioController.patternEvents(for: voice),
                    currentStep: trackAudible && audioController.state == .playing ? audioController.transportPosition?.stepIndex : nil,
                    isAudible: trackAudible
                )
            }
        }
    }

    private var drumPatternSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            arrangementOptions {
                patternButton(.sparse, title: "Light", identifier: "sparse")
                patternButton(.steady, title: "Steady", identifier: "steady")
                patternButton(.driving, title: "Full", identifier: "driving")
            }
        }
        .padding(.top, 4)
    }

    private func patternButton(
        _ density: GrooveDensity,
        title: String,
        identifier: String
    ) -> some View {
        let selected = audioController.activePulseDensity == density
        return Button {
            guard !selected else { return }
            audioController.selectDrumPattern(density)
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.97))
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .foregroundStyle(selected ? Color.white : LoopLabTheme.primaryText)
        .background(
            selected ? LoopLabTheme.actionBlue : Color.clear,
            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) drum pattern")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.pattern.\(identifier)")
    }

    private var keysPhraseSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            arrangementOptions {
                phraseButton(.soft, title: "Soft", identifier: "soft")
                phraseButton(.open, title: "Open", identifier: "open")
                phraseButton(.lifted, title: "Lifted", identifier: "lifted")
            }
        }
        .padding(.top, 4)
    }

    private var bassPhraseSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Phrase")
                .font(.headline)
                .foregroundStyle(LoopLabTheme.primaryText)
            arrangementOptions {
                ForEach(BassArrangement.allCases, id: \.self) { arrangement in
                    bassPhraseButton(arrangement)
                }
            }
        }
        .padding(.top, 4)
    }

    private func bassPhraseButton(_ arrangement: BassArrangement) -> some View {
        let selected = audioController.activeBassArrangement == arrangement
        return Button {
            audioController.selectBassArrangement(arrangement)
        } label: {
            Text(arrangement.title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.97))
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .foregroundStyle(selected ? Color.white : LoopLabTheme.primaryText)
        .background(
            selected ? LoopLabTheme.actionBlue : Color.clear,
            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(arrangement.title) Bass phrase")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.bassPhrase.\(arrangement.rawValue)")
    }

    @ViewBuilder
    private func arrangementOptions<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 3, content: content)
                .padding(3)
                .background(LoopLabTheme.secondarySurface, in: RoundedRectangle(cornerRadius: 11))
        } else {
            HStack(spacing: 3, content: content)
                .padding(3)
                .background(LoopLabTheme.secondarySurface, in: RoundedRectangle(cornerRadius: 11))
        }
    }

    private func phraseButton(
        _ arrangement: KeysArrangement,
        title: String,
        identifier: String
    ) -> some View {
        let selected = audioController.activeKeysArrangement == arrangement
        return Button {
            guard !selected else { return }
            audioController.selectKeysArrangement(arrangement)
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(LoopLabPressButtonStyle(pressedScale: 0.97))
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .foregroundStyle(selected ? Color.white : LoopLabTheme.primaryText)
        .background(
            selected ? LoopLabTheme.actionBlue : Color.clear,
            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) Keys phrase")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.phrase.\(identifier)")
    }
}
