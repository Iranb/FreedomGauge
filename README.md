# FreedomGauge

**English** · [简体中文](README.zh-CN.md)

A macOS desktop card and native widget that show how long your cash would last if you stopped working today, how much longer to work before a planned break, and how much you’d need for financial independence. All amounts are in Chinese yuan (CNY).

![Desktop card showing 30 months of cash and 8 years 3 months of work left before a ten-year break](Screenshots/desktop.png)

[Download in English](https://github.com/Iranb/FreedomGauge/releases/latest/download/FreedomGauge.zip) · [下载中文版](https://github.com/Iranb/FreedomGauge/releases/latest/download/FreedomGauge-zh.zip) · [Release notes](https://github.com/Iranb/FreedomGauge/releases/latest)

## Get started

1. On an Apple silicon Mac running macOS 15 or later, unzip `FreedomGauge.zip`, move `FreedomGauge.app` to Applications and open it. The builds are ad hoc signed and have no Apple notarization. If macOS blocks the download, you can [build from source](#build-and-test).
2. Review the prefilled amounts on first launch. To reopen settings, click the sliders on the desktop card. Enter cash, liquid investments and spending. Choose **Take-home pay** to calculate monthly savings or **Enter savings** to enter the amount directly. Use **Allocation and retirement** to adjust returns, inflation, exchange rates and the withdrawal rate.
3. Click **Save Plan**. The desktop card updates immediately and stays visible when you close settings. Click the eye to hide or show your cash balance.
4. For the native widget, right-click the desktop, choose **Edit Widgets** and search for **FreedomGauge**. Click the widget to open settings. macOS controls its refresh schedule.

To switch languages, quit the app and replace it with the other build. Keep only one installed. Both builds share your saved plan. The Chinese app and widget are called **自由刻度**.

## Read the estimates

The fictional example has ¥300,000 in cash, ¥18,000 in monthly take-home pay and ¥10,000 in monthly expenses. That gives **30 months of cash today**. With ¥8,000 saved each month, the model estimates **8 years and 3 months of work** to fund a ten-year break. The long-term targets below include a separate ¥60,000 emergency reserve.

| Scenario | Initial withdrawal rate | Independence target | Annual core return | Inflation |
|---|---:|---:|---:|---:|
| Downside | 2.5% | ¥4,860,000 | 3% | 3% |
| Base | 3% | ¥4,060,000 | 5% | 2% |
| Upside | 3.5% | ¥3,488,600 | 7% | 2% |

**Independence target = emergency reserve + annual spending ÷ initial withdrawal rate.** The card rounds targets of ¥10,000 or more up to the next ¥100 and rounds cash runway down to a tenth of a month. Settings also show runway including liquid investments.

The base case uses your inputs. Downside and upside multiply the withdrawal rate by 5/6 and 7/6 respectively and shift both CNY and USD core returns by −2 and +2 percentage points. Downside adds one percentage point to inflation. These are planning scenarios. Returns and inflation affect the timeline, while the withdrawal rate sets the target for a given budget and reserve.

![Monthly budget, career break, partial independence and projected dates for three scenarios](Screenshots/settings.png)

## China planning assumptions

The December 2026 defaults are editable. The app works offline.

- The [National Bureau of Statistics](https://www.stats.gov.cn/sj/zxfbhjd/202612/t20261209_1966050.html) reported a 0.9% average year-on-year CPI increase for January–November 2026. The model assumes 2% annual cost growth for long-term planning, using the [2026 government work report](https://www.jsxf.gov.cn/xwzx/szyw/zyjs/art/2026/art_2309861227ed46c98b022e79abfce163.html) annual target as a reference. Actual inflation may differ.
- Flexible funds use 1.1%, based on the 1.11% one-year [Chinese government bond yield](https://yield.chinabond.com.cn/cbweb-czb-web/czb/moreInfo?locale=cn_ZH&nameType=1) on December 11, 2026. The reserve assumes 0.5% for a mix of demand and short-term deposits. See [ICBC deposit rates](https://icbc.com.cn/icbc/个人金融/存款/活期存款/活期存款1.htm).
- The model assumes 5% annual returns for both the core portfolio and individual stocks, 0% annual USD/CNY change and a 3% base withdrawal rate. After reserving six months of spending, the default split is 80% core, 0% individual stocks and 20% flexible funds.

## Model and privacy

- Each month the model funds the reserve first, then rebalances the rest. Enter nominal annual returns after taxes and fees. For USD assets, it multiplies the asset and exchange-rate growth factors. Real monthly return is `((1 + nominal annual return) / (1 + inflation))^(1/12) - 1`.
- A break costs annual spending times years off, assuming zero real return during the break. Partial independence covers the spending gap after ongoing income. Full independence assumes no earned income.
- Projections start from cash plus liquid investments and add savings at month end in today’s purchasing power. Each goal is simulated independently for up to 100 years. The retirement test starts at the base target and compares steady returns with a 50% stock loss at retirement. Fixed returns cannot capture market volatility or guarantee lifelong income.
- The widget shows a snapshot from the last save. Update balances manually. The small widget shows time to a break and three targets. Medium and large widgets also show time to each target.
- Your plan stays in `~/Library/Application Support/local.hyq.FreedomPlan/plan.json`. The app never connects to banks or uploads your data. Hiding savings masks the balance on the card and widget. The file remains unencrypted, and someone who knows monthly spending can estimate the balance from runway.

## Build and test

With Xcode, Swift and Python 3 installed, run these commands from the repository root.

```sh
bash build.sh                 # FreedomGauge.zip (English)
bash build.sh zh              # FreedomGauge-zh.zip (Simplified Chinese)
swiftc Sources/Model.swift Tests/main.swift -o /tmp/FreedomGaugeTests
/tmp/FreedomGaugeTests
swiftc -D CHINESE Sources/Model.swift Tests/main.swift -o /tmp/FreedomGaugeTestsZH
/tmp/FreedomGaugeTestsZH
```

[MIT License](LICENSE)
