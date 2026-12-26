---
layout: post
title: "jQuery.extend ile iki JavaScript nesnesini birleştirme"
categories: java
lang: tr-TR
description: "jQuery.extend ile iki JavaScript nesnesini boş bir hedefte birleştirin. İç içe alanlarda yüzeysel ve derin birleştirme arasındaki farkı görün."
translation_key: "json-object-merge-237c9e03"
permalink: /java/2014/11/10/json-object-merge.html
---

JSON verisini ayrıştırdıktan sonra iki nesneyi [`jQuery.extend`](https://api.jquery.com/jQuery.extend/) ile birleştirebilirsiniz. Birleştirme sırasında kaynak nesnelerin değişmemesi için hedef olarak boş bir nesne verin.

```javascript
var defaults = { display: { theme: "light", size: 12 } };
var settings = { display: { size: 16 } };

var shallow = jQuery.extend({}, defaults, settings);
var deep = jQuery.extend(true, {}, defaults, settings);
```

İlk örnekte ikinci `display` nesnesi ilkinin yerini alır. `shallow.display` içinde yalnızca `size` kalır. İlk parametreye `true` verdiğimizde iç içe alanlar da birleşir. `deep.display` içinde `theme` değeri `"light"` olarak kalır ve `size` değeri `16` olur.
