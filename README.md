# decentai.io

The DecentAI website, served by GitHub Pages from this repository's `main` branch at decentai.io (`CNAME`). A push to `main` publishes it.

Each page is one HTML file, served without its extension, and all are styled by `site.css`; there is no build step, no framework and no script:

| File | Is |
|---|---|
| `index.html` | home |
| `product.html` | how DecentAI works: spaces and sessions, trust and requests, who may do what, resources, activity, and the engine's nodes and ways in |
| `agents.html` | the agents in the public sources, and how to add them |
| `developers.html` | writing an agent, publishing a source, and calling DecentAI with an API key |
| `download.html` | how to get DecentAI (proprietary, available on request), what it runs on, and the apps |
| `install.html` | installing DecentAI: one machine, more machines, AWS, Azure and Google Cloud, a machine behind a router, every setting of each kind, and the commands after |
| `install.sh` | what `curl -fsSL https://decentai.io/install.sh \| sudo sh` runs: a copy of the engine's `install.sh`, which fetches the version it names. Keep it the same as the engine's of the latest release. |
| `about.html` | the company behind DecentAI |
| `privacy.html` | the apps' privacy policy |
| `support.html` | help with the apps |
| `delete-account.html` | how to have an account or data deleted |

The app stores link to `privacy`, `support` and `delete-account`: keep their addresses and their meaning. `app/version.json` is read by the phone apps, and `CNAME`, `.nojekyll` and `google0583516eb64d7643.html` serve GitHub Pages and Google: leave all four as they are.

Every page has the same head, header and footer. The look is the web app's: its colours, IBM Plex Sans with IBM Plex Serif for the brand word and a page's first heading, light or dark as the reader's system says. The marks in `brand/` and `favicon.ico` are copies of the ones in the desktop app's repository, which is private; its `brand.md` governs their use. Pictures of the product are drawn in HTML and CSS, never screenshots.

What the site says comes from the engine's documentation, the web app's Guide and the agents' repositories, in their words. It never calls the platform open source: the engine and its apps are proprietary, and only the agents (`decentai-official-agents`, `decentai-browser-agent`) are open source, under Apache-2.0. It publishes no prices, and its one address is support@decentai.io.
