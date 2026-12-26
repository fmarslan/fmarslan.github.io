---
layout: post
title: "Merge Two JavaScript Objects with jQuery.extend"
date: 2014-11-10
description: "Merge two JavaScript objects into an empty target with jQuery.extend. Compare the default shallow merge with a recursive merge of nested properties."
categories: java
lang: en-US
translation_key: "json-object-merge-237c9e03"
permalink: /en/2014/11/10/json-object-merge.html
---

After parsing JSON, you can combine two objects with [`jQuery.extend`](https://api.jquery.com/jQuery.extend/). Use an empty object as the target to keep the inputs unchanged during the merge.

```javascript
var defaults = { display: { theme: "light", size: 12 } };
var settings = { display: { size: 16 } };

var shallow = jQuery.extend({}, defaults, settings);
var deep = jQuery.extend(true, {}, defaults, settings);
```

In `shallow`, the second `display` replaces the first, so only `size` remains. Passing `true` merges the nested properties. In `deep`, `theme` stays `"light"` and `size` becomes `16`.
