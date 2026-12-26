---
layout: post
title: "How to Embed a Video with the HTML5 Video Element"
date: 2014-11-07
description: "Embed an MP4 file with the HTML5 video element. Set the player dimensions, show a poster before playback and enable the browser’s controls."
categories: html
lang: en-US
translation_key: "html5-video-tag-b34f7aad"
permalink: /en/2014/11/07/html5-video-tag.html
---

To show a still image until playback starts, set `poster` on the `video` element. Put the MP4 address in `source` and use `controls` to display the player controls.

```html
<video preload="none" width="640" height="300" poster="{imageUrl}" data-setup="{}" controls="true" class="video-player">
    <source src="{video.url}" type='video/mp4'/>
</video>
```
