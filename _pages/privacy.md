---
layout: page
title: Privacy
description: "What this site collects about its visitors."
permalink: /privacy
---

{%- comment -%}
What the site collects, written from what its code does: the two analytics
scripts in _includes/head.html, the settings in assets/js/analytics.js and the
one thing assets/js/theme.js stores. Update it when any of those change.
{%- endcomment %}

# Privacy

This site has no accounts, comments or forms. It sets no cookies. It counts visits with two analytics services, and it stores one thing in your browser, which is your choice of light or dark mode if you use the toggle.

## Analytics

I use the counts to see which pages are read and how people arrive at them.

- **Cloudflare Web Analytics:** a script reports each page view to Cloudflare. A report holds the page's address without its query string, the page that linked to it, your browser, operating system and device type, your country, and how long the page took to load. Cloudflare says it uses no cookies or other storage in your browser and does not fingerprint visitors.
- **PostHog:** a script reports page views, clicks, time on a page and page speed to PostHog's US cloud. It runs in PostHog's cookieless mode, which stores nothing in your browser. PostHog tells one visitor from another with a hash that it calculates on its own servers. Session recording is not available in this mode and is not used.

Neither service is given your name or email address, because the site never asks for them. As with any website, the servers your browser contacts see your IP address.

A content blocker that stops either script doesn't change how the site works.

## Search

Searching the notes happens in your browser. The site downloads its index of the notes once, and what you type is matched against it on your device.

## More from each service

Cloudflare describes what its analytics collects in its [Web Analytics documentation](https://developers.cloudflare.com/web-analytics/), and PostHog describes its cookieless mode in its [data collection documentation](https://posthog.com/docs/privacy/data-collection).
