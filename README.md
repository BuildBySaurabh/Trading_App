# TradeDesk – Flutter Trading Application

A locally simulated stock trading application built with Flutter. TradeDesk brings together live market updates, watchlist management, Buy/Sell orders, and portfolio tracking in one responsive interface.

The application uses a simulated NSE market feed, so you can explore the trading workflow without connecting to a real exchange, external API, or backend.

**Built with:** Flutter · Dart · Riverpod · Hive CE · Decimal

---

## Screenshots

Screenshots of the application running locally.

<!-- Replace these image paths with your actual screenshots. -->


## Screenshots

<div align="center">

### Market Dashboard & Watchlists

<table>
  <tr>
    <td width="50%">
      <img width="1913" height="940" alt="Market" src="https://github.com/user-attachments/assets/a8bc1de9-1bbc-49f5-9695-03f423b02cc2" />
      <p align="center">Market Dashboard</p>
    </td>
    <td width="50%">
      <img width="1918" height="941" alt="Watchlist" src="https://github.com/user-attachments/assets/d5226279-1a28-4c15-a611-be4e9aee4ab3" />
      <p align="center">Watchlists</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img width="1913" height="941" alt="Trade" src="https://github.com/user-attachments/assets/67e81ab4-bdfc-4901-84e6-6b89ef587151" />
      <p align="center">Trading</p>
    </td>
    <td width="50%">
      <img width="1916" height="938" alt="Holding" src="https://github.com/user-attachments/assets/164f7422-798c-46ce-ad4c-eada11a91e9a" />
      <p align="center">Holdings</p>
    </td>
  </tr>
</table>

### Order History

<img width="1917" height="934" alt="Order History" src="https://github.com/user-attachments/assets/567f0caf-7a95-41bd-9a68-93a0211a56c1" />
</div>

---

## Project Walkthrough

<div align="center">
  <video src="https://github.com/user-attachments/assets/931a40e7-4627-4a5e-a1e1-57fb1e8bca1b"
         width="75%"
         controls>
  </video>
</div>

---

## Features

### Market Dashboard
- Live simulated prices for 10 NSE-listed stocks.
- Simulated NIFTY 50 and SENSEX overview.
- Market breadth showing advancing and declining stocks.
- Stock table with LTP, daily change, percentage change, and sparklines.
- Individual stock details with price history and key statistics.
- Adjustable market feed frequency.

### Multiple Watchlists
- Create, rename, and delete watchlists.
- Add or remove stocks.
- Search stocks by symbol or company name.
- Reorder stocks using drag and drop.
- Automatically save watchlists locally.

### Simulated Market Feed
- Centralized market data service.
- Normal mode: 1 update per second per stock.
- Stress mode: 5 updates per second per stock.
- Custom update frequency from 1 to 10 updates per second.
- Shared price data across the application.
- Selective UI updates to avoid unnecessary widget rebuilds.

### Buy & Sell
- Buy and sell stocks using the latest available simulated price.
- Quantity validation and order confirmation.
- Live estimated order value.
- Wallet balance validation.
- Prevent selling more shares than owned.
- Duplicate order submission protection.
- Decimal-based financial calculations.

### Holdings & Portfolio
- Track quantity and average purchase price.
- View invested amount and current market value.
- Calculate realised and unrealised P&L.
- Sort holdings by name, value, or profit/loss.
- Portfolio value chart and stock allocation.
- Automatically update valuations using the market feed.

### Order History
- View completed Buy and Sell orders.
- Filter orders by transaction type.
- View execution price, quantity, order value, and status.
- Track realised P&L on sell transactions.

---

## Supported Stocks

The application uses exactly 10 stocks:

| Symbol | Company |
|---|---|
| RELIANCE | Reliance Industries |
| TCS | Tata Consultancy Services |
| INFY | Infosys |
| HDFCBANK | HDFC Bank |
| ICICIBANK | ICICI Bank |
| SBIN | State Bank of India |
| ITC | ITC Limited |
| LT | Larsen & Toubro |
| BHARTIARTL | Bharti Airtel |
| AXISBANK | Axis Bank |

**Initial wallet balance:** ₹1,00,000

All prices and index values are simulated. They are not live exchange prices.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application UI |
| Dart | Application development |
| Material 3 | Design system |
| Riverpod 3 | State management |
| GoRouter | Navigation |
| Hive CE | Local persistence |
| Decimal | Financial calculations |
| Flutter Test | Automated testing |

Charts are implemented using Flutter's `CustomPainter`, without an additional chart dependency.

---

## Project Structure

The project follows a feature-based structure, keeping UI, business logic, state management, and persistence separate.

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
├── core/
│   ├── constants/
│   ├── utils/
│   ├── extensions/
│   └── errors/
├── models/
├── services/
├── providers/
├── features/
│   ├── market/
│   ├── watchlist/
│   ├── trading/
│   ├── holdings/
│   ├── orders/
│   └── settings/
└── shared/
    └── widgets/

