import AVFoundation
import Vision

enum XiuxiuError: Error { case noCamera }

/// Un instante de la boca: geometría de los labios normalizada respecto a la cara.
struct LipFrame {
    var features: [Float]
    var opening: Float   // altura interior / anchura de la boca
}

/// Cámara sin audio + Apple Vision. Todo ocurre en memoria; no se guarda ninguna imagen.
final class LipTracker: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    enum Status: Equatable { case noFace, multipleFaces, tracking }

    /// Se llama en el hilo principal con cada cuadro analizado.
    var onFrame: ((LipFrame?, Status) -> Void)?

    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "work.aleph0.xiuxiu.camera")
    private let request = VNDetectFaceLandmarksRequest()
    private var configured = false

    func start() throws {
        if !configured { try configure() }
        queue.async { if !self.session.isRunning { self.session.startRunning() } }
    }

    func stop() {
        queue.async { if self.session.isRunning { self.session.stopRunning() } }
    }

    private func configure() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        if session.canSetSessionPreset(.hd1280x720) { session.sessionPreset = .hd1280x720 }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                ?? AVCaptureDevice.default(for: .video) else { throw XiuxiuError.noCamera }
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else { throw XiuxiuError.noCamera }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]
        output.setSampleBufferDelegate(self, queue: queue)
        guard session.canAddOutput(output) else { throw XiuxiuError.noCamera }
        session.addOutput(output)
        configured = true
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let handler = VNImageRequestHandler(cvPixelBuffer: pixels, orientation: .up, options: [:])
        var frame: LipFrame?
        var status = Status.noFace
        if (try? handler.perform([request])) != nil, let faces = request.results {
            if faces.count > 1 {
                status = .multipleFaces
            } else if let face = faces.first, let lm = face.landmarks,
                      let outer = lm.outerLips, let inner = lm.innerLips {
                frame = LipTracker.features(outer: outer.normalizedPoints, inner: inner.normalizedPoints)
                status = .tracking
            }
        }
        DispatchQueue.main.async { self.onFrame?(frame, status) }
    }

    static func features(outer: [CGPoint], inner: [CGPoint]) -> LipFrame {
        let all = outer + inner
        let n = CGFloat(max(all.count, 1))
        let cx = all.reduce(0) { $0 + $1.x } / n
        let cy = all.reduce(0) { $0 + $1.y } / n
        var f: [Float] = []
        f.reserveCapacity(all.count * 2 + 4)
        for p in all { f.append(Float(p.x - cx)); f.append(Float(p.y - cy)) }
        func span(_ ps: [CGPoint], x: Bool) -> Float {
            let v = ps.map { x ? $0.x : $0.y }
            return Float((v.max() ?? 0) - (v.min() ?? 0))
        }
        let width = span(outer, x: true), height = span(outer, x: false), innerHeight = span(inner, x: false)
        let opening = innerHeight / max(width, 0.001)
        f += [width, height, innerHeight, opening]
        return LipFrame(features: f, opening: opening)
    }
}
