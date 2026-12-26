---
layout: post
title: "Upload Files with jQuery AJAX and FormData"
date: 2014-10-23
description: "Send the selected file as an uploadFile field with FormData and jQuery.ajax. See where the file input, request URL and POST settings fit together."
categories: javascript
lang: en-US
translation_key: "jquery-ajax-file-upload-cf292745"
permalink: /en/2014/10/23/jquery-ajax-file-upload.html
---

In the file input’s `change` handler, let `item` refer to the input element. Once a file is selected, put `item.files[0]` into `FormData` and send it with `jQuery.ajax`.

```javascript
var data = new FormData();
    data.append('uploadFile', item.files[0]);
    jQuery.ajax({
        type : 'post',
        url : '/upload?name=' + encodeURIComponent(item.files[0].name),
        data : data,
        cache : false,
        contentType : false,
        processData : false,
        success : function(d) {

        },
        xhrFields : {
            onprogress : function(progress) {
                var percentage = Math
                        .floor((progress.total / progress.totalSize) * 100);
                console.log('progress', percentage);
                if (percentage === 100) {
                    console.log('Yükleme Tamamlandı');
                }
            }
        },
        error : function(d) {
            console.log("Dosya yüklenemedi");
            console.log(d);
        }     });
```
