---
name: ad-kw-spy
description: Find every Meta and Google ad pointing to a domain over a recent window (default last 7 days), with headline, search term pushed, dates, placement, country and landing page, and return it as a sheet or CSV. Built for search arbitrage research. Use when given a domain and asked what ads it runs, which keywords it pushes, or who is behind it.
---

# Ad KW Spy

**Input:** a domain, from `$ARGUMENTS` or the message. Optional: a day window (default 7) and extra countries to check.

**Output:** one table, one row per ad, with a short summary above it.
- In claude.ai, build it as a Sheets artifact when that type is listed.
- Anywhere else (Claude Code), write `ads-<domain>-<YYYY-MM-DD>.csv` in the working folder.

## 0. Setup

- Get today's date. The window is today minus N days through today. Meta wants dates as YYYY-MM-DD.
- You need a real browser: the built-in browser, Claude in Chrome, or a Playwright MCP server. WebFetch cannot render either ad library. If no browser tool is available, stop and say so.
- Both libraries are public. Never sign in. facebook.com may need a site approval per script, so do each Facebook step's navigation and reading in the same script.

## 1. The site

WebFetch the domain. Note the brand name and the legal entity in the footer copyright. That entity is often the real owner (for example a search feed partner).

## 2. Meta Ad Library

Keyword search matches the ad text and the display link, so the domain and its brand stem catch ads that show the domain.

URL:
```
https://www.facebook.com/ads/library/?active_status=active&ad_type=all&country=ALL&is_targeted_country=false&media_type=all&q=<term>&search_type=keyword_unordered
```

Run it for `<domain>` and for the brand stem (for `gloamery.com`, also `gloamery`).

Scroll to the bottom 6 to 8 times so every card loads, then read `document.body.innerText`. Split it on lines that are exactly `Active` or `Inactive`. From each card take:
- `Library ID: (\d+)` and `Started running on (...)`
- page name: the line before `Sponsored`
- primary text: the line after `Sponsored`
- display domain (the line in capitals), the headline on the next line, and `Impressions: <100` or `Low impression count` if shown

Keep only cards whose display domain matches the target. Drop inactive cards that ran before the window.

**Landing URLs.** In the page, read every `a[href*="l.facebook.com/l.php"]` and decode its `u` parameter. Map a link to its card by walking up from the `Library ID` element to the nearest ancestor that holds an `l.php` link and the word Sponsored. Keep the path and any feed parameter such as `utm_f_id`, since it identifies the keyword or feed.

**Delivered in the window.** Rerun with `active_status=all&start_date[min]=<YYYY-MM-DD>&start_date[max]=`. An active ad missing from that result had no impressions in the window. Put that in Notes.

**Countries.** Rerun the active search with `country=<CC>` for US, CA, GB, AU, NZ, IE, plus any the user asked for. Record which IDs appear per country. Meta does not publish targeting for non-EU commercial ads, so this shows where an ad reached among the countries checked.

**Ad link:** `https://www.facebook.com/ads/library/?id=<ID>`

## 3. Google Ads Transparency Center

Open:
```
https://adstransparency.google.com/?region=anywhere&domain=<domain>&preset-date=Last%207%20days
```
The header shows the ad count and whether several advertisers point at the domain. For other windows, change the date filter on the page.

**Do not call Google's internal endpoints.** The `SearchCreatives` RPC now needs an XSRF token and returns 400 "XSRF token is MISSING" without one. Do not extract or forge the token; use the page itself.

Use the page's own filters, one at a time, and note the count each time:
- **Platform:** Search and YouTube at least. Ads that show under neither ran on the Display network.
- **Region:** one country per pass (US, CA, GB, AU as relevant). Record which ads appear.
- **Date:** the preset or a custom range for the window.

**Creative text.** Do not inject or load Google's preview scripts into the page. That is blocked. Read the creatives visually instead:
1. Click "See all ads". Close the survey popup if it appears.
2. Set the viewport to about 1280 wide so the grid is 4 across and cards are not cropped. If screenshots still come out phone-width, resize the window again. Scroll until every card has loaded.
3. Screenshot or zoom two rows at a time. For each card, transcribe the image headline, the text headline under it, and the search term (usually after "Research" or "Search for", or in the banner at the bottom of the image).
4. Open a card for its advertiser and creative ID (in the URL) and its first and last shown dates. For large advertisers (hundreds of ads), sample the newest 20–40 and say so.

Google does not disclose landing URLs. Say so.

**Ad link:** `https://adstransparency.google.com/advertiser/<AR id>/creative/<CR id>?region=US`

## 3b. TikTok (optional, UK/EU only)

TikTok's public Commercial Content Library (`library.tiktok.com`) covers ads shown in the EU and UK only, so US and Canadian advertisers will not appear. It may show a CAPTCHA: never solve it; ask the user to solve it in their browser, then continue. Creative Center Top Ads needs a business login; skip it.

- Search is by **advertiser name only**, not topic. Type the name and pick the exact-phrase suggestion, or open `https://library.tiktok.com/ads?region=GB&adv_name=%22<Name>%22&query_type=1&sort_type=impression,desc&ad_type=0&ad_status=1&ages=all&ad_reach=all&gender=ALL`.
- The advertiser is the legal entity (e.g. Headway is "GTHW App Limited"). Confirm from the ad itself.
- Cards show reach band ("Unique users seen"), first and last shown, and the video. There is no caption text: read the hook off the video frame.
- Sorting all ads by reach returns big-brand budgets, not viral ads. Use it per advertiser.

## 4. Output columns

Platform | Headline | Search term pushed | Category | Country | First shown | Last shown | Placement | Advertiser | Landing page | Ad link | Notes

- **Category:** a short label you assign (Health, Medicare, B2B software, Finance, Legal, Travel, Consumer / Black Friday). Keep the set small.
- **Meta rows:** Last shown is "Active". Placement is blank unless you read it. Notes hold the primary text and any impression notes.
- **Google rows:** Placement is YouTube or Display network. Landing page is "Not disclosed".
- **Summary above the table:** Meta ad count and page name(s), Google ad count and advertiser(s), how many ran on YouTube and on Search, the countries checked and the result, and the site owner from the footer.
- **In a Sheet:** give link cells a text label (a label that is only a number is refused), write dates as dates, and freeze the header row.

## 5. Report back

Keep it short and plain. Give the counts per platform, who runs the ads, where they run, the main themes, and these limits:
- Countries come from the list checked, not from published targeting.
- Google headlines were read off the ads visually, so small typos are possible.
- Meta keyword search only finds ads that show the domain or brand. Ads from other pages that hide the domain will not appear.
