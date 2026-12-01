import CoreMedia
import OSLog
import ScreenCaptureKit
import VideoToolbox

/// Turns ScreenCaptureKit sample buffers into `CGImage`s on the capture queue.
/// Holds nothing but its callbacks, so it is safely shareable across threads.
final class FrameReceiver: NSObject, SCStreamOutput, SCStreamDelegate, Sendable {
    private let onFrame: @Sendable (CGImage) -> Void
    private let onStop: @Sendable () -> Void

    init(onFrame: @escaping @Sendable (CGImage) -> Void, onStop: @escaping @Sendable () -> Void) {
        self.onFrame = onFrame
        self.onStop = onStop
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, Self.isCompleteFrame(sampleBuffer), let pixels = sampleBuffer.imageBuffer else { return }
        var image: CGImage?
        unsafe VTCreateCGImageFromCVPixelBuffer(pixels, options: nil, imageOut: &image)
        if let image { onFrame(image) }
    }

    func stream(_ stream: SCStream, didStopWithError error: any Error) {
        Logger.system.error("Backdrop capture stopped: \(error)")
        onStop()
    }

    /// ScreenCaptureKit also delivers "idle" buffers when nothing changed; only
    /// complete frames carry new pixels.
    private static func isCompleteFrame(_ buffer: CMSampleBuffer) -> Bool {
        let attachments = CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false)
        guard
            let info = (attachments as? [[SCStreamFrameInfo: Any]])?.first,
            let raw = info[.status] as? Int,
            let status = SCFrameStatus(rawValue: raw)
        else { return false }
        return status == .complete
    }
}
