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
                Text("⌃⌥Espacio termina · ⌃⌥X cancela").font(.caption).foregroundStyle(.secondary)
            case .thinking:
                Text("Interpretando…").font(.callout)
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
                Text("⌃⌥Espacio escribe la primera · ⌃⌥X descarta").font(.caption).foregroundStyle(.secondary)
            case .message:
                Text(s.message).font(.callout).fixedSize(horizontal: false, vertical: true)
                if let text = s.pendingCopy {
                    Button("Copiar «\(text)»") { s.copy(text) }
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
    @Published var hint = "Graba al menos 3 muestras por frase, con distinta luz y postura."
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
            hint = "Concede acceso a la cámara y vuelve a pulsar Grabar."
            return
        }
        frames = []
        recordingID = id
        hint = "Mirando… articula la frase y pulsa Parar."
        session.recordingSink = { [weak self] frame, status in
            guard let self else { return }
            switch status {
            case .tracking: if let frame { self.frames.append(frame); self.opening = frame.opening }
            case .noFace: self.hint = "No veo tu boca."
            case .multipleFaces: self.hint = "Hay más de una cara."
            }
        }
        do { try session.tracker.start() } catch { hint = "No encuentro ninguna cámara."; stop(save: false) }
    }

    private func stop(save: Bool) {
        session.tracker.stop()
        session.recordingSink = nil
        if save, let id = recordingID {
            if let seq = Matcher.prepare(frames) {
                session.store.addSample(seq, to: id)
                hint = "Muestra guardada."
            } else {
                hint = "No he visto movimiento suficiente. Repite."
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

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mis frases").font(.title2.bold())
            Text("Escribe una frase, pulsa Grabar, articúlala en silencio mirando a la cámara y pulsa Parar. Después, en cualquier app, pulsa ⌃⌥Espacio, articula y vuelve a pulsar ⌃⌥Espacio.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                TextField("Ej.: Llego en diez minutos", text: $newText).onSubmit(add)
                Button("Añadir", action: add).disabled(newText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            List {
                ForEach(store.phrases) { p in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(p.text)
                            Text("\(p.samples.count) muestras").font(.caption)
                                .foregroundStyle(p.samples.count >= 3 ? Color.secondary : Color.orange)
                        }
                        Spacer()
                        Button(rec.recordingID == p.id ? "■ Parar" : "● Grabar") { rec.toggle(p) }
                        Button("Borrar muestras") { store.clearSamples(p.id) }.disabled(p.samples.isEmpty)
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
        store.add(t)
        newText = ""
    }
}
