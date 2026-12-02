# Ad KW Spy

A Claude skill that finds every Meta and Google ad pointing at a domain over the last 7 days (or any window you name), and tells you what each one pushes.

Give it a domain. You get one row per ad:

Platform | Headline | Search term pushed | Category | Country | First shown | Last shown | Placement | Advertiser | Landing page | Ad link | Notes

plus a short summary: how many ads on each platform, who runs them, where they run, and who owns the site.

Built for search arbitrage: the search term in each ad and the feed parameter in each Meta landing URL show which keywords a site is buying traffic for. It works on any domain, so you can use it on competitors, clients or brands too.

## What it reads

- **Meta Ad Library.** Ads that show the domain or brand, landing URLs (with feed parameters such as `utm_f_id`), start dates, and which countries they reached.
- **Google Ads Transparency Center.** Ad count, advertisers, Search / YouTube / Display split, countries, and the headline and search term read off each creative.
- **TikTok Commercial Content Library** (optional). EU and UK ads only, searched by advertiser name.

Both libraries are public. The skill never signs in, never solves a CAPTCHA, and uses only the pages themselves.

## Install (Claude Code)

```
/plugin marketplace add mikestothers-tech/ad-kw-spy
/plugin install ad-kw-spy@ad-kw-spy
```

Then ask: `What ads is example.com running?` or run `/ad-kw-spy example.com`.

It needs a browser tool Claude can drive: Claude in Chrome, the built-in browser, or a Playwright MCP server. Without one it stops and says so.

To get the latest version: `/plugin marketplace update ad-kw-spy`.

## Install (claude.ai)

Copy `skills/ad-kw-spy/` into a skill in Settings > Capabilities > Skills, or upload it as a zip.

## Limits

- Countries come from the list checked, not from published targeting. Meta doesn't publish targeting for non-EU commercial ads.
- Google doesn't disclose landing URLs. Google headlines are read off the ads visually, so small typos are possible.
- Meta keyword search only finds ads that show the domain or brand. Ads that hide the domain won't appear.
- Both libraries change their pages from time to time. When a step breaks, check the [changelog](CHANGELOG.md) for a fix or open an issue.

## Versions

Releases are tagged `vX.Y.Z` and listed in [CHANGELOG.md](CHANGELOG.md) and on the Releases page.

## Licence

MIT. See [LICENSE](LICENSE).

---

From [MarketingLabs.ca](https://marketinglabs.ca).
