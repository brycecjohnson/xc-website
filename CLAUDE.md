# Claude AI Development Guide

## Project Overview
This is the Skyview Academy Cross Country Team website - a static site hosted on AWS S3 with CloudFront CDN for HTTPS. The site provides weekly newsletters, training guides, and team resources for high school cross country athletes and parents.

## Quick Context for AI Assistants

### Primary Purpose
- Weekly newsletter distribution to team families
- Training resource hub (Jack Daniels methodology)
- Race results tracking
- Team communication gateway (via TeamSnap integration)

### Technical Stack
- **Frontend**: HTML with shared CSS stylesheet (`styles/main.css`) using CSS custom properties as design tokens
- **Testing**: Playwright + axe-core (100 E2E tests, each run on desktop and mobile)
- **CI/CD**: GitHub Actions 6-gate quality pipeline
- **Hosting**: AWS S3 static website
- **CDN/HTTPS**: AWS CloudFront
- **Monitoring**: AWS CloudWatch (dashboard + alarms)
- **Deployment**: `npm run deploy-s3` to AWS S3 (run by hand)
- **Version Control**: Git/GitHub

## Key Commands

```bash
# Local development
npm run serve                # View at http://localhost:8000

# Testing
npm test                     # Run all Playwright tests
npm run test:headed          # Run tests in visible browser
npm run test:ui              # Interactive Playwright UI
npm run test:e2e             # Run E2E tests only

# Deploy to AWS
npm run deploy-s3            # or: bash scripts/deploy-s3.sh
```

## CSS Architecture

All pages share `styles/main.css` which uses CSS custom properties as design tokens:
- `--primary`: #667eea (purple-blue)
- `--secondary`: #764ba2 (deep purple)
- `--bg-*`, `--text-*`: Theme-aware colors supporting dark mode
- `scripts/theme-toggle.js`: Dark mode toggle with localStorage persistence

## CI/CD Pipeline

`.github/workflows/ci.yml` runs a 6-gate pipeline on every push/PR:

1. **Validate** — Check required files exist, validate HTML syntax
2. **E2E Tests** — Full Playwright suite on desktop and mobile
3. **Accessibility Audit** — axe-core WCAG 2.1 AA checks
4. **Performance Budget** — CSS < 100KB, page load assertions
5. **Link Validation** — Internal/external link checks
6. **Quality Gate** — All gates must pass

Nothing deploys automatically. After a merge, run `npm run deploy-s3`.

Tests find pages from disk (`tests/e2e/pages.ts`), so new pages and newsletters are covered automatically. For colored text, use the `--color-*-text` tokens, which keep 4.5:1 contrast in both themes. In newsletters, use `#4c51bf` for purple text.

## Project Structure

```
skyview-xc-team/
├── *.html                    # Site pages
├── styles/main.css           # Shared stylesheet (design tokens)
├── scripts/
│   ├── deploy-s3.sh          # AWS S3/CloudFront deployment
│   ├── setup-monitoring.sh   # CloudWatch dashboard provisioning
│   └── theme-toggle.js       # Dark mode toggle
├── newsletters/              # Weekly newsletter HTML files
├── tests/e2e/                # Playwright test suites
├── .github/workflows/
│   └── ci.yml                # 6-gate quality pipeline
├── playwright.config.ts      # Test configuration
├── package.json              # NPM scripts
└── CLAUDE.md                 # This file

## Important URLs

- **Live Site (HTTPS)**: https://d9mvm5wuesb39.cloudfront.net
- **S3 Direct**: http://skyview-xc-team.s3-website-us-east-1.amazonaws.com
- **GitHub**: https://github.com/brycecjohnson/xc-website

## Development Guidelines for AI

### When Adding New Features

1. **New Newsletter**:
   - Copy existing newsletter as template
   - Maintain consistent styling (gradients, cards, colors)
   - Add to newsletters/ folder with naming: `week#-newsletter.html`
   - Update index.html with new link
   - **CRITICAL**: Never make up specific details about races, team events, bus times, dinner locations, or any logistics. Always keep announcements generic and refer readers to TeamSnap for actual details
   - **CRITICAL**: The site is public. Never publish athlete names, dismissal/bus/return/practice end times, pickup spots, or coach absences, even when they are provided. Those go in TeamSnap

