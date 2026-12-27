import AVFoundation
let out = CommandLine.arguments[2]
let tag = ["en": "en-US", "zh": "zh-CN", "ko": "ko-KR"]
for v in AVSpeechSynthesisVoice.speechVoices() where tag.keys.contains(String(v.language.prefix(2))) { print("voice", v.language, v.name, v.identifier) }
let s = AVSpeechSynthesizer()
for line in try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8).split(separator: "\n") {
  let p = line.split(separator: "|", maxSplits: 2).map(String.init)
  let u = AVSpeechUtterance(string: p[2]); u.voice = AVSpeechSynthesisVoice(language: tag[p[1]]!)
  var file: AVAudioFile?, frames = 0, done = false
  s.write(u) { b in
    guard let b = b as? AVAudioPCMBuffer, b.frameLength > 0 else { done = true; return }
    if file == nil { file = try? AVAudioFile(forWriting: URL(fileURLWithPath: "\(out)/\(p[0]).caf"), settings: b.format.settings, commonFormat: b.format.commonFormat, interleaved: b.format.isInterleaved) }
    try? file?.write(from: b); frames += Int(b.frameLength)
  }
  let end = Date().addingTimeInterval(25)
  while !done && Date() < end { RunLoop.current.run(until: Date().addingTimeInterval(0.05)) }
  file = nil
  print("said", p[0], p[1], u.voice?.identifier ?? "NO VOICE", "frames", frames, done ? "done" : "TIMEOUT"); fflush(stdout)
}
