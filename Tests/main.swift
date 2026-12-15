import Foundation

let demo = Plan()
let expected = [4860000.0, 4060000.0, 120000 / 0.035 + 60000]
for i in 0..<3 {
  let q = demo.scenario(i)
  precondition(abs(q.goal - expected[i]) < 0.01)
  precondition(q.reserve == 60000 && q.total == demo.total)
  print(Plan.climates[i], q.targetLabel, q.projection().long as Any)
}
var plan = demo
plan.v[0] = 0
plan.v[3] = 0
precondition(plan.projection().long == nil)
plan.v[0] = plan.goal
precondition(plan.projection().long == 0)
plan.v[13] = 4
precondition(plan.scenario(0).goal > plan.goal && plan.goal > plan.scenario(2).goal)
precondition(plan.allocation.reduce(0, +) == plan.total)
precondition(remaining(0) == (english ? "Ready now" : "已达标"))
precondition(remaining(99) == (english ? "8y 3mo" : "8年3个月"))
precondition(demo.projection().stop == 99)
precondition(demo.projection().long == 331)
precondition(demo.scenario(0).projection().long == 645)
precondition(demo.scenario(2).projection().long == 247)
precondition(demo.projection(-10000).stop == nil)
precondition(remaining(12) == (english ? "1y" : "1年"))
precondition(remaining(7) == (english ? "7mo" : "7个月"))
precondition(demo.scenario(2).targetLabel == (english ? "¥3,488,600" : "348.86 万"))
print(tr("Passed", "通过"))
var fractional = demo
fractional.v[0] = 309999
precondition(fractional.cashRunway == "30.9")
precondition(remaining(nil) == (english ? "Not within 100y" : "100 年内未达"))
