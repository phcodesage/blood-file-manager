// Draws assets/logo.svg into assets/AppIcon.icns.  usage: swift scripts/make-icon.swift
import AppKit
let svg = NSImage(contentsOfFile: "assets/logo.svg")!
let set = NSTemporaryDirectory() + "AppIcon.iconset"
try? FileManager.default.removeItem(atPath: set)
try! FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
func png(_ px: Int, _ path: String) {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                             hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  svg.draw(in: NSRect(x: 0, y: 0, width: px, height: px))
  NSGraphicsContext.restoreGraphicsState()
  try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
for pt in [16, 32, 128, 256, 512] {
  png(pt, "\(set)/icon_\(pt)x\(pt).png")
  png(pt * 2, "\(set)/icon_\(pt)x\(pt)@2x.png")
}
png(512, "assets/logo.png")
let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", set, "-o", "assets/AppIcon.icns"]
try! p.run(); p.waitUntilExit(); exit(p.terminationStatus)
