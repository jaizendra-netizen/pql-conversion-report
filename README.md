# pql-conversion-report

Lua command line tool and library. Give it a CSV with signups, product-qualified leads (PQLs) and paid accounts per source and it prints signup to PQL, PQL to paid and signup to paid rates, best source first, plus the total. Rows for the same source are added together.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [product-led growth](https://www.onegtmlab.dev/glossary/product-led-growth).

## Install

```
luarocks install pql-conversion-report
```

## Use

CSV columns: source, signups, pqls, paid. Counts must narrow (signups >= pqls >= paid) or the tool stops with an error.

```
$ lua bin/pql-conversion-report sample.csv
source              signups   pqls   paid   signup>pql     pql>paid   signup>paid
partner referral         90     27      9        30.0%        33.3%         10.0%
organic search          500     75     15        15.0%        20.0%          3.0%
product hunt            310     31      3        10.0%         9.7%          1.0%
paid social             260     13      1         5.0%         7.7%          0.4%
ALL                    1160    146     28        12.6%        19.2%          2.4%
```

## Test

```
lua tests/run.lua
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.
