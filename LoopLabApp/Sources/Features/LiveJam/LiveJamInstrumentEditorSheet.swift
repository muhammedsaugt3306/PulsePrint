import SwiftUI
import LoopLabCore

struct LiveJamInstrumentEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var audioController: LiveJamAudioController
    let track: InstrumentTrack
    let paletteID: SoundPaletteID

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
                VStack(alignment: .leading, spacing: 20) {
                    voicePatterns

                    if track == .percussion {
                        drumPatternSelector
                    } else if track == .keys {
                        keysPhraseSelector
                    } else if track == .bass {
                        bassPhraseSelector
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)
                .padding(.bottom, 28)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .accessibilityIdentifier("liveJam.editor.scroll")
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
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var voicePatterns: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(voices) { voice in
                LiveJamVoicePatternLane(
                    voice: voice,
                    events: audioController.patternEvents(for: voice),
                    currentStep: audioController.transportPosition?.stepIndex
                )
            }
        }
    }

    private var drumPatternSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pattern")
                .font(.headline)
                .foregroundStyle(LoopLabTheme.primaryText)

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
        .foregroundStyle(selected ? Color.white : LoopLabTheme.interactiveBlue)
        .background(
            selected ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) drum pattern")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.pattern.\(identifier)")
    }

    private var keysPhraseSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Phrase")
                .font(.headline)
                .foregroundStyle(LoopLabTheme.primaryText)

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
        .foregroundStyle(selected ? Color.white : LoopLabTheme.interactiveBlue)
        .background(
            selected ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(arrangement.title) Bass phrase")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.bassPhrase.\(arrangement.rawValue)")
    }

    @ViewBuilder
    private func arrangementOptions<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 8, content: content)
        } else {
            HStack(spacing: 8, content: content)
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
        .foregroundStyle(selected ? Color.white : LoopLabTheme.interactiveBlue)
        .background(
            selected ? LoopLabTheme.actionBlue : LoopLabTheme.brandTint,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .disabled(audioController.state != .playing && audioController.state != .paused)
        .accessibilityLabel("\(title) Keys phrase")
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityIdentifier("liveJam.phrase.\(identifier)")
    }
}
