import SwiftUI
import WidgetKit

@main class Freedom: NSObject, NSApplicationDelegate {
  static let shared = Freedom()
  static func main() {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.delegate = shared
    app.run()
  }
  var desk: NSPanel!
  var editor: NSWindow?
  var current = Plan.read() ?? Plan()
  func applicationDidFinishLaunching(_ notification: Notification) {
    let menu = NSMenu()
    let first = menu.addItem(withTitle: tr("FreedomGauge", "自由刻度"), action: nil, keyEquivalent: "")
    let main = NSMenu()
    first.submenu = main
    main.addItem(
      withTitle: tr("Open Settings", "打开设置"), action: #selector(showSettings), keyEquivalent: ","
    ).target =
      self
    main.addItem(
      withTitle: tr("Quit FreedomGauge", "退出自由刻度"), action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q")
    let edit = menu.addItem(withTitle: tr("Edit", "编辑"), action: nil, keyEquivalent: "")
    let actions = NSMenu(title: tr("Edit", "编辑"))
    edit.submenu = actions
    for (name, action, key) in [
      (tr("Cut", "剪切"), "cut:", "x"), (tr("Copy", "复制"), "copy:", "c"),
      (tr("Paste", "粘贴"), "paste:", "v"), (tr("Select All", "全选"), "selectAll:", "a"),
    ] { actions.addItem(withTitle: name, action: Selector((action)), keyEquivalent: key) }
    NSApp.mainMenu = menu
    let area = NSScreen.main!.visibleFrame
    desk = NSPanel(
      contentRect: NSRect(x: area.maxX - 482, y: area.maxY - 242, width: 368, height: 206),
      styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    desk.title = tr("FreedomGauge · Desktop", "自由刻度 · 桌面")
    desk.isOpaque = false
    desk.backgroundColor = .clear
    desk.hasShadow = true
    desk.hidesOnDeactivate = false
    desk.isMovableByWindowBackground = true
    desk.isReleasedWhenClosed = false
    desk.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
    desk.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    desk.setFrameAutosaveName("FreedomDesktop")
    desk.setContentSize(NSSize(width: 368, height: 206))
    drawCard()
    desk.orderFrontRegardless()
  }
  func drawCard() {
    let face = Face(
      p: current, controls: true, toggle: { self.toggle() }, settings: { self.showSettings() }
    )
    .padding(.horizontal, 20).padding(.vertical, 14).frame(width: 368, height: 206).background(
      Face.background, in: RoundedRectangle(cornerRadius: 21))
    desk.contentView = NSHostingView(rootView: face)
  }
  func toggle() {
    var p = current
    p.hidden = current.hidden == false
    do {
      try p.save()
      current = p
      drawCard()
      WidgetCenter.shared.reloadTimelines(ofKind: "FreedomPlan")
    } catch { NSAlert(error: error).runModal() }
  }
  @objc func showSettings() {
    if editor == nil {
      let w = NSWindow(contentViewController: NSHostingController(rootView: Editor()))
      w.styleMask = [.titled, .closable, .miniaturizable]
      w.title = tr("FreedomGauge · Settings", "自由刻度 · 设置")
      w.isReleasedWhenClosed = false
      w.center()
      editor = w
    }
    NSApp.activate(ignoringOtherApps: true)
    editor?.makeKeyAndOrderFront(nil)
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    showSettings()
    return true
  }
  func application(_ application: NSApplication, open urls: [URL]) { showSettings() }
}
struct Editor: View {
  @State var feedback = ""
  @State var status = ""
  @State var tab = 0
  @State var salaryMode = Plan.read().map { $0.salary != nil } ?? true
  @State var pay =
    Plan.read().map { $0.salary.map { num($0, 2).replacingOccurrences(of: ",", with: "") } ?? "" }
    ?? "18000"

  func checkWidgets() {
    status = tr(
      "Use the eye to show or hide savings. Closing settings keeps the card visible.",
      "桌面卡片已开启 · 点击眼睛切换存款显示，关闭设置可保留卡片")
  }
  @State var values = (Plan.read() ?? Plan()).v.map {
    String($0).replacingOccurrences(of: "\\.0$", with: "", options: .regularExpression)
  }
  @State var message =
    Plan.read()?.example != false
    ? tr("Sample plan in CNY · Edit and save to update the card", "人民币示例 · 修改后保存到桌面")
    : tr("Local plan loaded", "已载入本机方案")
  let labels = [
    tr("Cash savings", "可用现金存款"), tr("Liquid investments", "可快速变现的投资净值"),
    tr("Monthly spending", "每月实际支出"), tr("Monthly savings", "每月新增储蓄"),
    tr("Years off work", "希望停工几年"), tr("Reserve in months", "备用金月数"),
    tr("Stock picks %", "精选仓占比 %"), tr("Flexible funds %", "机动资金占比 %"),
    tr("Reserve return %", "备用金年化 %"),
    tr("Core return in CNY %", "人民币核心年化 %"), tr("Stock picks return %", "精选仓年化 %"),
    tr("Flexible funds return %", "机动资金年化 %"), tr("Annual inflation %", "年通胀 %"),
    tr("Base withdrawal rate %", "持平提取率 %"), tr("AI subscriptions", "AI 订阅"),
    tr("Food and transport", "饮食和交通"), tr("Electronics", "电子产品月均"),
    tr("Other (housing, health, etc.)", "其他（住房、医保等）"),
    tr("Monthly net income on break", "停工后每月净收入"), tr("USD share of core %", "核心仓中美元占比 %"),
    tr("USD asset return %", "美元资产年化 %"), tr("Annual USD/CNY change %", "美元兑人民币年变动 %"),
    tr("Retirement years", "退休模拟年数"),
  ]
  var plan: Plan? {
    var fields = values
    if salaryMode { fields[3] = "0" }
    var v = fields.compactMap {
      Double($0.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces))
    }
    guard v.count == 23 else { return nil }
    v[2] = v[14...17].reduce(0, +)
    guard v[14...19].allSatisfy({ $0 >= 0 }), v[19] <= 100,
      v[20...21].allSatisfy({ $0 > -100 && $0 <= 100 }), v[22] >= 1, v[22] <= 100,
      v[22].rounded() == v[22], v.allSatisfy({ $0.isFinite && abs($0) < 1e14 }),
      v[0...7].allSatisfy({ $0 >= 0 }), v[2] > 0, v[4] > 0, v[6] + v[7] <= 100,
      v[8...12].allSatisfy({ $0 > -100 && $0 <= 100 }), v[13] > 0, v[13] <= 100
    else { return nil }
    var salary: Double?
    if salaryMode {
      guard let income = Double(pay.replacingOccurrences(of: ",", with: "")), income >= 0,
        income < 1e14
      else { return nil }
      salary = income
      v[3] = income - v[2]
    }
    return Plan(hidden: Freedom.shared.current.hidden, v: v, salary: salary, example: v == Plan().v)
  }
  func row(_ title: String, _ value: String) -> some View {
    HStack {
      Text(title).foregroundStyle(.secondary)
      Spacer()
      Text(value).bold().monospacedDigit()
    }.lineLimit(1).minimumScaleFactor(0.7)
  }
  func section(_ title: String, _ range: Range<Int>) -> some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(title).font(.headline).foregroundStyle(.teal)
      ForEach(range, id: \.self) { i in
        HStack {
          Text(labels[i])
          Spacer()
          TextField("", text: $values[i]).multilineTextAlignment(.trailing).frame(width: 112)
            .accessibilityLabel(labels[i])
        }
      }
    }
  }
  func target(_ name: String, _ amount: Double, _ m: Int?, _ p: Plan) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text(name).bold()
        Spacer()
        Text(when(m)).font(.title3.bold()).foregroundStyle(.teal)
      }
      ProgressView(value: min(1, p.total / amount)).tint(.teal)
      row(tr("Target ¥", "目标 ¥") + num(amount), tr("Gap ¥", "还差 ¥") + num(max(0, amount - p.total)))
      if let m, m > 0 {
        Text(tr("\(remaining(m)) of work left", "还需 \(m/12) 年 \(m%12) 个月")).font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }
  func budget(_ p: Plan) -> some View {
    VStack(alignment: .leading, spacing: 9) {
      row(tr("Monthly spending", "每月合计"), "¥" + num(p.v[2]))
      GeometryReader { g in
        HStack(spacing: 0) {
          ForEach(14...17, id: \.self) { i in
            Rectangle().fill([Color.teal, .blue, .orange, .purple][i - 14]).frame(
              width: g.size.width * p.v[i] / p.v[2])
          }
        }.clipShape(Capsule())
      }.frame(height: 8)
      row(tr("Annual spending", "全年支出"), "¥" + num(p.v[2] * 12))
    }.padding(12).background(.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
  }
  func results(_ p: Plan) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        VStack(alignment: .leading) {
          Text(tr("Runway incl. investments (mo)", "含投资可停工 · 月"))
          Text(num(p.months, 1)).font(.system(size: 34, weight: .bold, design: .rounded))
        }
        Spacer()
        VStack(alignment: .trailing) {
          Text(tr("Cash only · ", "只用现金 ") + num(p.v[0] / p.v[2], 1) + tr(" mo", " 个月"))
          Text(tr("Assets ¥", "可用资产 ¥") + num(p.total)).bold()
        }
      }.padding(14).background(.teal.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
      target(tr("Break · ", "停工 ") + p.stopYears + tr(" yr", " 年"), p.stop, p.projection().stop, p)
      target(tr("Partial independence with income", "半自由 · 保留收入"), p.half, p.halfTime, p)
      target(tr("Base · Financial independence", "持平 · 首年门槛"), p.goal, p.projection().long, p)
      Divider()
      HStack {
        Text(tr("Scenario", "社会情景 · 自由存款")).bold()
        Spacer()
        Text(tr("Initial withdrawal rate / Target / Estimated date", "首年提取率 / 目标 / 预计达标")).font(
          .caption
        ).foregroundStyle(.secondary)
      }
      ForEach(0..<3) { i in
        let q = p.scenario(i)
        HStack {
          Circle().fill(Face.colors[i]).frame(width: 8, height: 8)
          Text(Plan.climates[i])
          Text(num(q.v[13], 2) + "%").foregroundStyle(.secondary)
          Spacer()
          Text(q.targetLabel).bold()
          Text(when(q.projection().long)).frame(width: 102, alignment: .trailing)
        }.monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
      }
      Text(
        tr(
          "Downside and upside use 5/6 and 7/6 of the base withdrawal rate. These scenarios are illustrative.",
          "低迷和上升的提取率分别为持平的 5/6、7/6。情景为假设，非市场预测。")
      ).font(.caption).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }
  func allocation(_ p: Plan) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      row(
        tr("Allocation today", "今天按计划分配"),
        tr("Reserve gap ¥", "备用金缺口 ¥") + num(max(0, p.reserve - p.total)))
      ForEach(0..<4) { i in
        HStack {
          Circle().fill([Color.teal, .blue, .orange, .purple][i]).frame(width: 8, height: 8)
          Text(
            [
              tr("Emergency reserve", "备用金"), tr("Core", "核心仓"), tr("Stock picks", "精选仓"),
              tr("Flexible funds", "机动资金"),
            ][i])
          Spacer()
          if i > 0 { Text(num(p.weights[i - 1] * 100, 1) + "%").foregroundStyle(.secondary) }
          Text("¥" + num(p.allocation[i])).bold().frame(minWidth: 110, alignment: .trailing)
        }
      }
      Text(
        tr("If core and stock picks fall 50%, assets cover ", "若核心仓和精选仓立即跌 50%，可撑 ")
          + num(p.stressed, 1) + tr(" months.", " 个月。")
      ).font(.callout).foregroundStyle(
        .orange)
      Divider()
      row(tr("Core return in CNY", "核心仓 · 人民币计价年化"), num(p.core, 2) + "%")
      row(
        tr("Real return excluding reserve", "扣除通胀后 · 不含备用金"),
        num((p.rate - p.v[12]) / (100 + p.v[12]) * 100, 2) + "%")
      Text(tr("Compare core / stock picks / flexible funds", "配置对比 · 核心 / 精选 / 机动")).bold()
      ForEach([[100.0, 0, 0], [80, 0, 20], [60, 10, 30]], id: \.self) { w in
        let alt = alternative(p, w)
        Button {
          values[6] = String(Int(w[1]))
          values[7] = String(Int(w[2]))
        } label: {
          HStack {
            Text(w.map { num($0) }.joined(separator: " / "))
            Spacer()
            Text(when(alt.projection().long))
            Image(systemName: "arrow.up.left.circle")
          }
        }.buttonStyle(.plain)
      }
      Divider()
      Text(
        tr("Withdrawals from the base target · ", "从完全自由门槛开始提款 · ") + num(p.v[22]) + tr(" yr", " 年")
      ).bold()
      row(tr("Base returns", "按基准回报"), p.duration(crash: false))
      row(tr("50% stock loss at retirement", "退休即遇股票跌 50%"), p.duration(crash: true))
      Text(
        tr(
          "Monthly spending stays constant in real terms. The stress test assumes a one-time loss followed by base returns. Both cases exclude earned income.",
          "每月末按当前购买力支出，不计兼职收入。压力情景仅在起点下跌一次，此后恢复基准回报。")
      ).font(.caption).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }
  func alternative(_ p: Plan, _ w: [Double]) -> Plan {
    var q = p
    q.v[6] = w[1]
    q.v[7] = w[2]
    return q
  }
  var body: some View {
    VStack(spacing: 14) {
      HStack {
        Image(systemName: "hourglass").foregroundStyle(.teal)
        Text(tr("FreedomGauge", "自由刻度")).font(.title2.bold())
        Spacer()
        Text(message).foregroundStyle(.secondary)
      }
      Picker("", selection: $tab) {
        Text(tr("Budget and timeline", "收支与自由时间")).tag(0)
        Text(tr("Allocation and retirement", "资产配置与退休测试")).tag(1)
      }.pickerStyle(.segmented).labelsHidden()
      HStack(alignment: .top, spacing: 22) {
        VStack(alignment: .leading, spacing: 12) {
          if tab == 0 {
            section(tr("Assets in CNY", "现有资产 · 人民币"), 0..<2)
            section(tr("Monthly spending averaged over the year", "每月支出 · 按全年金额分摊"), 14..<18)
            if let p = plan { budget(p) }
            Picker(tr("Monthly cash flow", "每月收支"), selection: $salaryMode) {
              Text(tr("Take-home pay", "填到手工资")).tag(true)
              Text(tr("Enter savings", "直接填结余")).tag(false)
            }.pickerStyle(.segmented).labelsHidden()
            if salaryMode {
              HStack {
                Text(tr("Monthly take-home pay", "每月到手工资"))
                Spacer()
                TextField(tr("Net pay", "税后月收入"), text: $pay).frame(width: 112)
                  .multilineTextAlignment(.trailing)
              }
              if let p = plan { row(tr("Monthly savings", "每月结余"), "¥" + num(p.v[3])) }
            } else {
              section(tr("Monthly savings after expenses", "扣除支出后的月结余"), 3..<4)
            }
            section(tr("Career break", "停工目标"), 4..<5)
            section(tr("Partial independence · Ongoing income", "半自由 · 仅计持续收入"), 18..<19)
            Text(
              tr(
                "Full independence assumes no earned income. Count each asset only once.",
                "完全自由按停工后零收入计算。现金与投资请勿重复填写。")
            ).font(.caption).foregroundStyle(
              .secondary
            ).fixedSize(horizontal: false, vertical: true)
          } else {
            section(tr("Set aside the reserve first, then split the rest", "先留备用金，余款按比例分"), 5..<8)
            section(tr("Net annual returns and withdrawal rate", "税费后名义年化与提取率"), 8..<14)
            section(tr("Overseas investments and retirement", "境外投资与提款"), 19..<23)
            Text(
              tr(
                "China · Dec 2026. Reserve 0.5%, flexible funds 1.1%, assumed inflation 2%. For global returns already in CNY, use the CNY core field and set USD share to 0. A positive USD/CNY change means a stronger dollar.",
                "中国参考值 · 2026.12  备用金 0.5%，机动 1.1%，长期通胀假设 2%。已按人民币折算的全球指数可直接填入人民币核心年化，美元占比留 0。单独填美元收益时，美元升值填正数。"
              )
            ).font(.caption)
              .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
          }
        }.frame(width: english ? 350 : 280)
        Divider()
        Group {
          if let p = plan {
            if tab == 0 { results(p) } else { allocation(p) }
          } else {
            Text(
              tr(
                "Check the numbers. Retirement years must be a whole number from 1 to 100. USD share must be 0–100%. Spending, break length and withdrawal rate must be positive. Stock picks and flexible funds together cannot exceed 100%. Returns and inflation must be above −100% and at most 100%. Other amounts and months cannot be negative.",
                "请填写有效数字。退休模拟年数为 1–100 的整数。美元占比为 0–100%。支出、停工年数和提取率必须大于零。精选与机动比例合计不超过 100%。年化与通胀需大于 −100% 且不超过 100%。其余金额与月数不能为负。"
              )
            )
          }
        }.frame(width: english ? 405 : 345)
      }
      Divider()
      HStack {
        Button(tr("How it works", "测算说明")) {
          let a = NSAlert()
          a.messageText = tr("Calculations in today’s CNY", "按今天的购买力计算")
          a.informativeText = tr(
            """
            Runway divides cash and liquid investments by monthly spending. The desktop card counts only cash. A break costs annual spending times years off, including the reserve, assuming zero real return during the break.

            Financial independence requires a separate reserve plus annual spending divided by the initial withdrawal rate. Partial independence uses only the spending gap after ongoing income. A withdrawal rate is not an investment return. Fixed returns cannot guarantee lifelong income.

            Each month, set aside the reserve and rebalance the rest across diversified core funds, individual stock picks and flexible funds (cash or short bonds). The core takes the remaining share. Real monthly return = [(1 + nominal annual return) ÷ (1 + inflation)]^(1/12) − 1. Savings are added at month end in today’s money. Each goal assumes uninterrupted work for up to 100 years.

            Downside and upside use 5/6 and 7/6 of the base withdrawal rate and shift core returns by −2 and +2 percentage points. Downside also adds one point to inflation. Returns are deterministic. Save again when your balance changes to refresh the snapshot.
            """,
            """
            当前可停工月数 = 现金与可变现投资之和 ÷ 月支出。停工目标 = 年支出 × 年数，包含备用金，停工期间按零实际回报估算。

            长期目标 = 备用金 + 年支出 ÷ 首年提取率。备用金单独保留。半自由只对支出缺口应用提取率。退休测试采用固定回报，不能保证终身可持续。提取率与收益率不同。

            备用金按月支出留足，余款投入核心仓（分散指数）、精选仓（个股）和机动资金（现金或短债）。核心占剩余比例。每月按目标比例重新分配，实际月回报 = [(1 + 名义年化) ÷ (1 + 通胀)]^(1/12) − 1。月末追加固定购买力的储蓄。最多测算 100 年，两个目标独立，期间不停工。

            收益假设仅供试算。实际回报会波动，低迷和上升分别采用持平提取率的 5/6 和 7/6。低迷情景将核心年化下调 2 个百分点、通胀上调 1 个百分点，上升情景将核心年化上调 2 个百分点。未模拟随机回报。组件显示保存时的快照，余额变化后请重新填写并保存。
            """)
          a.runModal()
        }
        Spacer()
        Button(tr("Load sample", "恢复示例")) {
          values = Plan().v.map { String($0) }
          salaryMode = true
          pay = "18000"
        }
        Button(
          feedback.isEmpty
            ? tr("Save and update widget", "保存并更新组件") : tr("✓ Saved · Refresh again", "✓ 已保存，再次刷新")
        ) {
          guard let p = plan else { return }
          do {
            try p.save()
            guard Plan.read()?.v == p.v else { throw CocoaError(.fileReadCorruptFile) }
            Freedom.shared.current = p
            Freedom.shared.drawCard()
            feedback = p.date.formatted(date: .omitted, time: .standard)
            message = tr("Saved locally at ", "已保存到本机 · ") + feedback
            WidgetCenter.shared.reloadTimelines(ofKind: "FreedomPlan")
            checkWidgets()
          } catch {
            feedback = ""
            message = tr("Save failed · ", "保存失败 · ") + error.localizedDescription
          }
        }.disabled(plan == nil).buttonStyle(.borderedProminent)
      }
      HStack {
        if !feedback.isEmpty {
          Label(tr("Saved at ", "本机已保存 ") + feedback, systemImage: "checkmark.circle.fill")
            .foregroundStyle(.green)
        }
        Spacer()
        Text(status).font(.callout)
      }.frame(height: 20)
    }.padding(20).frame(width: english ? 850 : 720, height: 744).onAppear { checkWidgets() }
      .onChange(
        of: values + [pay, String(salaryMode)]
      ) {
        feedback = ""
        message = tr("Unsaved changes", "试算中 · 尚未保存")
      }
  }
}
