import SwiftUI

struct Face: View {
  let p: Plan
  var compact = false
  var large = false
  var controls = false
  var toggle: () -> Void = {}
  var settings: () -> Void = {}
  let mint = Color(red: 0.53, green: 0.94, blue: 0.80)
  static let background = LinearGradient(
    colors: [
      Color(red: 0.045, green: 0.24, blue: 0.24), Color(red: 0.055, green: 0.105, blue: 0.18),
    ], startPoint: .topLeading, endPoint: .bottomTrailing)
  var hidden: Bool { p.hidden != false }
  static let colors = [
    Color(red: 1, green: 0.73, blue: 0.43), Color(red: 0.53, green: 0.94, blue: 0.80),
    Color(red: 0.56, green: 0.77, blue: 1),
  ]
  var body: some View {
    VStack(alignment: .leading, spacing: controls || large ? 5 : 2) {
      HStack(spacing: 5) {
        Image(systemName: "hourglass").foregroundStyle(mint)
        Text("自由刻度").bold()
        if p.example { Text("示例").font(.caption2).foregroundStyle(mint) }
        Spacer(minLength: 0)
        if controls {
          Button(action: toggle) {
            Image(systemName: hidden ? "eye.slash" : "eye").frame(width: 24, height: 20)
          }.help(hidden ? "显示当前存款" : "隐藏当前存款")
          Button(action: settings) {
            Image(systemName: "slider.horizontal.3").frame(width: 24, height: 20)
          }.help("打开设置")
        }
      }.buttonStyle(.plain)
      let horizon = p.projection()
      let cashMonths = num(floor(p.v[0] / p.v[2] * 10) / 10, 1)
      if compact {
        Text("能撑 " + cashMonths + " 个月").foregroundStyle(mint).bold()
        Text("停工" + p.stopYears + "年 · 还需工作").font(.caption2)
        Text(remaining(horizon.stop)).bold()
        if !hidden { Text("¥" + num(p.v[0])).font(.caption2) }
      } else {
        Spacer(minLength: 0)
        HStack(spacing: 10) {
          VStack(alignment: .leading, spacing: 3) {
            Text("现在停工 · 现金能撑").font(.caption)
            Text(cashMonths + " 个月").font(
              .system(size: controls || large ? 23 : 19, weight: .bold, design: .rounded)
            ).foregroundStyle(mint)
          }.frame(maxWidth: .infinity, alignment: .leading)
          Rectangle().fill(.white.opacity(0.22)).frame(width: 1, height: 32)
          VStack(alignment: .leading, spacing: 3) {
            Text("停工" + p.stopYears + "年 · 还需工作").font(.caption)
            Text(remaining(horizon.stop)).font(
              .system(size: controls || large ? 22 : 18, weight: .bold, design: .rounded))
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
        if controls || large {
          HStack {
            Text(hidden ? "当前存款已隐藏" : "存款 ¥" + num(p.v[0]))
            Spacer()
            Text("预计 " + when(horizon.stop, from: p.date))
          }.font(.caption).foregroundStyle(.white.opacity(0.75))
        } else if !hidden {
          Text("存款 ¥" + num(p.v[0])).font(.caption2)
        }
      }
      Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
      if !compact { Text("长期自由目标 · 还需工作").font(.caption).foregroundStyle(.white.opacity(0.76)) }
      let layout =
        (compact || large)
        ? AnyLayout(VStackLayout(spacing: large ? 16 : 2)) : AnyLayout(HStackLayout(spacing: 12))
      layout {
        ForEach(0..<3) { i in
          let q = p.scenario(i)
          let row = compact || large
          let cell =
            row
            ? AnyLayout(HStackLayout(spacing: 4))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 1))
          cell {
            HStack(spacing: 4) {
              Circle().fill(Self.colors[i]).frame(width: 6, height: 6)
              Text(Plan.climates[i]).font(large ? .body : .caption)
            }
            if row { Spacer(minLength: 0) }
            Text(q.targetLabel).font(
              .system(size: large ? 22 : compact ? 12 : 16, weight: .semibold, design: .rounded)
            ).monospacedDigit()
            if !compact {
              Text(remaining(q.projection().long)).font(large ? .body : .caption).foregroundStyle(
                Self.colors[i])
            }
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
      }
      if large { Spacer(minLength: 0) }
    }.lineLimit(1).minimumScaleFactor(0.48).foregroundStyle(.white)
  }
}
