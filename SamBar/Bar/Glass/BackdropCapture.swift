import AppKit
import Observation
import OSLog
import ScreenCaptureKit

/// Captures the strip of screen behind each bar for SamBar Glass.
///
/// One ScreenCaptureKit stream per display records only the bar's own area,
/// excluding SamBar's windows, at one pixel per point and at most 30 fps.
/// ScreenCaptureKit only delivers a frame when that area actually changes,
/// so a still desktop costs nothing.
@MainActor
final class BackdropCapture {
    struct Request: Equatable {
        let isEnabled: Bool
        let barHeight: CGFloat
        let hasPermission: Bool
    }

    private var feeds: [CGDirectDisplayID: BackdropFeed] = [:]
    private var streams: [CGDirectDisplayID: (stream: SCStream, receiver: FrameReceiver)] = [:]
    private let queue = DispatchQueue(label: "com.samb.SamBar.backdrop", qos: .userInteractive)
    private var current: Request?

    func feed(for display: CGDirectDisplayID) -> BackdropFeed {
        if let feed = feeds[display] { return feed }
        let feed = BackdropFeed()
        feeds[display] = feed
        return feed
    }

    /// Starts, restarts or stops the streams to match `request`.
    func apply(_ request: Request) async {
        current = request
        await stopAll()
        guard request.isEnabled, request.hasPermission, request.barHeight > 0 else { return }
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            let ownApps = content.applications.filter { $0.processID == ProcessInfo.processInfo.processIdentifier }
            for display in content.displays {
                try await start(display: display, excluding: ownApps, barHeight: request.barHeight)
            }
        } catch {
            Logger.system.error("Backdrop capture failed to start: \(error)")
        }
    }

    /// Restarts with the last request, e.g. after the screens change.
    func restart() async {
        if let current { await apply(current) }
    }

    private func start(display: SCDisplay, excluding apps: [SCRunningApplication], barHeight: CGFloat) async throws {
        let id = display.displayID
        let filter = SCContentFilter(display: display, excludingApplications: apps, exceptingWindows: [])
        let configuration = SCStreamConfiguration()
        let height = barHeight.rounded(.up)
        configuration.sourceRect = CGRect(
            x: 0,
            y: CGFloat(display.height) - height,
            width: CGFloat(display.width),
            height: height
        )
        configuration.width = display.width
        configuration.height = Int(height)
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 30)
        configuration.showsCursor = false
        configuration.queueDepth = 3
        configuration.pixelFormat = kCVPixelFormatType_32BGRA

        let feed = feed(for: id)
        feed.size = CGSize(width: CGFloat(display.width), height: height)
        let receiver = FrameReceiver { [weak feed] image in
            Task { @MainActor in feed?.image = image }
        } onStop: { [weak self] in
            Task { @MainActor in await self?.restart() }
        }
        let stream = SCStream(filter: filter, configuration: configuration, delegate: receiver)
        try stream.addStreamOutput(receiver, type: .screen, sampleHandlerQueue: queue)
        try await stream.startCapture()
        streams[id] = (stream, receiver)
    }

    private func stopAll() async {
        let running = streams.values.map(\.stream)
        streams.removeAll()
        for stream in running {
            try? await stream.stopCapture()
        }
        for feed in feeds.values {
            feed.image = nil
        }
    }
}
