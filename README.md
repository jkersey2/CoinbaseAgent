# CoinbaseAgent

This repo is a practical starting point for a low-cost trading bot setup on Windows.

The current recommendation is to start with Hummingbot Client in paper-trading mode instead of building a custom AI agent first. That keeps costs down, avoids unnecessary model spend, and gives you a safer way to validate a strategy before connecting real funds.

## Why this path

- Hummingbot Client is free and open source.
- Paper trading is built in.
- Docker Desktop plus WSL2 is the supported Windows path in the Hummingbot docs.
- The Coinbase connector in Hummingbot does not currently support paper trading, so the cheapest safe path is to paper test on another supported connector first and only move to Coinbase later.

## Start here

1. Run `powershell -ExecutionPolicy Bypass -File .\scripts\check-prereqs.ps1`
2. Read [docs/hummingbot-windows-mvp.md](docs/hummingbot-windows-mvp.md)
3. Install the missing prerequisites the script reports
4. Deploy Hummingbot Client in Ubuntu on WSL2
5. Start with `kraken_paper_trade` and a small pure market making test

## Why this repo exists

This repository is designed to document a low-cost, safety-first path for getting started with trading bot tooling on Windows. It is intentionally biased toward paper trading and operational setup before live capital.

## MVP bot

The first bot should be boring on purpose:

- Strategy: `pure_market_making`
- Exchange: `kraken_paper_trade`
- Market: `ETH-USD`
- Goal: learn the Hummingbot workflow, paper balances, bot controls, and performance tracking
- Non-goal: live trading on day one

## Why not start on Coinbase

Hummingbot's `coinbase_advanced_trade` connector is usable for live spot trading, but the official connector page says paper trading is not available. That makes Coinbase a poor first stop if safety and cost discipline are the priority.

## Notes

- This repository is for setup guidance and experimentation, not financial advice.
- If you publish your own version, avoid committing API keys, exchange credentials, or local environment files.

## Sources

- [Hummingbot Client Quickstart](https://hummingbot.org/installation/hummingbot-client/)
- [Hummingbot Paper Trade](https://hummingbot.org/client/global-configs/paper-trade/)
- [Hummingbot Coinbase Connector](https://hummingbot.org/exchanges/coinbase/)
- [Hummingbot Kill Switch](https://hummingbot.org/client/global-configs/kill-switch/)
