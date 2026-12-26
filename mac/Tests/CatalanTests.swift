import Foundation
import CoreGraphics

/// Prueba sintética a escala: las 100 frases catalanas (data/frases-ca.txt) convertidas en
/// secuencias de visemas → contornos de labios → el mismo Matcher que usa la app.
/// Simula variación de hablante: amplitud, anchura, ritmo, y visemas «comidos» (reducción).
enum CatalanTests {
    struct Cond { let name: String; let amp: Float; let width: Float; let rate: Float; let drop: Float }
    static let conds = [
        Cond(name: "consistente", amp: 0.08, width: 0.006, rate: 0.10, drop: 0.00),
        Cond(name: "realista",    amp: 0.18, width: 0.012, rate: 0.25, drop: 0.10),
        Cond(name: "dura",        amp: 0.30, width: 0.020, rate: 0.35, drop: 0.20),
    ]

    static func sample(_ keys: [(Float, Float)], _ c: Cond, seed: UInt64) -> [LipFrame] {
        var r = XiuxiuTests.LCG(s: seed &* 2654435761 &+ 97)
        _ = r.next()
        var k = keys
        if c.drop > 0, k.count > 4 {   // reduce visemas interiores al azar
            k = [k[0]] + k[1..<(k.count - 1)].filter { _ in r.next() + 0.5 >= c.drop } + [k[k.count - 1]]
        }
        let amp = 1 + r.next() * 2 * c.amp, dw = r.next() * 2 * c.width
        let scaled = k.map { (max(0, $0.0 * amp), $0.1 + dw) }
        let frames = max(10, Int(Float(3 * keys.count) * (1 + r.next() * 2 * c.rate)))
        let warp = 1 + r.next() * 2 * c.rate
        return XiuxiuTests.utter(scaled, frames: frames, warp: warp, seed: seed)
    }

    static func run() -> String {
        var log: [String] = []
        let all = CatalanPhrases.common
        for c in conds {
            let t0 = Date()
            var phrases: [Phrase] = []
            for (i, (text, keys)) in all.enumerated() {
                var p = Phrase(text: text)
                for s in 0..<3 { if let q = Matcher.prepare(sample(keys, c, seed: UInt64(i * 100 + s + 1))) { p.samples.append(q) } }
                phrases.append(p)
            }
            let noSamples = phrases.filter { $0.samples.isEmpty }.map(\.text)
            let limit = Matcher.threshold(phrases)
            let mults: [Float] = [0.8, 1.0, 1.2, 1.5, 1.8]
            let base = (limit ?? 0) / 1.5
            var inBest: [Float] = [], outBest: [Float] = []
            var top1 = 0, top3 = 0, total = 0, falseReject = 0, ignored = 0
            var conf: [String: Int] = [:]
            for (i, (text, keys)) in all.enumerated() {
                for s in 0..<2 {
                    total += 1
                    guard let q = Matcher.prepare(sample(keys, c, seed: UInt64(50_000 + i * 100 + s))) else { ignored += 1; continue }
                    let r = Matcher.rank(q, phrases: phrases)
                    if r[0].text == text { top1 += 1 } else { conf["\(text) → \(r[0].text)", default: 0] += 1 }
                    if r.prefix(3).contains(where: { $0.text == text }) { top3 += 1 }
                    if let l = limit, r[0].distance > l { falseReject += 1 }
                    if r[0].text == text { inBest.append(r[0].distance) }
                }
            }
            var distractRejected = 0
            var accepted: [String] = []
            for (i, (text, keys)) in CatalanPhrases.distractors.enumerated() {
                guard let q = Matcher.prepare(sample(keys, c, seed: UInt64(90_000 + i))) else { distractRejected += 1; continue }
                let r = Matcher.rank(q, phrases: phrases)
                outBest.append(r[0].distance)
                if let l = limit, r[0].distance > l { distractRejected += 1 } else { accepted.append("\(text)→\(r[0].text)") }
            }
            let secs = Date().timeIntervalSince(t0)
            log.append("== \(c.name) · 100 frases × 3 muestras, \(total) pruebas")
            log.append("top1 \(top1)/\(total) · top3 \(top3)/\(total) · sin muestra válida \(noSamples.count) · ignoradas \(ignored)")
            log.append("rechazo falso \(falseReject)/\(total) · distractores rechazados \(distractRejected)/\(CatalanPhrases.distractors.count)")
            log.append("confusiones: " + conf.sorted { $0.value > $1.value }.prefix(5).map { "\($0.key)" }.joined(separator: " | "))
            log.append("umbral×m → aciertos aceptados / distractores rechazados: " + mults.map { m in
                "\(m): \(inBest.filter { $0 <= base * m }.count)/\(inBest.count), \(outBest.filter { $0 > base * m }.count)/\(outBest.count)"
            }.joined(separator: " · "))
            if !noSamples.isEmpty { log.append("frases sin muestra: " + noSamples.joined(separator: ", ")) }
            log.append(String(format: "tiempo total %.1f s · %.0f ms por reconocimiento", secs, secs * 1000 / Double(total + CatalanPhrases.distractors.count)))
        }
        return log.joined(separator: "\n")
    }
}
