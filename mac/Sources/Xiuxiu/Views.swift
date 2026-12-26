import AppKit
import AVFoundation
import SwiftUI

/// Ventana flotante que no roba el foco: el cursor sigue en tu app.
final class OverlayPanel {
    private let panel: NSPanel

    init(session: SessionController) {
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 360, height: 190),
                        styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
                        backing: .buffered, defer: true)
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.contentView = NSHostingView(rootView: OverlayView(s: session))
    }

    func show() {
        guard !panel.isVisible else { return }
        if let f = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: f.maxX - 380, y: f.maxY - 210))
        }
        panel.orderFrontRegardless()
    }

    func hide() { panel.orderOut(nil) }
}

struct MouthMeter: View {
    let opening: Float
    var body: some View {
        ProgressView(value: Double(min(max(opening * 2.5, 0), 1)))
    }
}

struct OverlayView: View {
    @ObservedObject var s: SessionController

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle().fill(s.phase == .reading ? Color.red : Color.gray).frame(width: 10, height: 10)
                Text("Xiuxiu").font(.headline)
                Spacer()
                Button { s.cancel() } label: { Image(systemName: "xmark") }.buttonStyle(.plain)
            }
            switch s.phase {
            case .reading:
                Text(s.hint).font(.callout)
                MouthMeter(opening: s.opening)
                Text("⌃⌥Espai acaba · ⌃⌥X cancel·la").font(.caption).foregroundStyle(.secondary)
            case .thinking:
                Text("Interpretant…").font(.callout)
                ProgressView().controlSize(.small)
            case .draft:
                ForEach(Array(s.candidates.enumerated()), id: \.offset) { i, c in
                    Button { s.choose(i) } label: {
                        HStack {
                            Text("⌃⌥\(i + 1)").font(.caption.monospaced()).foregroundStyle(.secondary)
                            Text(c.text).fontWeight(i == 0 ? .semibold : .regular)
                            Spacer()
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
                Text("⌃⌥Espai escriu la primera · ⌃⌥X descarta").font(.caption).foregroundStyle(.secondary)
            case .message:
                Text(s.message).font(.callout).fixedSize(horizontal: false, vertical: true)
                if let text = s.pendingCopy {
                    Button("Copia «\(text)»") { s.copy(text) }
                }
            case .idle:
                EmptyView()
            }
        }
        .padding(14)
        .frame(width: 360, height: 190, alignment: .topLeading)
    }
}

/// Graba muestras de cada frase personal.
final class TrainingRecorder: ObservableObject {
    @Published var recordingID: UUID?
    @Published var hint = "Grava almenys 3 mostres per frase, amb llum i postura diferents."
    @Published var opening: Float = 0
    private var frames: [LipFrame] = []
    private let session: SessionController

    init(session: SessionController) { self.session = session }

    func toggle(_ phrase: Phrase) {
        if recordingID == phrase.id { stop(save: true) } else { start(phrase.id) }
    }

    private func start(_ id: UUID) {
        if recordingID != nil { stop(save: false) }
        guard session.phase == .idle || session.phase == .message else { return }
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
            AVCaptureDevice.requestAccess(for: .video) { _ in }
            hint = "Dona accés a la càmera i torna a prémer Grava."
            return
        }
        frames = []
        recordingID = id
        hint = "Mirant… articula la frase i prem Atura."
        session.recordingSink = { [weak self] frame, status in
            guard let self else { return }
            switch status {
            case .tracking: if let frame { self.frames.append(frame); self.opening = frame.opening }
            case .noFace: self.hint = "No et veig la boca."
            case .multipleFaces: self.hint = "Hi ha més d'una cara."
            }
        }
        do { try session.tracker.start() } catch { hint = "No trobo cap càmera."; stop(save: false) }
    }

    private func stop(save: Bool) {
        session.tracker.stop()
        session.recordingSink = nil
        if save, let id = recordingID {
            if let seq = Matcher.prepare(frames) {
                session.store.addSample(seq, to: id)
                hint = "Mostra desada."
            } else {
                hint = "No he vist prou moviment. Repeteix."
            }
        }
        recordingID = nil
        opening = 0
    }
}

struct TrainingView: View {
    @ObservedObject var store: PhraseStore
    @ObservedObject var rec: TrainingRecorder
    @State private var newText = ""
    @State private var warning: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Les meves frases").font(.title2.bold())
            Text("Escriu una frase, prem Grava, articula-la en silenci mirant la càmera i prem Atura. Després, a qualsevol app, prem ⌃⌥Espai, articula i torna a prémer ⌃⌥Espai.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                TextField("Ex.: Arribo en deu minuts", text: $newText).onSubmit(add)
                Button("Afegeix", action: add).disabled(newText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            HStack {
                Button("Afegeix les 100 frases recomanades") { store.addRecommended() }
                    .disabled(Recommended.catalan.allSatisfy { r in store.phrases.contains { $0.text == r } })
                Text("Grava només les que facis servir.").font(.caption).foregroundStyle(.secondary)
            }
            if let warning { Text(warning).font(.caption).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true) }
            List {
                ForEach(store.phrases) { p in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(p.text)
                            Text("\(p.samples.count) mostres").font(.caption)
                                .foregroundStyle(p.samples.count >= 3 ? Color.secondary : Color.orange)
                        }
                        Spacer()
                        Button(rec.recordingID == p.id ? "■ Atura" : "● Grava") { rec.toggle(p) }
                        Button("Esborra mostres") { store.clearSamples(p.id) }.disabled(p.samples.isEmpty)
                        Button { store.remove(p.id) } label: { Image(systemName: "trash") }
                    }
                }
            }
            HStack {
                if rec.recordingID != nil { MouthMeter(opening: rec.opening).frame(width: 120) }
                Text(rec.hint).font(.callout)
            }
        }
        .padding(20)
        .frame(minWidth: 580, minHeight: 440)
    }

    private func add() {
        let t = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        if let twin = Recommended.lookAlike(for: t, in: store.phrases.map(\.text)) {
            warning = "«\(t)» i «\(twin)» es veuen gairebé iguals als llavis. Xiuxiu les pot confondre: millor digues-ne una d'una altra manera."
        } else { warning = nil }
        store.add(t)
        newText = ""
    }
}
