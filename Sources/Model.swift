import Foundation

#if CHINESE
  let english = false
#else
  let english = true
#endif

func tr(_ en: String, _ zh: String) -> String { english ? en : zh }

func num(_ x: Double, _ places: Int = 0) -> String {
  x.formatted(
    .number.precision(.fractionLength(places)).locale(Locale(identifier: tr("en_US", "zh_CN"))))
}
func when(_ m: Int?, from start: Date = Date()) -> String {
  guard let m else { return tr("Not within 100y", "100 年内未达") }
  if m == 0 { return tr("Ready now", "已达到") }
  let cal = Calendar(identifier: .gregorian)
  let d = cal.date(byAdding: .month, value: m, to: start)!
  return tr(
    String(format: "%04d-%02d", cal.component(.year, from: d), cal.component(.month, from: d)),
    "\(cal.component(.year,from:d)) 年 \(cal.component(.month,from:d)) 月")
}
func remaining(_ months: Int?) -> String {
  guard let months else { return tr("Not within 100y", "100 年内未达") }
  if months == 0 { return tr("Ready now", "已达标") }
  let years = months >= 12 ? tr("\(months / 12)y", "\(months / 12)年") : ""
  let rest = months % 12 > 0 ? tr("\(months % 12)mo", "\(months % 12)个月") : ""
  return [years, rest].filter { !$0.isEmpty }.joined(separator: tr(" ", ""))
}
struct Plan: Codable {
  var stopYears: String { num(v[4], v[4].rounded() == v[4] ? 0 : 2) }

  var currency = "人民币"
  var hidden: Bool? = true
  var v: [Double] = [
    300000, 0, 10000, 8000, 10, 6, 0, 20, 0.5, 5, 5, 1.1, 2, 3, 500, 3500, 500, 5500, 2000, 0, 5, 0,
    40,
  ]
  var salary: Double?
  var example = true
  var date = Date()
  var total: Double { v[0] + v[1] }
  var cashRunway: String { num(floor(v[0] / v[2] * 10) / 10, 1) }
  var months: Double { total / v[2] }
  var stop: Double { v[2] * 12 * v[4] }
  var reserve: Double { v[2] * v[5] }
  var goal: Double { reserve + v[2] * 1200 / v[13] }
  var weights: [Double] { [(100 - v[6] - v[7]) / 100, v[6] / 100, v[7] / 100] }
  var allocation: [Double] { [min(total, reserve)] + weights.map { $0 * max(0, total - reserve) } }
  var stressed: Double { (total - (allocation[1] + allocation[2]) * 0.5) / v[2] }
  var half: Double { reserve + max(0, v[2] - v[18]) * 1200 / v[13] }
  var core: Double {
    (1 - v[19] / 100) * v[9] + v[19] / 100 * (v[20] + v[21] + v[20] * v[21] / 100)
  }
  var rate: Double { zip(weights, [core, v[10], v[11]]).reduce(0) { $0 + $1.0 * $1.1 } }
  static let climates = [tr("Downside", "低迷"), tr("Base", "持平"), tr("Upside", "上升")]
  var targetLabel: String {
    if !goal.isFinite { return tr("Out of range", "超出范围") }
    if english { return "¥" + num(goal < 10000 ? ceil(goal) : ceil(goal / 100) * 100) }
    return goal < 10000
      ? num(ceil(goal)) + " 元"
      : num(ceil(goal / 100) / 100, goal.truncatingRemainder(dividingBy: 10000) == 0 ? 0 : 2) + " 万"
  }
  func scenario(_ i: Int) -> Plan {
    var p = self
    if i != 1 {
      p.v[13] = min(100, v[13] * Double(5 + i) / 6)
      for j in [9, 20] { p.v[j] = max(-99.99, min(100, v[j] + Double(i - 1) * 2)) }
      if i == 0 { p.v[12] = min(100, v[12] + 1) }
    }
    return p
  }
  func duration(crash: Bool) -> String {
    var a = goal - (crash ? (goal - reserve) * (1 - weights[2]) * 0.5 : 0)
    let cash = pow((100 + v[8]) / (100 + v[12]), 1 / 12.0)
    let growth = pow((100 + rate) / (100 + v[12]), 1 / 12.0)
    for m in 0..<Int(v[22]) * 12 {
      let b = min(a, reserve)
      a = b * cash + (a - b) * growth - v[2]
      if a < -0.000001 { return tr("Shortfall in year \(m/12+1)", "第 \(m/12+1) 年不足") }
    }
    return tr("Balance ¥", "余 ¥") + num(max(0, a))
  }
  var halfTime: Int? {
    reach(
      half, pow((100 + v[8]) / (100 + v[12]), 1 / 12.0),
      pow((100 + rate) / (100 + v[12]), 1 / 12.0), v[3])
  }
  func projection(_ saving: Double? = nil) -> (stop: Int?, long: Int?) {
    let cash = pow((100 + v[8]) / (100 + v[12]), 1 / 12.0)
    let growth = pow((100 + rate) / (100 + v[12]), 1 / 12.0)
    return (reach(stop, cash, growth, saving ?? v[3]), reach(goal, cash, growth, saving ?? v[3]))
  }
  func reach(_ target: Double, _ cash: Double, _ growth: Double, _ saving: Double) -> Int? {
    var a = total
    for m in 0...1200 {
      if a >= target - 0.000001 { return m }
      let b = min(a, reserve)
      let next = b * cash + (a - b) * growth + saving
      if next <= a { break }
      a = next
    }
    return nil
  }
  static var file: URL? {
    getpwuid(getuid()).map {
      URL(fileURLWithPath: String(cString: $0.pointee.pw_dir)).appendingPathComponent(
        "Library/Application Support/local.hyq.FreedomPlan/plan.json")
    }
  }
  static func read() -> Plan? {
    guard let url = file, let data = try? Data(contentsOf: url) else { return nil }
    guard var p = try? JSONDecoder().decode(Plan.self, from: data) else { return nil }
    if p.v.count == 14 {
      if p.example { return Plan() }
      p.v += [0, 0, 0, p.v[2], 0, 0, 5, 0, 40]
    }
    return p.v.count == 23 ? p : nil
  }
  func save() throws {
    guard let url = Self.file else { throw CocoaError(.fileWriteNoPermission) }
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try JSONEncoder().encode(self).write(to: url, options: .atomic)
  }
}
