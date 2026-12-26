import Foundation

/// Una frase personal y las muestras grabadas de cómo la articulas tú.
struct Phrase: Codable, Identifiable {
    var id = UUID()
    var text: String
    var samples: [[[Float]]] = []
}

/// Se guarda en ~/Library/Application Support/Xiuxiu/phrases.json (solo geometría de labios, nunca vídeo).
final class PhraseStore: ObservableObject {
    @Published private(set) var phrases: [Phrase] = []
    private let url: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Xiuxiu", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent("phrases.json")
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([Phrase].self, from: data) {
            phrases = saved
        }
    }

    var trained: [Phrase] { phrases.filter { !$0.samples.isEmpty } }

    func add(_ text: String) { phrases.append(Phrase(text: text)); save() }
    /// Afegeix les frases recomanades que encara no hi siguin (sense mostres: cal gravar-les).
    func addRecommended() {
        let have = Set(phrases.map { $0.text.lowercased() })
        phrases += Recommended.catalan.filter { !have.contains($0.lowercased()) }.map { Phrase(text: $0) }
        save()
    }
    func remove(_ id: UUID) { phrases.removeAll { $0.id == id }; save() }
    func addSample(_ s: [[Float]], to id: UUID) { mutate(id) { $0.samples.append(s) } }
    func clearSamples(_ id: UUID) { mutate(id) { $0.samples.removeAll() } }

    private func mutate(_ id: UUID, _ change: (inout Phrase) -> Void) {
        guard let i = phrases.firstIndex(where: { $0.id == id }) else { return }
        change(&phrases[i])
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(phrases) { try? data.write(to: url, options: .atomic) }
    }
}

/// Reconocimiento v0.1: compara la secuencia de labios con tus muestras (DTW) y rechaza lo dudoso.
enum Matcher {
    struct Candidate { let text: String; let distance: Float }
    static let length = 48

    /// Recorta los silencios de los extremos, añade velocidades y normaliza la duración.
    static func prepare(_ frames: [LipFrame]) -> [[Float]]? {
        guard frames.count >= 8 else { return nil }
        let sorted = frames.map(\.opening).sorted()
        let rest = sorted[sorted.count / 10]
        let active = frames.indices.filter { frames[$0].opening > rest + 0.04 }
        guard let first = active.first, let last = active.last, last - first >= 4 else { return nil }
        let lo = max(0, first - 3), hi = min(frames.count - 1, last + 3)
        let seq = frames[lo...hi].map(\.features)
        return resample(withDeltas(seq), to: length)
    }

    static func withDeltas(_ s: [[Float]]) -> [[Float]] {
        s.indices.map { t in
            let a = s[max(t - 1, 0)], b = s[min(t + 1, s.count - 1)]
            return s[t] + zip(a, b).map { ($1 - $0) * 1.5 }
        }
    }

    static func resample(_ s: [[Float]], to n: Int) -> [[Float]] {
        guard s.count > 1 else { return s }
        return (0..<n).map { i in
            let t = Float(i) * Float(s.count - 1) / Float(n - 1)
            let a = Int(t), b = min(a + 1, s.count - 1), w = t - Float(a)
            return zip(s[a], s[b]).map { $0 * (1 - w) + $1 * w }
        }
    }

    static func dtw(_ a: [[Float]], _ b: [[Float]]) -> Float {
        let n = a.count, m = b.count
        guard n > 0, m > 0, a[0].count == b[0].count else { return .infinity }
        let band = max(abs(n - m), max(n, m) / 4)
        var prev = [Float](repeating: .infinity, count: m + 1)
        prev[0] = 0
        for i in 1...n {
            var cur = [Float](repeating: .infinity, count: m + 1)
            let lo = max(1, i - band), hi = min(m, i + band)
            if lo <= hi {
                for j in lo...hi {
                    var d: Float = 0
                    let x = a[i - 1], y = b[j - 1]
                    for k in 0..<x.count { let e = x[k] - y[k]; d += e * e }
                    cur[j] = d.squareRoot() + min(prev[j], cur[j - 1], prev[j - 1])
                }
            }
            prev = cur
        }
        return prev[m] / Float(n + m)
    }

    static func rank(_ seq: [[Float]], phrases: [Phrase]) -> [Candidate] {
        phrases.compactMap { p -> Candidate? in
            guard let best = p.samples.map({ dtw(seq, $0) }).filter({ $0.isFinite }).min() else { return nil }
            return Candidate(text: p.text, distance: best)
        }.sorted { $0.distance < $1.distance }
    }

    /// Umbral de rechazo a partir de lo mucho que varían tus propias repeticiones.
    /// ×1.5 elegido con la prueba sintética catalana (mac/Tests/README.md); hay que recalibrarlo con bocas reales.
    static func threshold(_ phrases: [Phrase]) -> Float? {
        var ds: [Float] = []
        for p in phrases where p.samples.count >= 2 {
            for i in 0..<p.samples.count {
                for j in (i + 1)..<p.samples.count { ds.append(dtw(p.samples[i], p.samples[j])) }
            }
        }
        guard !ds.isEmpty else { return nil }
        ds.sort()
        return ds[ds.count / 2] * 1.5
    }
}
