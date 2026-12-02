import Foundation

enum TimerLogic {
  private static let scaleOriginal: CGFloat = 6
  private static let scaleActual: CGFloat = 3

  // MARK: - Progress Scale Conversion

  static func convertProgressToScale(_ progress: CGFloat, minutes: CGFloat) -> CGFloat {
    if minutes <= 60 {
      if progress <= scaleOriginal / 60 {
        return progress / (scaleOriginal / scaleActual)
      }
      return (progress * 60 - scaleOriginal + scaleActual) / (60 - scaleActual)
    }
    return progress
  }

  static func invertProgressToScale(_ progress: CGFloat, minutes: CGFloat) -> CGFloat {
    if minutes > 60 {
      return progress
    }

    if progress <= scaleActual / 60 {
      return progress * (scaleOriginal / scaleActual)
    }
    return (progress * (60 - scaleActual) - scaleActual + scaleOriginal) / 60
  }

  // MARK: - Stopwatch (count up)

  static let maxStopwatchSeconds: CGFloat = 999 * 60

  /// Whole seconds elapsed between `start` and `now`, clamped to `0...maxStopwatchSeconds`.
  static func stopwatchSeconds(since start: Date, now: Date = Date()) -> CGFloat {
    min(maxStopwatchSeconds, max(0, round(now.timeIntervalSince(start))))
  }

  /// The ring sweeps once per hour while counting up.
  static func stopwatchProgress(seconds: CGFloat) -> CGFloat {
    seconds.truncatingRemainder(dividingBy: 3600) / 3600
  }

  // MARK: - Display Strings

  static func minutesDisplayString(seconds: CGFloat) -> String {
    if seconds < 60 {
      return "\(Int(seconds))\""
    }
    return "\(Int(floor(seconds / 60)))'"
  }

  static func secondsDisplayString(seconds: CGFloat) -> String {
    if seconds < 60 {
      return ""
    }
    return "\(Int(seconds.truncatingRemainder(dividingBy: 60)))\""
  }

  static func badgeString(minutes: Int, seconds: Int) -> String {
    String(format: "%02d:%02d", minutes, seconds)
  }

  // MARK: - Keyboard Input

  struct DigitInputResult: Sendable {
    let seconds: CGFloat
    let accepted: Bool
  }

  static func processDigitInput(
    digit: Int,
    currentSeconds: CGFloat,
    currentMinutes: CGFloat,
    totalSeconds: CGFloat,
    inputSeconds: Bool
  ) -> DigitInputResult {
    var newSeconds: CGFloat

    if inputSeconds {
      if currentSeconds < 6 || currentMinutes == 0 {
        newSeconds = currentMinutes * 60 + currentSeconds * 10 + CGFloat(digit)
      } else {
        newSeconds = totalSeconds
      }
    } else {
      newSeconds = currentMinutes * 600 + currentSeconds + CGFloat(digit) * 60
    }

    if newSeconds < 999 * 60 {
      return DigitInputResult(seconds: newSeconds, accepted: true)
    }
    return DigitInputResult(seconds: totalSeconds, accepted: false)
  }

  static func processBackspace(
    currentSeconds: CGFloat,
    currentMinutes: CGFloat,
    inputSeconds: Bool
  ) -> CGFloat {
    if inputSeconds {
      return currentMinutes * 60 + floor(currentSeconds / 10)
    }
    return floor(currentMinutes / 10) * 60 + currentSeconds
  }

  // MARK: - Accessibility

  static func accessibilityStatus(
    seconds: CGFloat,
    isRunning: Bool,
    isPaused: Bool,
    countingUp: Bool
  ) -> String {
    let totalSeconds = Int(seconds)
    let timeDescription = accessibilityTimeDescription(minutes: totalSeconds / 60, seconds: totalSeconds % 60)

    if countingUp {
      if isPaused { return "Paused at \(timeDescription)" }
      return isRunning ? "\(timeDescription) elapsed" : timeDescription
    }
    if seconds <= 0, !isRunning { return "Ready" }
    if isPaused { return "Paused at \(timeDescription)" }
    return isRunning ? "\(timeDescription) remaining" : timeDescription
  }

  static func accessibilityTimeDescription(minutes: Int, seconds: Int) -> String {
    if minutes > 0, seconds > 0 {
      return "\(minutes) minutes \(seconds) seconds"
    }
    if minutes > 0 {
      return "\(minutes) minutes"
    }
    return "\(seconds) seconds"
  }

  // MARK: - Sound

  static func soundFilename(forIndex index: Int) -> String? {
    switch index {
    case -1:
      return nil

    case 0:
      return "alert-sound"

    case 1:
      return "alert-sound-2"

    case 2:
      return "alert-sound-3"

    default:
      return "alert-sound"
    }
  }
}
