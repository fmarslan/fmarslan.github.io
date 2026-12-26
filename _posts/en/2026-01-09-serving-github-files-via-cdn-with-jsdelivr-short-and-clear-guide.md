---
layout: post
title: "Pin GitHub Files to a Commit on the jsDelivr CDN"
date: 2026-01-09
description: "Turn a public GitHub file link into a jsDelivr URL pinned to a commit SHA. Use it in a script tag and check the response with curl."
tags:
  - cdn
  - jsdelivr
  - github
  - performance
  - frontend
lang: en-US
translation_key: "jsdelivr-ile-github-dosyalarini-cdn-uzerinden-sunmak-0e1ef7af"
permalink: /en/2026/01/09/serving-github-files-via-cdn-with-jsdelivr-short-and-clear-guide.html
x_default_url: /2026/01/09/jsdelivr-ile-github-dosyalarini-cdn-uzerinden-sunmak.html
image: /assets/img/jsdelivr-commit-pin.png
image_alt: "A pin marking one commit on a branching timeline"
---

A script URL that follows `main` can point to different code after a push. To keep a page on the version you reviewed, put the full commit SHA after `@` in the jsDelivr URL.

## Pin a file from GitHub

Here is [this blog’s post-enhancements.js](https://github.com/fmarslan/fmarslan.github.io/blob/a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js) at a specific commit. Its CDN address keeps the repository name, the SHA and the path to the file.

```text
https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js
```

For another public repository, start with `https://cdn.jsdelivr.net/gh/<owner>/<repo>@<commit>/<path>`. Copy the SHA from the GitHub permalink and keep the path after it.

## Load the pinned version in HTML

```html
<script src="https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js"></script>
```

When you release a change, replace the SHA in `src`. That gives the new file a separate cache entry and leaves pages using the old URL on the previous version.

## Check the response with curl or Node.js

```bash
curl -fL "https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js"
```

### Node.js

```js
import fetch from 'node-fetch';

const url =
  'https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js';

const res = await fetch(url);
if (!res.ok) throw new Error(res.statusText);

const content = await res.text();
console.log(content);
```

## Troubleshooting

**404 response.** Check the owner, repository and file path, including case. Open the GitHub permalink to confirm the file existed at that commit and is public.

**Old version.** Compare the SHA in the page’s actual script URL with the commit you intended to deploy. Pushing a new commit leaves the pinned URL unchanged.

This pattern works well for small public scripts and stylesheets. Keep private files and anything that requires authentication on a service you control.
