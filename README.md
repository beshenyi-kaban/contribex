# CONTRIBEX

Defined-contribution retirement plan recordkeeping subsystem (401(k), 403(b),
governmental 457(b)). ERISA / IRC §401(a), §402(g), §414(v), §415(c) and
§401(a)(9) compliant.

Batch and online posting of:

* Participant elective deferrals (pre-tax, Roth, after-tax)
* Employer match (fixed, tiered, true-up) and non-elective contributions
* Vesting (cliff, graded, immediate) and forfeiture re-allocation
* Loan origination and amortization (general purpose, primary residence)
* Hardship withdrawals (safe-harbor events, post-SECURE 2.0)
* In-service withdrawals, age 59½ and Required Minimum Distributions
* Daily NAV unitization and participant balance valuation
* Federal / state withholding and 1099-R tax reporting feed
* General ledger interface (plan-level trust accounting)

## Components

| Module          | Purpose                                                      |
|-----------------|--------------------------------------------------------------|
| `contrib-post`  | Posts contribution batch, applies §402(g)/§415 limits        |
| `vesting-calc`  | Computes vested percentage from service and schedule         |
| `loan-issue`    | Originates participant loan (50% / $50k cap, term, rate)     |
| `loan-amort`    | Posts loan repayments, accrues interest, default detection   |
| `rmd-calc`      | Computes Required Minimum Distribution (Uniform Lifetime)    |
| `nav-price`     | Daily NAV unitization across investment options              |
| `limit-check`   | §402(g) elective deferral / §414(v) catch-up enforcement     |
| `distrib-tax`   | Mandatory 20% federal withholding and rollover handling      |
| `hardship`      | Safe-harbor hardship withdrawal screening                    |
| `forfeit`       | Forfeiture allocation to remaining participants              |
| `gl-post`       | Trust accounting GL feed (debit/credit pairs)                |
| `rebalance`     | Target-date / model portfolio rebalancing                    |

## Build

```
make all          # compiles all modules with GnuCOBOL
make test         # runs sample batch against data/SAMPLE.dat
```

Requires GnuCOBOL >= 3.1 with `--std=ibm-strict`.

## Submission

Production deployment runs under z/OS via JCL in `jcl/`. Daily nightly
sequence: `NIGHTLY` → contribution post → vesting → forfeiture → NAV
price → statement extract.

## Limits file (`data/LIMITS.dat`)

Tax-year-indexed IRS limits. Update annually before first payroll of the
new plan year. See `doc/LIMITS.md`.