2. **New Quick Link/Resource**:
   - Create standalone HTML file in root
   - Include back navigation to index.html
   - Use existing color scheme (primary: #667eea, secondary: #764ba2)
   - Add link card to index.html

3. **Style Consistency**:
   - Headers: Purple gradient (#667eea to #764ba2)
   - Info boxes: Light backgrounds (#f8f9fa, #fff3cd, #d1ecf1)
   - Cards: White background with colored left border
   - Mobile responsive: Include media queries

### AWS Configuration

**Environment Variables** (defaults in scripts, can override):
- `BUCKET_NAME`: skyview-xc-team
- `AWS_REGION`: us-east-1
- `CLOUDFRONT_DISTRIBUTION_ID`: E31P5TNTOVU0J5
- `CLOUDFRONT_DOMAIN`: d9mvm5wuesb39.cloudfront.net

**Required AWS Permissions**:
Deploying to the existing bucket needs only these, limited to this one bucket and distribution:
- `s3:ListBucket` on `arn:aws:s3:::skyview-xc-team`
- `s3:PutObject`, `s3:DeleteObject` on `arn:aws:s3:::skyview-xc-team/*`
- `cloudfront:CreateInvalidation` on distribution `E31P5TNTOVU0J5`

Avoid `S3FullAccess` and `CloudFrontFullAccess`, which cover every bucket and distribution in the account. First-time bucket creation and `setup-monitoring.sh` need extra permissions; use an admin login for those.

### Code Style Preferences

1. **HTML Structure**:
   - Use semantic HTML5 elements
   - Link to `styles/main.css` for shared styles; use CSS custom properties
   - Mobile-first responsive design

2. **Comments**:
   - Add section markers in HTML: `<!-- Weekly Newsletters Section -->`
   - Document any AWS-specific configurations
   - Explain training methodology references

3. **File Naming**:
   - Lowercase with hyphens: `training-guide.html`
   - Newsletters: `week#-newsletter.html`
   - Scripts: `.sh` extension with executable permissions

## Common Tasks

### Add New Weekly Newsletter
```bash
# 1. Create new newsletter file
cp newsletters/previous-week-newsletter.html newsletters/week#-newsletter.html
# 2. Edit content in week#-newsletter.html
# 3. Update index.html: 
#    - Add new newsletter as "Current Week" 
#    - REMOVE previous week from index.html (it goes to archive)
# 4. Update newsletter-archive.html:
#    - Add the previous week to the archive
#    - Remove "CURRENT" badge from any archived newsletters
# 5. Deploy
npm run deploy-s3
```

**IMPORTANT Newsletter Display Rules:**
- Only the CURRENT week's newsletter should appear on index.html
- All past newsletters should be in newsletter-archive.html
- The archive link should always be visible on index.html
- Never display multiple week newsletters on the main page

### Update Race Results
```bash
# Edit results.html with new race link
# Deploy changes
npm run deploy-s3
```

### Test Before Deploying
```bash
npm test                     # Run all E2E tests
npm run serve                # Manual check at http://localhost:8000
```

## Training Content Guidelines

### Jack Daniels Methodology
The site follows Jack Daniels' scientific training approach:
- **E (Easy)**: Recovery/aerobic base
- **T (Threshold)**: Lactate threshold
- **I (Interval)**: VO2 max
- **R (Repetition)**: Speed/economy
- **LR (Long Run)**: Endurance

When updating training content, maintain consistency with these zones.

### Team Levels
- **Varsity**: Can run 5-6 miles continuously, faster 5K times
- **JV**: Building base, newer runners, slower 5K times
- Always provide both workout options in newsletters

## Troubleshooting

### Local Development Issues
- Port 8000 in use: Try `python3 -m http.server 8001`
- Can't see changes: Hard refresh (Cmd+Shift+R)

### AWS Deployment Issues
- CloudFront not updating: Cache invalidation takes 5-15 minutes
- Permission denied: Check AWS CLI configuration with `aws configure list`
- Bucket policy errors: Ensure public access is enabled in S3

## Future Enhancement Ideas

1. **Newsletter Archive**: Paginated list of all past newsletters
2. **Athlete Portal**: Personal best tracking, workout logging
3. **Photo Gallery**: Race and team photos
4. **Calendar Integration**: Direct TeamSnap calendar embed
5. **Email Subscription**: Newsletter signup with AWS SES
6. **Search Function**: Find specific workouts or articles
7. **Mobile App**: PWA version for offline access

## AI Assistant Notes

When working on this project:
1. Preserve the simple, maintainable architecture
2. Avoid adding complex build processes or frameworks
3. Test locally before deploying
4. Keep AWS costs minimal (currently ~$0.10/month)
5. Maintain the encouraging, supportive tone in all content
6. Remember the audience: high school athletes and their parents

## Contact & Context

- **Team**: Skyview Academy Hawks (Colorado)
- **Season**: Cross Country (Fall)
- **Method**: Jack Daniels Running Formula
- **Primary User**: Coach (Bryce's wife)
- **Deployment**: Via Bryce's AWS account

---

*Last Updated: January 2026*
*For questions about the codebase, reference this guide first, then check README.md for deployment details.*