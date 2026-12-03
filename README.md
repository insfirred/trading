# Moon Stocks

A real-time stock trading simulator built with Flutter. Features live price updates, multiple watchlists, buy/sell orders, and a portfolio view with live P&L — all powered by a mock NSE feed of 10 Indian stocks.

## Demo

[Watch the demo video](https://drive.google.com/file/d/1bjy6Sr2-9Ya_gg1BkrH-ydR2w3SXKy7U/view?usp=sharing)

## Features

- **Live Market** — 10 stocks with real-time LTP, change, change %, breadth bar, and configurable tick rate
- **Watchlists** — Create, rename, delete lists. Add/remove stocks, drag to reorder. Persisted via Hive
- **Buy/Sell Ticket** — Market orders with live price updates, quantity stepper, inline validation, balance/holdings checks
- **Holdings** — Portfolio with live P&L (per-stock and aggregate), sortable by P&L, symbol, or value
- **Price Flash** — Green/red cell flash on each tick (450ms fade)
- **Persistence** — Watchlists, wallet balance, holdings, and order history survive app restarts

## Tech Stack

- Flutter & Dart
- flutter_bloc (state management)
- go_router (navigation)
- hive_ce (local persistence)

## Run

```bash
git clone <repo-url>
cd trading_app
flutter pub get
flutter run
```

Requires Flutter 3.22+ and Dart 3.7+.

## Architecture

```
lib/src/
  core/
    mock_market/    # Price feed (configurable tick rate)
    portfolio/      # Wallet, holdings, orders (BLoC + Hive)
    router/         # GoRouter + shell navigation
    theme/          # Dark theme, design tokens
  features/
    market/         # Live market screen
    watchlist/      # Watchlist CRUD + persistence
    ticket/         # Buy/sell order form + confirmation
    holdings/       # Portfolio view with live P&L
```

Clean architecture per feature: `domain/` (models, repo interface) → `data/` (Hive impl) → `presentation/` (BLoC, pages, widgets).
