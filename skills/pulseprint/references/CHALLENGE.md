# SmartSpectra Challenge context

This file exists for launch/submission strategy. Do not turn the product UI or public brand into a “hackathon app.”

Last checked: 2026-12-09.

## Current Round Two requirements

A valid submission must:
- be a functional app integrating SmartSpectra
- use at least one live Presage signal
- include a DEV post
- include a public code repository
- include setup instructions
- include a demo video
- explain camera consent and data handling
- disclose storage, sharing, retention, deletion
- disclose SmartSpectra SDK telemetry
- disclose optional AI service use if present

Judges will verify SDK use from both the public repository and demo video.

Not allowed:
- diagnosis or treatment claims
- medical decision-making
- covert/non-consensual monitoring

Judging:
1. use of underlying technology
2. usability and user experience
3. originality and creativity

Prize categories:
- Best Game or Interactive Experience
- Best Accessibility or Wellbeing Use
- overall winner pool

One participant may submit one entry. A single entry can qualify for overall and both prize categories but can win only once.

## Submission mechanics

- Publish using the DEV submission template.
- Required tag: `#presagechallenge`.
- Login credentials/testing instructions are required only if the app needs login.
- An agent-session transcript is optional but encouraged; sanitize keys/secrets before making it public.

Current template sections to prepare for:
1. What I Built
2. Demo
3. Code
4. How It Responds to Human Signals
5. Prize Categories
6. Consent and Data Handling
7. Agent Session (optional)

The Consent and Data Handling section is mandatory for a complete submission.

## Product strategy

Primary positioning: **interactive experience**.

Do not force the accessibility/wellbeing category unless the finished product honestly supports it.

The product repo should read like a real open-source/product repository. Contest-specific wording belongs mainly in the DEV submission and this internal strategy reference.

## Official contest resources

The challenge's “Getting Started With SmartSpectra” section points participants to:
- Presage product site
- SmartSpectra docs
- Desktop starter (not relevant to our iOS build)
- Developer Portal / Get Your API Key
- Telemetry and Privacy documentation
- SmartSpectra GitHub repository
- MLH resources
- Presage Discord/support

Important current promotion:
- code: `PRESAGEDEV26`
- first 250 redemptions
- two Premium months
- 3,000 credits/month (challenge page says about 25 hours scanning/month)
- challenge page says checkout should show $0 and account returns to Free automatically after the promotional period
- verify current availability before redeeming

## Accounts/services we actually need

Required:
- DEV Community account
- GitHub account
- Presage/SmartSpectra Developer account + API key
- Apple ID / signing path sufficient for our physical-device sideload workflow
- CircleCI account/project for our chosen CI workflow

Optional/support:
- Presage Discord
- SmartSpectra MCP server
- official `using-smartspectra` agent skill
- MLH resources

We do not need a product login/backend account system for PulsePrint V1.

## Important dates

Round Two announcement states:
- starts: December 9, 2026
- submissions due: December 27, 2026 at 11:59 PM PST
- winners announced: January 14, 2027

Re-check the official page before final submission in case the organizers publish a correction.

## Official links

- Challenge announcement: https://dev.to/devteam/join-the-presage-smartspectra-sdk-challenge-round-two-3000-in-prizes-across-10-winners-196j
- SmartSpectra docs: https://smartspectra.presagetech.com/docs/
- SmartSpectra GitHub: https://github.com/Presage-Security/SmartSpectra
- Telemetry/privacy: https://smartspectra.presagetech.com/docs/telemetry-and-privacy/
- SmartSpectra MCP: https://smartspectra.presagetech.com/docs/mcp-server/
