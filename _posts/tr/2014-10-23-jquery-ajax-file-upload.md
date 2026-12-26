---
layout: post
title: "jQuery AJAX ve FormData ile dosya yükleme"
categories: javascript
lang: tr-TR
description: "Dosya alanından seçilen ilk dosyayı FormData ile bir POST isteğine ekleyin. Örnekte jQuery.ajax ayarlarını ve uploadFile alanını görebilirsiniz."
translation_key: "jquery-ajax-file-upload-cf292745"
permalink: /javascript/2014/10/23/jquery-ajax-file-upload.html
---

Dosya seçildiğinde çalışan `change` fonksiyonunda `item` dosya alanını temsil ediyor. Seçilen ilk dosyayı `FormData` nesnesine ekleyip `jQuery.ajax` ile gönderiyoruz.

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
