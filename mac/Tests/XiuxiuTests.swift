import Foundation
import CoreGraphics

/// Pruebas sintéticas del reconocedor de Xiuxiu (sin cámara).
enum XiuxiuTests {
    struct LCG { var s: UInt64; mutating func next() -> Float { s = s &* 6364136223846793005 &+ 1442695040888963407; return Float((s >> 33) % 10000) / 10000 - 0.5 } }

    static func frame(open: Float, width: Float, rng: inout LCG) -> LipFrame {
        func ellipse(_ n: Int, _ w: Float, _ h: Float) -> [CGPoint] {
            (0..<n).map { i in
                let a = Float(i) / Float(n) * 2 * .pi
                return CGPoint(x: CGFloat(0.5 + w / 2 * cos(a) + rng.next() * 0.004), y: CGFloat(0.3 + h / 2 * sin(a) + rng.next() * 0.004))
            }
        }
        return LipTracker.features(outer: ellipse(14, width, 0.08 + open * 0.5), inner: ellipse(8, width * 0.8, open * 0.5))
    }

    /// Patrón = lista de (apertura, anchura) clave; se interpola con un ritmo variable.
    static func utter(_ keys: [(Float, Float)], frames n: Int, warp: Float, seed: UInt64) -> [LipFrame] {
        var rng = LCG(s: seed)
        var out: [LipFrame] = []
        for _ in 0..<6 { out.append(frame(open: 0.01, width: 0.30, rng: &rng)) }
        for i in 0..<n {
            var t = Float(i) / Float(n - 1)
            t = pow(t, warp)
            let x = t * Float(keys.count - 1)
            let a = min(Int(x), keys.count - 2), w = x - Float(a)
            let o = keys[a].0 * (1 - w) + keys[a + 1].0 * w
            let wd = keys[a].1 * (1 - w) + keys[a + 1].1 * w
            out.append(frame(open: o, width: wd, rng: &rng))
        }
        for _ in 0..<6 { out.append(frame(open: 0.01, width: 0.30, rng: &rng)) }
        return out
    }

    static let patterns: [(String, [(Float, Float)])] = [
        ("Llego en diez minutos", [(0.0, 0.30), (0.25, 0.32), (0.05, 0.36), (0.20, 0.38), (0.02, 0.30), (0.30, 0.28), (0.0, 0.30)]),
        ("Te llamo luego", [(0.0, 0.30), (0.10, 0.38), (0.35, 0.30), (0.0, 0.26), (0.15, 0.24), (0.0, 0.30)]),
        ("Vale, perfecto", [(0.0, 0.30), (0.40, 0.31), (0.0, 0.30), (0.05, 0.40), (0.30, 0.27), (0.0, 0.30)]),
        ("No puedo hablar ahora", [(0.0, 0.30), (0.15, 0.25), (0.0, 0.30), (0.35, 0.33), (0.10, 0.36), (0.40, 0.32), (0.0, 0.30)]),
    ]

    static func run() -> String {
        var log: [String] = []
        var phrases: [Phrase] = []
        for (pi, (text, keys)) in patterns.enumerated() {
            var p = Phrase(text: text)
            for k in 0..<3 {
                let warp: Float = [1.0, 0.85, 1.2][k]
                if let s = Matcher.prepare(utter(keys, frames: 30 + k * 6, warp: warp, seed: UInt64(pi * 10 + k + 1))) { p.samples.append(s) }
            }
            log.append("\(text): \(p.samples.count) muestras")
            phrases.append(p)
        }
        let limit = Matcher.threshold(phrases)
        log.append("Umbral: \(limit.map { String(format: "%.4f", $0) } ?? "nil")")

        var ok = 0, total = 0
        for (pi, (text, keys)) in patterns.enumerated() {
            for (k, warp) in [Float(0.9), 1.1, 1.0].enumerated() {
                total += 1
                guard let q = Matcher.prepare(utter(keys, frames: 27 + k * 9, warp: warp, seed: UInt64(900 + pi * 10 + k))) else { log.append("✗ \(text): prepare nil"); continue }
                let r = Matcher.rank(q, phrases: phrases)
                let accepted = limit == nil || r[0].distance <= limit!
                let good = r[0].text == text && accepted
                if good { ok += 1 }
                log.append("\(good ? "✓" : "✗") \(text) → \(r[0].text) d=\(String(format: "%.4f", r[0].distance)) 2º=\(String(format: "%.4f", r[1].distance))\(accepted ? "" : " RECHAZADA")")
            }
        }
        log.append("Aciertos: \(ok)/\(total)")

        var rng = LCG(s: 7)
        let still = (0..<40).map { _ in frame(open: 0.01, width: 0.30, rng: &rng) }
        log.append("Boca quieta → \(Matcher.prepare(still) == nil ? "✓ ignorada" : "✗ procesada")")

        let unknown: [(Float, Float)] = [(0.0, 0.30), (0.45, 0.22), (0.45, 0.22), (0.45, 0.40), (0.45, 0.40), (0.0, 0.30)]
        if let q = Matcher.prepare(utter(unknown, frames: 40, warp: 1, seed: 4242)) {
            let r = Matcher.rank(q, phrases: phrases)
            let rejected = limit != nil && r[0].distance > limit!
            log.append("Frase desconocida → \(rejected ? "✓ rechazada" : "✗ aceptada como \(r[0].text)") d=\(String(format: "%.4f", r[0].distance))")
        }
        let t0 = Date()
        for _ in 0..<20 { _ = Matcher.rank(Matcher.prepare(utter(patterns[0].1, frames: 60, warp: 1, seed: 5))!, phrases: phrases) }
        log.append(String(format: "Tiempo por reconocimiento (12 muestras): %.1f ms", Date().timeIntervalSince(t0) * 1000 / 20))
        return log.joined(separator: "\n")
    }
}
