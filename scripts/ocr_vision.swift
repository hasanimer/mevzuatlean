// macOS Vision ile sayfa görüntülerini Türkçe okur (tek sütunlu sayfalar için; aynı satırdaki parçalar birleştirilir).
// Kullanım:  swift scripts/ocr_vision.swift <sayfa.png>...    sayfa metinleri \u{0C} (form feed) ile ayrılır
//            swift scripts/ocr_vision.swift --surum           kullanılan Vision ve macOS sürümü
// Çağıran: scripts/ocr.py (yalnızca macOS; yoksa tesseract kullanılır).
import Foundation
import Vision
import AppKit

func oku(_ yol: String) -> String {
    guard let img = NSImage(contentsOfFile: yol),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return "[GORUNTU ACILAMADI]" }
    let istek = VNRecognizeTextRequest()
    istek.recognitionLevel = .accurate
    istek.usesLanguageCorrection = true
    istek.recognitionLanguages = ["tr-TR"]
    do { try VNImageRequestHandler(cgImage: cg, options: [:]).perform([istek]) } catch { return "[HATA \(error)]" }
    // Yukarıdan aşağı (Vision'da y alttan başlar), aynı satırda soldan sağa.
    let gozlemler = (istek.results ?? []).sorted {
        let ay = $0.boundingBox.midY, by = $1.boundingBox.midY
        if abs(ay - by) > 0.006 { return ay > by }
        return $0.boundingBox.minX < $1.boundingBox.minX
    }
    var satirlar: [String] = []
    var sonY: CGFloat = -1
    var cur = ""
    for g in gozlemler {
        guard let aday = g.topCandidates(1).first else { continue }
        let y = g.boundingBox.midY
        if sonY >= 0 && abs(y - sonY) <= 0.006 { cur += " " + aday.string }
        else { if !cur.isEmpty { satirlar.append(cur) }; cur = aday.string }
        sonY = y
    }
    if !cur.isEmpty { satirlar.append(cur) }
    return satirlar.joined(separator: "\n")
}

let args = Array(CommandLine.arguments.dropFirst())
if args.first == "--surum" {
    let i = VNRecognizeTextRequest()
    print("Apple Vision revision \(i.revision); macOS \(ProcessInfo.processInfo.operatingSystemVersionString)")
} else {
    print(args.map(oku).joined(separator: "\u{0C}"))
}
