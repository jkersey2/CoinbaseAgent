# Hummingbot Windows MVP

This is a low-cost, safety-first setup for getting a first trading bot running on Windows.

## Recommended shape

- Use Hummingbot Client, not Hummingbot API
- Run locally, not on a paid VPS
- Skip AI features for now
- Paper trade first
- Use Coinbase only after the strategy behaves the way you expect

## What you need

- Git
- Docker Desktop
- WSL2 enabled
- Ubuntu installed in WSL
- CPU virtualization enabled in BIOS or UEFI
- A completed reboot after WSL installation

The Hummingbot Client quickstart says Windows users should install Docker Desktop, enable WSL2, install Ubuntu, and run the commands inside the Ubuntu terminal.

## Common blockers on Windows

Two common blockers are:

- Windows needs a reboot after WSL and Ubuntu installation
- BIOS-level virtualization is disabled, so Docker Desktop cannot run yet

Before doing anything else:

1. Reboot Windows
2. Enter BIOS or UEFI settings
3. Enable AMD virtualization, usually shown as `SVM`, `SVM Mode`, or `AMD-V`
4. Boot back into Windows
5. Re-run `powershell -ExecutionPolicy Bypass -File .\scripts\check-prereqs.ps1`

## Setup steps

Run these commands in Ubuntu, not in PowerShell:

```bash
git clone https://github.com/hummingbot/hummingbot.git
cd hummingbot
make setup
make deploy
docker attach hummingbot
```

After attaching:

1. Set the Hummingbot password
2. Open the client config and enable paper trading support for Kraken
3. Create the first strategy

## Enable paper trading

The official paper trade doc says you can add exchanges to the `paper_trade` section of `conf_client.yml`, and then the exchange becomes available with the `_paper_trade` suffix.

Example `conf_client.yml` section:

```yaml
paper_trade:
  paper_trade_exchange:
    - kraken
```

After that, `kraken_paper_trade` should be available when Hummingbot asks for the maker spot connector.

You can also switch connectors from inside the client with `config exchange`.

## First strategy

Start with:

- Strategy: `pure_market_making`
- Connector: `kraken_paper_trade`
- Trading pair: `ETH-USD`

Recommended starting posture:

- Wide spreads, not tight spreads
- Small simulated order sizes
- Refresh orders every 60 seconds or slower
- No inventory tricks yet
- No second market or hedge logic yet

If Hummingbot asks for spread values, start around:

- `bid_spread`: `1.00`
- `ask_spread`: `1.00`

If it asks for size, start small enough that a few fills will not dominate the session. In paper mode, the point is learning the bot behavior, not maximizing simulated PnL.

## Seed paper balances

Inside Hummingbot, these commands are useful:

```text
balance paper
balance paper USD 1000
balance paper ETH 1
```

That gives you a clean paper account for an `ETH-USD` strategy.

## Commands you will use a lot

```text
create
start
status
history
balance
balance paper
stop
exit
```

## Safety settings

Even in paper mode, use the same habits you want in live trading:

- Turn on the kill switch
- Use small size
- Review `history` after each session
- Stop after a short session and adjust one variable at a time

The kill switch doc shows you can configure it with:

```text
config kill_switch_mode
config kill_switch_mode.kill_switch_rate
```

For a first practice session, a stop threshold like `-2` or `-3` percent is reasonable.

## First session checklist

1. Run the bot for 1 to 2 hours only
2. Check whether orders are being placed and refreshed as expected
3. Review `history`
4. Note how many fills happened
5. Change only one setting for the next session

## Coinbase plan

Do not start on `coinbase_advanced_trade`.

The current Hummingbot Coinbase connector page says:

- connector id: `coinbase_advanced_trade`
- order type support: `LIMIT`
- paper trading: not available

That means Coinbase should be phase two, after you are comfortable with the bot on paper.

## Next move after paper trading

Once the paper workflow feels stable, pick one of these:

1. Move the same market making setup to a live exchange with tiny size
2. Build a lightweight custom Coinbase bot for spot trading
3. Revisit AgentKit only if you specifically want onchain wallet actions or AI-assisted orchestration

## Notes

- This guide is intended for education and workflow setup.
- It is not financial advice.
- Do not commit exchange credentials, secrets, or environment files to source control.

## Sources

- [Hummingbot Client Quickstart](https://hummingbot.org/installation/hummingbot-client/)
- [Hummingbot Paper Trade](https://hummingbot.org/client/global-configs/paper-trade/)
- [Hummingbot Coinbase Connector](https://hummingbot.org/exchanges/coinbase/)
- [Hummingbot Kill Switch](https://hummingbot.org/client/global-configs/kill-switch/)