test/
```

### Architecture

The application uses a simple one-way data flow:

```text
UI Widgets
    ↓
Riverpod Providers
    ↓
Services
    ↓
Local Storage
```

Some important implementation decisions:

- `MarketDataService` acts as the single source of market prices.
- Individual quote providers allow widgets to subscribe to specific stocks.
- `TradingService` contains the order execution and validation rules.
- `AccountNotifier` manages wallet balance, holdings, and order updates.
- Wallet, holdings, and orders are persisted together to keep account state consistent.
- Market ticks are not written to local storage.

---

## Getting Started

You can run TradeDesk locally on Windows, macOS, or Linux with Flutter installed.

### Prerequisites

- Flutter stable SDK.
- Dart SDK 3.9 or newer.
- Android Studio and Android SDK for Android development.
- Chrome for browser-based testing.

Check your Flutter installation:

```bash
flutter doctor
```

Flutter installation guide: https://docs.flutter.dev/get-started/install

### 1. Clone the repository

```bash
git clone https://github.com/BuildBySaurabh/021_Trading_App.git
```

```bash
cd 021_Trading_App
```

Replace the repository URL with the final public GitHub repository URL if the repository name changes.

### 2. Generate platform folders

The repository contains the Dart source code but does not include generated platform folders.

On Windows, run:

```cmd
setup.bat
```

This creates the required Android, Web, and Windows platform files and retrieves the Flutter dependencies.

Alternatively, run:

```bash
flutter create --platforms=android,web,windows --org com.example --project-name trading_app .
flutter pub get
```

You only need to generate the platform folders once.

### 3. Run the application

For Chrome:

```bash
flutter run -d chrome
```

For an Android emulator or connected device:

```bash
flutter run
```

For Windows desktop:

```bash
flutter run -d windows
```

Windows desktop builds require the Visual Studio C++ desktop development tools.

---

## Running Tests

Run the automated test suite:

```bash
flutter test
```

Check the project for static analysis issues:

```bash
flutter analyze
```

The test suite covers:

- Starting wallet balance.
- Buy and Sell transactions.
- Insufficient funds and invalid quantities.
- Selling more shares than owned.
- Average purchase price and partial sells.
- Realised and unrealised P&L.
- Watchlist operations.
- Local persistence.
- Market feed updates and update rates.
- Execution price and duplicate order protection.
- Portfolio calculations.
- Responsive layouts and application flows.

---

## Market Feed Configuration

The simulated feed can be controlled from the `SIM` indicator in the application header.

| Mode | Updates per stock | Total updates |
|---|---:|---:|
| Normal | 1/sec | 10/sec |
| Stress | 5/sec | 50/sec |
| Custom | 1–10/sec | 10–100/sec |

The feed uses a mean-reverting random walk on a ₹0.05 price grid, with prices limited to ±10% of a fixed previous close.

The latest 120 price updates per stock are retained for chart rendering.

To inspect performance under stress conditions:

```bash
flutter run --profile
```

Then open Flutter DevTools and inspect the Performance view.

---

## Trading Calculations

Financial calculations use `Decimal` rather than floating-point arithmetic.

- **Execution price:** Latest available LTP when an order is submitted.
- **Order value:** Execution price multiplied by quantity.
- **Buy:** Deducts the order value from the wallet and increases holding cost.
- **Average price:** Total holding cost divided by quantity.
- **Sell:** Releases the proportional cost of the shares sold.
- **Realised P&L:** Sale proceeds minus the cost released.
- **Unrealised P&L:** Current market value minus remaining holding cost.

Calculations use consistent rounding to two decimal places. Brokerage, taxes, and other trading charges are not applied.

---

## Release APK

To create a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

For a distributable release, configure your own Android signing keystore. Do not commit keystore files or `key.properties` to GitHub.

Guide: https://docs.flutter.dev/deployment/android

---

## Design Notes

- Dark interface designed around financial data readability.
- Green and red indicate positive and negative market movement.
- Prices remain neutral; a separate indicator shows the latest tick direction.
- Sell actions use amber to distinguish them from negative market movement.
- Desktop layouts use a navigation rail and side panels, while smaller screens use bottom navigation.
- Layouts adapt to available screen width.

---

## Limitations

- All market prices and index values are simulated.
- Prices restart from their initial seeds when the application is relaunched.
- Wallet, holdings, watchlists, and orders are stored locally.
- Chart ranges represent retained market updates, not actual hourly, daily, weekly, or monthly exchange history.
- Portfolio charts represent movement during the current application session.
- Only market orders are supported.
- No brokerage, taxes, short selling, or real exchange integration.
- Data belongs to a single local user and is not synced across devices.

---
Python Full Stack Developer | Application Development
- Portfolio: https://portfolio-j3ox.onrender.com

