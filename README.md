# DomainPosture Email Security Check (GitHub Action)

Fail your CI when a domain's **SPF, DKIM or DMARC** setup is missing or weak. Free, no API key, no signup.

[![DomainPosture grade](https://domainposture.domainposture-hq.workers.dev/badge/github.com.svg)](https://domainposture.domainposture-hq.workers.dev/check/github.com)

## Usage

```yaml
name: email-security
on:
  schedule: [{ cron: "0 6 * * 1" }]
  workflow_dispatch:
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: elishafox2468/domainposture-action@v1
        with:
          domains: example.com, mail.example.com
          min-grade: B
```

The job summary shows a grade table with links to a full report and fix guide for each domain.

| Input | Default | Description |
|---|---|---|
| `domains` | required | Comma- or newline-separated domains |
| `min-grade` | `B` | Fail if any domain is below this grade |
| `dkim-selector` | empty | DKIM selector to verify |

Outputs: `report` (Markdown) and `lowest-grade`.

## Add a badge to your README

```md
[![Email security](https://domainposture.domainposture-hq.workers.dev/badge/YOURDOMAIN.svg)](https://domainposture.domainposture-hq.workers.dev/check/YOURDOMAIN)
```

## Continuous monitoring

CI catches regressions when it runs. For daily checks with alerts when a DNS record changes, plus client reports for agencies, see [DomainPosture plans](https://domainposture.domainposture-hq.workers.dev/pricing).

License: MIT
































