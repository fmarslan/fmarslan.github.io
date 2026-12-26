---
layout: post
title: "GitHub dosyasını jsDelivr CDN’de bir commit’e sabitleme"
date: 2026-01-09 10:00:00 +0300
description: "GitHub’daki bir JavaScript dosyasını commit SHA ile sabit bir jsDelivr adresine dönüştürün. Adresi HTML’de kullanıp curl ile kontrol edin."
tags:
  - cdn
  - jsdelivr
  - github
  - performance
  - frontend
lang: tr-TR
translation_key: "jsdelivr-ile-github-dosyalarini-cdn-uzerinden-sunmak-0e1ef7af"
permalink: /2026/01/09/jsdelivr-ile-github-dosyalarini-cdn-uzerinden-sunmak.html
x_default_url: /2026/01/09/jsdelivr-ile-github-dosyalarini-cdn-uzerinden-sunmak.html
image: /assets/img/jsdelivr-commit-pin.png
image_alt: "Dallanan bir çizgide tek bir commit’i gösteren işaret"
---

`main` dalına yeni kod gönderdiğinizde aynı adres artık farklı bir dosyaya işaret edebilir. Sayfanın incelediğiniz sürümü yüklemesi için jsDelivr adresinde `@` işaretinden sonra commit SHA değerinin tamamını yazın.

## GitHub dosyasını belirli bir sürüme sabitleme

Örneğin bu blogdaki [post-enhancements.js dosyasının](https://github.com/fmarslan/fmarslan.github.io/blob/a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js) belirli bir sürümünü alalım. CDN adresinde depo adını, commit kimliğini ve dosya yolunu koruyoruz.

```text
https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js
```

Herkese açık başka bir depo için `https://cdn.jsdelivr.net/gh/<sahip>/<depo>@<commit>/<yol>` kalıbını kullanın. GitHub’daki kalıcı bağlantıdan SHA değerini ve ardından gelen dosya yolunu alın.

## Sabit sürümü HTML’de kullanma

```html
<script src="https://cdn.jsdelivr.net/gh/fmarslan/fmarslan.github.io@a3d76ec02081dfc283f20980ef41797978141d7b/assets/js/post-enhancements.js"></script>
```

Yeni sürüme geçerken `src` içindeki SHA değerini değiştirin. Yeni adresin önbellek kaydı ayrı tutulur. Eski adresi kullanan sayfalar önceki sürümü yüklemeye devam eder.

## Yanıtı curl veya Node.js ile kontrol etme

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

## Sorun giderme

**404 hatası.** Depo sahibini, depo adını ve dosya yolundaki büyük küçük harfleri kontrol edin. GitHub bağlantısını açıp dosyanın o commit’te bulunduğunu ve herkese açık olduğunu doğrulayın.

**Eski sürüm.** Sayfanın yüklediği betiğin adresindeki SHA değerini yayımlamak istediğiniz commit ile karşılaştırın. Yeni bir commit göndermek sayfadaki sabit adresi değiştirmez.

Bu yöntem küçük, herkese açık JavaScript ve CSS dosyaları için uygun. Özel dosyaları ve kimlik doğrulama gerektiren içerikleri erişimini denetlediğiniz bir serviste tutun.
