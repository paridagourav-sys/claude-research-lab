# Two CEOs, one name: checking a tool against the filing

[edgartools](https://github.com/dgunning/edgartools) is a popular Python library for reading SEC filings. In version 6.8.0, when a proxy statement listed two or more CEOs, it could put one person's name next to another person's pay, or show zero.

## How it showed up

I ran the tool, with Claude, on 20 companies from [my CEO pay study](https://gouravparida.online/research/ceo-pay-disclosures/), where I already had figures to compare against. Seven didn't add up. I then checked those seven against the filing itself. Five companies with a single CEO matched.

| Company | Tool said | The filing shows |
|---|---|---|
| Caterpillar | Creed, $22.2M | $22.2M is Umpleby's; Creed got $17.0M |
| Kroger | McMullen, $14.0M | $14.0M is Sargent's; McMullen got $0.8M |
| Procter & Gamble | Moeller, $19.0M | $19.0M is Jejurikar's; Moeller got $19.1M |
| Johnson Controls | Weidemanis, $16.2M | $16.2M is Oliver's; Weidemanis got $20.0M |
| Netflix | Hastings, $0 | Sarandos got $53.9M, Peters $53.2M |
| Lennar | Beckwitt, $0 | Jaffe got $23.4M, Miller $29.5M |
| Home Depot | No name, $0 | Decker got $16.2M |

Figures are the Summary Compensation Table total for the latest year in each filing. Procter & Gamble is the one to remember: the two totals are close, so the wrong pairing looks right.

## Why

The tool kept one pay figure per year and read the name from a separate field. Nothing tied the two to the same person.

## What happened next

I [reported it](https://github.com/dgunning/edgartools/issues/2272) with steps to reproduce. The maintainer fixed it on the main branch for the next release and checked it on 113 proxies, including Caterpillar, Home Depot and an earlier Procter & Gamble filing. Kroger, Johnson Controls, Netflix and Lennar were not part of that check, so I ran those four on the unreleased fix (29 Dec 2026) and [posted the result](https://github.com/dgunning/edgartools/issues/2272). All 16 dollar figures matched the filings. One gap is left: for Kroger the tool now shows Sargent's pay with no name, because the filing's structured data doesn't tag it.

## Check your own data

- Look for years with more than one CEO column in the Pay versus Performance table.
- Match each name to its own total, in the filing text.
- Treat a zero as a question. A blank column for a former CEO can be picked up in place of a real figure.
- Test a single-CEO company too, so you know your method works where it should.

The rows behind the table are in [`data/two_ceo_checks.csv`](../data/two_ceo_checks.csv), with each filing's accession number.
