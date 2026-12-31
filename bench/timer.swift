import AppKit
// Times a file manager from "open this folder" until its new window stops changing.
// usage: timer finder|files <folder> [path to Files app]
typealias Shot = @convention(c) (CGRect, UInt32, UInt32, UInt32) -> Unmanaged<CGImage>?
let shot = unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGWindowListCreateImage"), to: Shot.self)
let a = CommandLine.arguments, url = URL(fileURLWithPath: a[2])
func windows(_ pid: pid_t) -> Set<UInt32> {
  let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]]
  return Set(l.filter { ($0["kCGWindowOwnerPID"] as! Int32) == pid && ($0["kCGWindowLayer"] as! Int) == 0 }.map { UInt32($0["kCGWindowNumber"] as! Int) })
}
func snap(_ id: UInt32) -> [UInt8]? {
  guard let i = shot(.null, 8, id, 1 | 16)?.takeRetainedValue(), i.width > 50 else { return nil }
  let w = 400, h = 300; var b = [UInt8](repeating: 0, count: w * h)
  let c = CGContext(data: &b, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
  c.interpolationQuality = .low; c.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h)); return b
}
let t0: DispatchTime; var pid: pid_t; var before = Set<UInt32>(); var proc: Process?
if a[1] == "finder" {
  pid = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder")[0].processIdentifier
  before = windows(pid); t0 = .now(); NSWorkspace.shared.open(url)
} else {
  let p = Process(); p.executableURL = URL(fileURLWithPath: a[3]); p.arguments = [a[2]]; p.standardOutput = nil; p.standardError = nil
  t0 = .now(); try! p.run(); pid = p.processIdentifier; proc = p
}
func ms() -> Double { Double(DispatchTime.now().uptimeNanoseconds - t0.uptimeNanoseconds) / 1e6 }
var id: UInt32?, seen = 0.0, frames: [(Double, [UInt8])] = []
while ms() < 7000 {
  if id == nil { if let n = windows(pid).subtracting(before).first { id = n; seen = ms() } else { usleep(1000); continue } }
  if let f = snap(id!) { frames.append((ms(), f)) }
  if ms() - seen > 1900 { break }
}
// Ready: the first moment after which every picture matches the final one, in 99% and in 99.9% of its pixels.
func ready(_ perMille: Int) -> Double {
  guard let end = frames.last?.1 else { return seen }
  var r = seen
  for (t, f) in frames.reversed() {
    var diff = 0; for k in 0..<f.count where abs(Int(f[k]) - Int(end[k])) > 12 { diff += 1 }
    if diff * 1000 > f.count * perMille { break }; r = t
  }
  return r
}
print(String(format: "%@ window=%.0f ready99=%.0f ready999=%.0f frames=%d", a[1], seen, ready(10), ready(1), frames.count))
proc?.terminate()
