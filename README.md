# Skyview Cross Country Team Portal

A production static site built for a real high school cross country team, designed to demonstrate engineering practices: automated testing, CI/CD pipelines, accessibility compliance, performance budgets, and cloud infrastructure.

Built for my wife's team at Skyview Academy (Colorado) — used weekly by 50+ athlete families during the fall season.

**Live site**: [d9mvm5wuesb39.cloudfront.net](https://d9mvm5wuesb39.cloudfront.net)

## What This Demonstrates

- **Test Engineering** — 100 Playwright E2E tests, each run on desktop and mobile profiles, covering navigation, accessibility (WCAG 2.1 AA via axe-core), performance budgets, link validation, and responsive behavior
- **CI/CD** — 6-gate GitHub Actions pipeline: page structure checks → E2E tests → accessibility audit → performance budget → link validation → quality gate
- **Cloud Infrastructure** — AWS S3 + CloudFront, with a deploy script and a CloudWatch setup script
- **Accessibility** — Automated WCAG 2.1 AA checks on every page, in light and dark themes, on every PR
- **Performance** — Page weight budgets enforced in CI (CSS < 100KB, load time assertions)

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | HTML, CSS (shared stylesheet with design tokens) |
| Testing | Playwright, axe-core |
| CI/CD | GitHub Actions (6-gate pipeline) |
| Hosting | AWS S3 (static site) |
| CDN/HTTPS | AWS CloudFront |
| Monitoring | AWS CloudWatch (setup script) |
| Deployment | Script to AWS S3 + CloudFront (`npm run deploy-s3`) |

## Case Study: Auditing AI-Written Tests

Claude Code wrote most of this site's original test suite, and every test passed. I then had it audit that suite with one question: if the site broke, would these tests notice?

Often they would not.

| What the passing tests claimed | What the audit found | What changed |
|---|---|---|
| Pages load without script errors | A script error added to every page still passed, because the test started listening after the page had loaded | It listens first, on all 16 pages |
| The site meets WCAG 2.1 AA | Only 5 of 16 pages were scanned, and the other 11 had serious contrast failures | Every page is scanned |
| Dark mode is accessible | Only the homepage was scanned, and 5 other pages had contrast failures | Every themed page is scanned in dark mode |
| Touch targets are 44px | The test accepted 16px, and two buttons were 36px and 40px | It requires 44px, and the buttons were enlarged |
| Static files have cache headers | The test checked nothing, so it could not fail | Removed |
| Tests run on desktop and mobile | CI ran only the desktop half | CI runs both |

To check the new tests, I broke a copy of the site on purpose: script errors, the old colors, undersized buttons and a missing file. The new tests failed each time.

**What I took from it**

- A passing test proves little until you have seen it fail.
- AI writes tests quickly, but someone still has to ask what they would miss.
- Tests should find pages themselves. These read the page list from disk, so a new newsletter is covered automatically.

**Known limits:** performance tests run against a local server, not the live site. axe-core cannot measure text over gradients, and automated scans do not replace testing with assistive technology.

## Testing

100 E2E tests across 5 spec files, each run on desktop and mobile (200 runs):

| Suite | What it covers |
|-------|---------------|
| `navigation.spec.ts` | Page loads, script errors, missing files, menus |
| `accessibility.spec.ts` | axe-core WCAG 2.1 AA scans on all pages, light and dark |
| `performance.spec.ts` | Page load timing, resource budgets |
| `links.spec.ts` | Internal/external link validation |
| `responsive.spec.ts` | Mobile/desktop layouts, touch targets |

### Run Tests Locally

```bash
npm install
npx playwright install chromium --with-deps
npm test                    # Run all tests on both profiles
npm run test:headed         # Watch tests in browser
npm run test:ui             # Interactive Playwright UI
```

## CI/CD Pipeline

Every push and PR runs a 6-gate quality pipeline (`.github/workflows/ci.yml`):

```
validate → ┬─ e2e tests
            ├─ accessibility audit
            ├─ performance budget
            └─ link validation
                    ↓
              quality gate (all must pass)
```

E2E tests run on desktop and mobile in parallel. Production deploys are run by hand with `npm run deploy-s3`.

## Monitoring

`scripts/setup-monitoring.sh` provisions a CloudWatch dashboard tracking:
- CloudFront error rates (4xx/5xx)
- Request latency (p50, p95)
- Bandwidth and request volume
- Alarms for error rate spikes

## Project Structure

```
├── *.html                  # Site pages (index, training, results, etc.)
├── styles/main.css         # Shared stylesheet with CSS custom properties
├── scripts/
│   ├── deploy-s3.sh        # AWS S3 + CloudFront deployment
│   ├── setup-monitoring.sh # CloudWatch dashboard provisioning
│   └── theme-toggle.js     # Dark mode toggle
├── newsletters/            # Weekly newsletter HTML files
├── tests/e2e/              # Playwright test suites
├── .github/workflows/
│   └── ci.yml              # 6-gate quality pipeline
└── playwright.config.ts    # Test configuration
```

## Local Development

```bash
npm run serve               # Start local server on :8000
```

## Contact

**Bryce Johnson**
GitHub: [@brycecjohnson](https://github.com/brycecjohnson)
