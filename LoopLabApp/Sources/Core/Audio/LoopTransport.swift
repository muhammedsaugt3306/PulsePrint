import Foundation
import LoopLabCore

enum LoopTransportError: Error, Equatable {
    case invalidConfiguration
}

struct LoopTransportConfiguration: Equatable, Sendable {
    let bars: Int
    let tempoBPM: Double
    let meterNumerator: Int
    let meterDenominator: Int
    let sampleRate: Double
    let frameCount: Int64

    init(
        composition: Composition,
        sampleRate: Double,
        frameCount: Int
    ) throws {
        guard composition.bars > 0,
              composition.tempoBPM.isFinite,
              composition.tempoBPM > 0,
              composition.meterNumerator > 0,
              composition.meterDenominator > 0,
              sampleRate.isFinite,
              sampleRate > 0,
              frameCount > 0 else {
            throw LoopTransportError.invalidConfiguration
        }

        let quarterNotesPerBar =
            Double(composition.meterNumerator)
            * (4.0 / Double(composition.meterDenominator))
        let expectedDuration =
            Double(composition.bars)
            * quarterNotesPerBar
            * (60.0 / composition.tempoBPM)
        let expectedFrameCount = expectedDuration * sampleRate

        guard expectedFrameCount.isFinite,
              abs(expectedFrameCount - Double(frameCount)) <= 1.0 else {
            throw LoopTransportError.invalidConfiguration
        }

        bars = composition.bars
        tempoBPM = composition.tempoBPM
        meterNumerator = composition.meterNumerator
        meterDenominator = composition.meterDenominator
        self.sampleRate = sampleRate
        self.frameCount = Int64(frameCount)
    }

    func frame(atBarBoundary boundary: Int) -> Int64 {
        let clampedBoundary = min(max(boundary, 0), bars)
        return Int64(
            (
                Double(frameCount)
                * Double(clampedBoundary)
                / Double(bars)
            ).rounded()
        )
    }

    func frame(atStepBoundary boundary: Int, inBar bar: Int) -> Int64 {
        let clampedBar = min(max(bar, 0), bars - 1)
        let clampedBoundary = min(max(boundary, 0), Composition.stepsPerBar)
        let barStart = frame(atBarBoundary: clampedBar)
        let barEnd = frame(atBarBoundary: clampedBar + 1)
        let barFrameCount = max(barEnd - barStart, 1)

        return barStart + Int64(
            (
                Double(barFrameCount)
                * Double(clampedBoundary)
                / Double(Composition.stepsPerBar)
            ).rounded()
        )
    }
}

struct LoopTransportPosition: Equatable, Sendable {
    let loopIteration: Int64
    let barIndex: Int
    let beatIndex: Int
    let stepIndex: Int
    let sampleTimeWithinLoop: Int64
    let loopProgress: Double
    let barProgress: Double
    let beatProgress: Double
    let stepProgress: Double
    let framesUntilNextBar: Int64
}

enum LoopTransportProjector {
    static func position(
        sampleTime: Int64,
        configuration: LoopTransportConfiguration
    ) -> LoopTransportPosition {
        let absoluteSampleTime = max(sampleTime, 0)
        let frameCount = configuration.frameCount
        let loopIteration = absoluteSampleTime / frameCount
        let sampleTimeWithinLoop = absoluteSampleTime % frameCount

        let barIndex = index(
            containing: sampleTimeWithinLoop,
            count: configuration.bars
        ) { boundary in
            configuration.frame(atBarBoundary: boundary)
        }

        let barStart = configuration.frame(atBarBoundary: barIndex)
        let barEnd = configuration.frame(atBarBoundary: barIndex + 1)
        let barFrameCount = max(barEnd - barStart, 1)
        let sampleWithinBar = sampleTimeWithinLoop - barStart

        let beatIndex = index(
            containing: sampleWithinBar,
            count: configuration.meterNumerator
        ) { boundary in
            Int64(
                (
                    Double(barFrameCount)
                    * Double(boundary)
                    / Double(configuration.meterNumerator)
                ).rounded()
            )
        }

        let beatStart = Int64(
            (
                Double(barFrameCount)
                * Double(beatIndex)
                / Double(configuration.meterNumerator)
            ).rounded()
        )
        let beatEnd = Int64(
            (
                Double(barFrameCount)
                * Double(beatIndex + 1)
                / Double(configuration.meterNumerator)
            ).rounded()
        )
        let beatFrameCount = max(beatEnd - beatStart, 1)
        let sampleWithinBeat = sampleWithinBar - beatStart

        let stepIndex = index(
            containing: sampleWithinBar,
            count: Composition.stepsPerBar
        ) { boundary in
            configuration.frame(atStepBoundary: boundary, inBar: barIndex) - barStart
        }
        let stepStart = configuration.frame(atStepBoundary: stepIndex, inBar: barIndex)
        let stepEnd = configuration.frame(atStepBoundary: stepIndex + 1, inBar: barIndex)
        let stepFrameCount = max(stepEnd - stepStart, 1)
        let sampleWithinStep = sampleTimeWithinLoop - stepStart

        return LoopTransportPosition(
            loopIteration: loopIteration,
            barIndex: barIndex,
            beatIndex: beatIndex,
            stepIndex: stepIndex,
            sampleTimeWithinLoop: sampleTimeWithinLoop,
            loopProgress: fraction(sampleTimeWithinLoop, over: frameCount),
            barProgress: fraction(sampleWithinBar, over: barFrameCount),
            beatProgress: fraction(sampleWithinBeat, over: beatFrameCount),
            stepProgress: fraction(sampleWithinStep, over: stepFrameCount),
            framesUntilNextBar: max(barEnd - sampleTimeWithinLoop, 1)
        )
    }

    private static func index(
        containing frame: Int64,
        count: Int,
        boundaryFrame: (Int) -> Int64
    ) -> Int {
        guard count > 1 else { return 0 }

        for candidate in 0..<(count - 1) {
            if frame < boundaryFrame(candidate + 1) {
                return candidate
            }
        }

        return count - 1
    }

    private static func fraction(_ numerator: Int64, over denominator: Int64) -> Double {
        guard denominator > 0 else { return 0 }
        return min(max(Double(numerator) / Double(denominator), 0), 1)
    }
}
