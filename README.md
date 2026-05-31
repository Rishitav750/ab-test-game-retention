# A/B Test: Game Gate Placement and Retention

Does moving a mobile game's first "gate" from level 30 to level 40 help or hurt retention? I ran the numbers on a real 90,189-player A/B test (the public Cookie Cats dataset) to find out.

It hurts. Not by a lot, but the effect on 7-day retention is real: about 0.82 percentage points lower with the later gate, which holds up under both a z-test (p = 0.0016) and a bootstrap. So the call is to leave the gate where it is.

**View the full analysis (rendered):** 

[Notebook 1 - EDA & validity](https://nbviewer.org/github/Rishitav750/ab-test-game-retention/blob/main/notebooks/01_eda_and_validity.ipynb) 

[Notebook 2 - Hypothesis test](https://nbviewer.org/github/Rishitav750/ab-test-game-retention/blob/main/notebooks/02_hypothesis_test.ipynb)

## The experiment

Cookie Cats is a connect-three puzzle game. Every so often it drops a gate in front of you that forces a wait or an in-app purchase to keep going. The test: leave that first gate at level 30 (control, `gate_30`) or push it back to level 40 (`gate_40`). Players were randomly assigned when they installed. The two metrics are whether they came back the next day and a week later.

Data is 90,189 players, public on Kaggle/DataCamp. Download notes are in `data/README.md`.

## How I ran it

Validity checks came first, before I let myself look at any result. The split landed at 44.7k vs 45.5k, which is normal randomization. There's also one player logging ~49,854 game rounds in two weeks, which is a bot, and I wanted that caught before it could drag any average around.

The test itself is a two-proportion z-test on each retention metric, since retention is just yes/no per player. I ran day-1 and day-7 separately. Then I re-checked the day-7 result with a bootstrap (2,000 resamples, no distribution assumptions) and finished with a power analysis to be sure the sample was actually big enough to believe the answer.

## Results

| Metric | gate_30 | gate_40 | Difference | p-value | Verdict |
|--------|---------|---------|-----------|---------|---------|
| Day-1 retention | 44.82% | 44.23% | -0.59 pp | 0.074 | not significant |
| Day-7 retention | 19.02% | 18.20% | -0.82 pp | 0.0016 | significant |

The day-7 row is the one that matters. The bootstrap landed 99.9% of its resamples on the "gate_40 is worse" side, which agrees with the z-test. And the power analysis worked out that I needed roughly 35k players per group for 80% power, against the ~45k I had, so this isn't a result squeezed out of too small (or too large) a sample.

![Retention by group](outputs/02_retention_rates.png)
![Bootstrap of day-7 difference](outputs/03_bootstrap_d7.png)

## Recommendation

Keep the gate at level 30.

Moving it to 40 buys nothing in the data and costs real 7-day retention. Day-1 was effectively the guardrail metric: if day-7 had jumped while day-1 took a significant hit, there'd be an actual tradeoff to argue over. But day-1 didn't improve either, so there's no upside to weigh against the downside.

## Layout

```
data/      download instructions (CSV not committed)
sql/       the same cuts in SQL (rates, lift, engagement buckets)
notebooks/ 01 = EDA + validity checks, 02 = the hypothesis test
outputs/   charts
```

## Running it

```bash
pip install -r requirements.txt
# put cookie_cats.csv in data/ (see data/README.md)
jupyter notebook
```

Run 01, then 02.

## Caveats

One game, a 14-day window, retention only. Nothing here speaks to revenue or what happens months out, and a real shipping decision would want both before committing. For the narrow question of early retention, though, the data answers cleanly enough.

Built with Python (pandas, statsmodels, numpy, matplotlib, seaborn) and SQL.
