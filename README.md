# TradeDesk — Flutter Trading App (Assignment 021)

A dark-themed mobile trading app with multiple watchlists, a simulated live
market feed, Buy/Sell tickets and a live holdings view. Everything runs on the
device: no backend, no API keys, no real money.

## Features

- **Market:** simulated NIFTY 50 and SENSEX cards (derived from the ten stocks
  and labelled as simulated), market breadth, a stock table with live LTP,
  day change, day % and sparklines, and a detail panel with a price chart,
  range selector (30 / 60 / all updates) and key figures.
- **Watchlists:** create, rename, delete; add and remove stocks with search;
  drag to reorder (Edit mode); saved across restarts.
- **Live simulated feed:** 10 NSE stocks, 1 update/s (normal) or 5 updates/s
  (stress), adjustable from 1 to 10 without restarting.
- **Trading ticket:** Buy/Sell, live LTP and chart, estimated value, balance,
  validation, duplicate-submission protection and an order receipt.
- **Holdings:** quantity, average price, LTP, invested and current value, P&L
  in ₹ and %, totals, sorting by name, value or P&L, a portfolio value chart
  and an allocation bar.
- **Order history**, with Buy/Sell filter, status and realised P&L on sells.
- **Responsive layout:** bottom navigation on phones; a navigation rail with a
  top bar (search, wallet, feed status) on tablets and desktop; tables and
  side panels where there is room.
- Starting wallet of **₹1,00,000** (resettable in developer settings).

Stocks: RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL,
AXISBANK.

## Technology stack

| Concern | Choice |
|---|---|
| UI | Flutter, Material 3 |
| State | `flutter_riverpod` 3 |
| Navigation | `go_router` 17 |
| Persistence | `hive_ce`, `hive_ce_flutter` |
| Money | `decimal` |
| Tests | `flutter_test` |

Charts are two small `CustomPainter` line charts, so no chart package is needed.

## Colour conventions

- **Green and red mean movement only.** Day change and day % are coloured against
  the previous close. Holdings P&L is coloured against cost.
- **Prices are neutral.** The small arrow beside a price is the last tick, which
  is separate from the day's change.
- **Sell is amber**, so red never appears on an action button.

## Search

- **Global search** (top bar, wide layouts): finds any stock and shows its
  details, or opens the ticket when there is no detail panel.
- **Filter field** (phones): narrows the Market list. Wide layouts have no table
  filter because the table already lists all ten stocks.
- **Trade tab selector**: chooses the stock to trade.

Results rank symbol-prefix matches first, then other symbol matches, then
company names.

## Responsive layout

| Window width | Navigation | Market | Trade |
|---|---|---|---|
| under 720 | Bottom bar (4 tabs; Orders from an icon) | List | Single column |
| 720 and up | Rail (labels shown from 1100) and top bar, Orders tab | Table | Single column below 860 |
| 980 content and up | as above | Table plus detail panel | Two columns |

Scrolling: on phones the whole Market page scrolls. On wide windows the table
scrolls beneath the overview cards when the window is tall enough (body height
of 700 or more) and the whole page scrolls otherwise, so every row can be
reached at any window size. A phone held sideways (under 520 high) keeps the
bottom bar.

On wide windows, tapping a stock in Watchlists or Holdings opens the Trade tab
with that stock selected, so the sidebar stays visible. On phones the ticket
opens as its own page.

## Architecture

```
lib/
  main.dart          opens storage, starts the app
  app/               app widget, router, theme
  core/              constants, money and formatting utilities, errors
  models/            immutable data classes
  services/          pure business logic and persistence (no widgets)
  providers/         Riverpod state, the bridge between services and UI
  features/          market, watchlist, trading, holdings, orders, settings
  shared/widgets/    reusable components (panel, page scaffold, charts)
test/                unit and widget tests
```

Data flows one way: **widgets → providers → services → storage**.

- `MarketDataService` is the only price source. One timer updates all stocks
  and publishes a snapshot.
- `quoteProvider(symbol)` lets a widget listen to one stock. Price cells and
  charts rebuild on ticks; screens and static labels do not.
- Index levels, portfolio history and allocation are calculated from the same
  feed and account providers. Nothing in the UI is hardcoded.
- `TradingService` holds all order rules. `AccountNotifier` is the only code
  that changes wallet, holdings and orders.
