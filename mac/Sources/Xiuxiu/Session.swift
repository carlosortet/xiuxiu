import AppKit
import AVFoundation

/// El ciclo de una frase: leer → borrador → escribir donde estaba el cursor.
final class SessionController: ObservableObject {
    enum Phase { case idle, reading, thinking, draft, message }

    @Published var phase: Phase = .idle
    @Published var hint = ""
    @Published var opening: Float = 0
    @Published var candidates: [Matcher.Candidate] = []
    @Published var message = ""
    @Published var pendingCopy: String?

    let store: PhraseStore
    let tracker: LipTracker
    /// Mientras se graban muestras, los cuadros van a la ventana de entrenamiento.
    var recordingSink: ((LipFrame?, LipTracker.Status) -> Void)?

    private var frames: [LipFrame] = []
    private var target: InsertTarget?
    private var limitTimer: Timer?
    private lazy var overlay = OverlayPanel(session: self)
    static let maxSeconds: TimeInterval = 8

    init(store: PhraseStore, tracker: LipTracker) {
        self.store = store
        self.tracker = tracker
        tracker.onFrame = { [weak self] f, s in self?.handle(f, s) }
    }

    func hotKey(_ id: HotKeyID) {
        switch (id, phase) {
        case (.main, .idle), (.main, .message): start()
        case (.main, .reading): finish()
        case (.main, .draft), (.alt1, .draft): choose(0)
        case (.alt2, .draft): choose(1)
        case (.alt3, .draft): choose(2)
        case (.cancel, _): cancel()
        default: break
        }
    }

    func start() {
        guard recordingSink == nil else { return show("Acaba abans la gravació de «Les meves frases».") }
        guard !store.trained.isEmpty else { return show("Primer grava les teves frases a 👄 › Les meves frases…") }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: break
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in DispatchQueue.main.async { if ok { self.start() } } }
            return
        default:
            return show("Xiuxiu necessita la càmera: Configuració del Sistema › Privacitat i seguretat › Càmera.")
        }
        target = TextInserter.captureTarget()
        frames = []
        candidates = []
        pendingCopy = nil
        opening = 0
        hint = "Engegant la càmera…"
        phase = .reading
        HotKeys.shared.setSessionKeys(true)
        overlay.show()
        do { try tracker.start() } catch { return show("No trobo cap càmera.") }
        limitTimer?.invalidate()
        limitTimer = Timer.scheduledTimer(withTimeInterval: Self.maxSeconds, repeats: false) { [weak self] _ in
            if self?.phase == .reading { self?.finish() }
        }
    }

    private func handle(_ frame: LipFrame?, _ status: LipTracker.Status) {
        if let sink = recordingSink { return sink(frame, status) }
        guard phase == .reading else { return }
        switch status {
        case .tracking: hint = "Et veig · articula la frase en silenci"
        case .noFace: hint = "No et veig la boca · apropa't o busca més llum"
        case .multipleFaces: hint = "Hi ha més d'una cara · pausa"
        }
        if let frame {
            frames.append(frame)
            opening = frame.opening
        }
    }

    func finish() {
        limitTimer?.invalidate()
        tracker.stop()
        phase = .thinking
        let captured = frames, trained = store.trained
        // El DTW puede tardar con muchas frases: fuera del hilo principal.
        DispatchQueue.global(qos: .userInitiated).async {
            let seq = Matcher.prepare(captured)
            let ranked = seq.map { Matcher.rank($0, phrases: trained) } ?? []
            let limit = Matcher.threshold(trained)
            DispatchQueue.main.async { self.present(seen: seq != nil, ranked: ranked, limit: limit) }
        }
    }

    private func present(seen: Bool, ranked: [Matcher.Candidate], limit: Float?) {
        guard phase == .thinking else { return }   // cancelado mientras pensaba
        guard seen else { return show("No he vist moviment de llavis. Torna-ho a provar.") }
        guard let best = ranked.first else { return show("No tinc mostres per comparar.") }
        if let limit, best.distance > limit {
            return show("No reconec aquesta frase. Repeteix-la o grava-la a «Les meves frases».")
        }
        candidates = Array(ranked.prefix(3))
        phase = .draft
    }

    func choose(_ i: Int) {
        guard phase == .draft, i < candidates.count else { return }
        let text = candidates[i].text
        guard let target else { return offerCopy(text, "No sé on era el cursor.") }
        switch TextInserter.insert(text, into: target) {
        case .inserted: close()
        case .changedTarget: offerCopy(text, "Has canviat de finestra o de camp; no he escrit res.")
        case .blocked(let why): offerCopy(text, "Aquí no escric (\(why)).")
        case .unsupported: offerCopy(text, "Aquesta app no accepta escriptura directa.")
        case .noPermission:
            TextInserter.promptTrust()
            offerCopy(text, "Activa Xiuxiu a Configuració › Privacitat i seguretat › Accessibilitat.")
        }
    }

    func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        close()
    }

    func cancel() {
        limitTimer?.invalidate()
        tracker.stop()
        close()
    }

    private func close() {
        phase = .idle
        pendingCopy = nil
        HotKeys.shared.setSessionKeys(false)
        overlay.hide()
    }

    private func offerCopy(_ text: String, _ why: String) {
        show(why)
        pendingCopy = text
    }

    private func show(_ text: String) {
        limitTimer?.invalidate()
        tracker.stop()
        message = text
        pendingCopy = nil
        phase = .message
        HotKeys.shared.setSessionKeys(true)
        overlay.show()
    }
}
