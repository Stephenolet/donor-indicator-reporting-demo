# Donor Indicator Reporting Workflow, Synthetic Demo

This repository shows how monthly activity reports can be turned into indicator achievement figures against donor targets, broken down for men, women, boys and girls. It is written in base R. The indicators, targets and activity records are invented.

## Counting rules

Indicators differ in what they count, and getting this wrong is a common source of over-reporting. The demo uses three rules, set per indicator in the targets file:

| Rule | Meaning |
| --- | --- |
| `sum` | Add people reached across all reports. Used for contacts, where the same person may attend more than once |
| `unique` | Count each anonymous person code once. Used for services such as case management, where cumulative totals must not repeat people across months |
| `households` | Add households reached, recorded by the sex of the household head |

## Output

`build-report.R` writes monthly and cumulative achievement tables, a list of checks to review before submission (reports with no one reached, missing person codes, people counted in more than one month, indicators above target) and a short plain-language narrative for each indicator.

## How to run

Base R only (R 4.1 or later). From this folder:

```
Rscript build-report.R
```

The script writes the synthetic inputs to `data/` on the first run, with a fixed seed, and results go to `outputs/`.

## Licence and citation

Released under the MIT License. Citation details are in `CITATION.cff`.