- Wallet, holdings and orders are saved as **one record**, so they cannot get
  out of step. Nothing is written on market ticks.

## Prerequisites

- Flutter stable with Dart 3.9 or newer
  ([install guide](https://docs.flutter.dev/get-started/install/windows))
- For Android: Android Studio with the Android SDK, and an emulator or phone
- Check your setup with `flutter doctor`

## Installation and running

The repository contains the Dart source but **not** the generated platform
folders (`android/`, `web/`, `windows/`). Create them once, from the project
folder:

```bat
setup.bat
flutter run
```

On macOS or Linux use `./setup.sh`. The manual equivalent is:

```bash
flutter create --platforms=android,web,windows --org com.example --project-name trading_app .
flutter pub get
flutter run
```

`flutter create` adds missing files and leaves the existing source in place.
After this one-time step, `flutter pub get` and `flutter run` are all you need.
Commit the generated folders to your repository so others can skip it.

- Quickest preview without Android: `flutter run -d chrome`
- `flutter run -d windows` also needs Visual Studio with C++ desktop tools.

## Running tests

```bash
flutter test
flutter analyze
```

The tests cover layouts at phone, tablet and desktop widths, the simulated
indices, portfolio history and allocation, the starting wallet, buy and sell, insufficient funds,
over-selling, invalid quantities, average price, partial sells, P&L,
watchlists, persistence (including a real Hive box), feed updates and rates,
execution price, duplicate submissions and the main UI flows.

## Market feed: normal and stress mode

Open developer settings with the **SIM 1/s** chip in the top bar.

| Mode | Updates per stock | Total quote updates |
|---|---|---|
| Normal | 1 per second | 10 per second |
| Stress | 5 per second | 50 per second |
| Custom | 1–10 per second | 10–100 per second |

The change applies immediately and is remembered. The screen also shows the
measured tick rate.

Prices are a mean-reverting random walk on a ₹0.05 tick grid, limited to ±10%
of a fixed previous close. Volatility is scaled by the rate, so stress mode
updates more often without swinging much harder. The latest 120 prices per
stock are kept in memory for charts.

To check smoothness, run `flutter run --profile` in stress mode and open
DevTools → Performance.

## Trading calculations

All money uses `Decimal`; `double` is used only to draw charts. Rounding is
half away from zero.

- **Execution price:** the LTP read from the feed at the moment of submission.
- **Order value:** `price × quantity` (exact).
- **Buy:** cash decreases by the value; holding cost increases by the value.
- **Average price:** `total cost ÷ quantity`, shown to 2 decimals. The total
  cost is what is stored, so averages never drift.
- **Sell:** cost released = `cost × sold ÷ held`, rounded to paise. Selling
  everything releases exactly the remaining cost.
  Realised P&L = `proceeds − cost released`.
- **Unrealised P&L:** `LTP × quantity − cost`; percentage is against cost.

No brokerage or taxes are applied.

Duplicate orders are blocked three ways: the button locks while submitting, the
account refuses a second order while one is in flight, and an order id cannot
execute twice.

## Release APK

For a demo build (signed with the debug key):

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

For a distributable build, create your own keystore and configure signing as
described in the
[Android deployment guide](https://docs.flutter.dev/deployment/android). Never
commit the keystore or `key.properties`.

## Screenshots

_Add captures after running the app._

| Market | Watchlists |
|---|---|
| _placeholder_ | _placeholder_ |

| Trade ticket | Holdings |
|---|---|
| _placeholder_ | _placeholder_ |

## Known limitations

- Prices are simulated and restart from their seed values on each launch, so
  unrealised P&L can jump after a restart. Wallet, holdings and orders are
  unaffected.
- Chart ranges count updates (30, 60 or all retained, at most 120). Hour, day,
  week and month ranges are not offered because the app keeps no longer history.
- The NIFTY 50 and SENSEX figures are simulated from the ten app stocks and are
  not real index values. High and low in the stock panels cover the last 120
  simulated updates, not a trading day.
- The portfolio chart shows how today's holdings moved over those updates, not
  a history of past portfolio values.
- Market orders only: no limit orders, market hours, charges or short selling.
- Single local user; data is not encrypted or synced.
- Flutter 3.50 deprecates `package:flutter/material.dart` in favour of
  `material_ui`. The app still uses the SDK import, so `analysis_options.yaml`
  silences deprecation messages and `go_router` is held at 17.x. Migrating is a
  separate step.
