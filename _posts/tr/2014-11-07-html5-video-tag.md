---
layout: post
title: "HTML5 video etiketiyle sayfaya video ekleme"
categories: html
lang: tr-TR
description: "HTML5 video etiketiyle bir MP4 dosyasını sayfaya ekleyin. Oynatıcı boyutlarını, oynatmadan önce görünen kapak görselini ve kontrolleri ayarlayın."
translation_key: "html5-video-tag-b34f7aad"
permalink: /html/2014/11/07/html5-video-tag.html
---

Videoyu başlatmadan önce görünmesini istediğiniz görseli `poster` ile belirtin. MP4 dosyasının adresini `source` içine yazın ve oynatma düğmelerini `controls` ile gösterin.

```html
<video preload="none" width="640" height="300" poster="{imageUrl}" data-setup="{}" controls="true" class="video-player">
    <source src="{video.url}" type='video/mp4'/>
</video>
```
