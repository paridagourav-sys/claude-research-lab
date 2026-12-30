# Claude Research Lab

How I use Claude to research companies from public filings: the prompts, checklists and queries behind my [published work](https://gouravparida.online/research/), with data you can rerun.

I'm Gourav. I spent four years in executive and market research at EY's Center for Executive Leadership. Everything here comes from my own independent work on public sources. It contains nothing from any employer or client.

## Try it

```
git clone https://github.com/paridagourav-sys/claude-research-lab
cd claude-research-lab
python3 sql/run.py
```

That needs Python and nothing else. Each query file says which figure you should get.

| Query | Article or note it comes from |
|---|---|
| [CEO pay measures](sql/01_ceo_pay_measures.sql) | [What one disclosure measure can't tell you about CEO pay](https://gouravparida.online/research/ceo-pay-disclosures/) |
| [Capex against cash flow](sql/02_capex_to_cash_flow.sql) | [Who's paying for the AI build-out?](https://gouravparida.online/research/ai-build-out/) |
| [Sudden CEO exits](sql/03_sudden_ceo_exits.sql) | [What happens to a company when its CEO leaves overnight?](https://gouravparida.online/research/nvidia-ceo-succession/) |
| [Players kept](sql/04_players_kept.sql) | [Does it matter if everyone stops playing your game?](https://gouravparida.online/research/game-player-counts/) |
| [Launch peak against month 3](sql/05_launch_peak_vs_month_3.sql) | [Does a big launch mean a game will last?](https://gouravparida.online/research/game-launch-peaks/) |
| [Two CEOs, one name](sql/06_two_ceos_one_name.sql) | [Checking a tool against the filing](case-notes/two-ceos-one-name.md) |

## What's in here

[`CLAUDE.md`](CLAUDE.md) holds the rules Claude follows when I research. Claude Code reads it automatically when you work in this folder.

[`prompts/`](prompts/) has one prompt per stage, from finding a question to attacking your own draft.

[`checklists/`](checklists/) covers reading a filing and checking a piece before it goes out.

## What I use, and where

[`CAPABILITIES.md`](CAPABILITIES.md) lists the tools behind my research and side projects: SQL, edgartools, pandas, scikit-learn, NumPy, Streamlit, Plotly, Pydantic, FastAPI, OR-Tools and PuLP. Each has the job it did and the code that did it.

## What the checks have caught

Before publishing the CEO pay piece I compared 15 companies with their proxy statements. Every extracted measure matched, one company's list was missing from the structured data, and 4 of about 70 measures were in the wrong category. I fixed the rules and reran all 197 companies.

I also check the tools. Running [edgartools](https://github.com/dgunning/edgartools) on companies from the same study showed it could pair one CEO's name with another's pay. [The note](case-notes/two-ceos-one-name.md) has the seven filings and how to check.

## Data

`data/` holds small tables built from SEC filings, company releases and public market and player data. The share-price results are returns calculated from Nasdaq and Wall Street Journal daily prices. The player figures are percentages and ratios calculated from Steam Charts and Steam review totals; launch peaks appear only as ranks. The Steam ID in each row lets you look a game up. These are snapshots as of each article's date. Nvidia reinstated Jensen Huang on 22 November 2026, after the CEO-exit piece was written.

Nothing here is investment advice.

## Disagree with something?

Open an issue. I'd like to hear where a number or a method looks wrong.

Code and templates are MIT licensed. The underlying data belongs to its original sources.
