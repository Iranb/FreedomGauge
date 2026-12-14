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
precondition(plan.allocation.reduce(0,+) == plan.total)
precondition(remaining(0) == "已达标")
precondition(remaining(99) == "8年3个月")
precondition(demo.projection().stop == 99)
precondition(demo.projection().long == 331)
precondition(demo.scenario(0).projection().long == 645)
precondition(demo.scenario(2).projection().long == 247)
precondition(demo.projection(-10000).stop == nil)
print("通过")
