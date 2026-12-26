---
layout: post
title: "Solr 8.7’de iç içe belgeleri yapılandırma"
categories: Solr
lang: tr-TR
description: "Solr 8.7 şemasında üst ve alt belgelerin alanlarını tanımlayın. İç içe belgeleri indeksleyip sorgu sonucunda alt belgeleri üst belgeyle birlikte alın."
translation_key: "solr-nested-field-d1828d04"
permalink: /solr/2021/07/28/solr-nested-field.html
---

Solr 8.7’de bir üst belgeyle alt belgelerini aynı sorgu sonucunda nasıl alırız? Önce şemadaki alanları tanımlayıp belgeleri indeksleyelim, ardından sorguda `fl=*,[child]` kullanalım.

1. adım scheme.xml içeriği aşağıdaki gibi olmalı

```xml
<!-- Scheme.xml -->

....


<?xml version="1.0" encoding="UTF-8"?>
<schema name="PublicationSchema" version="7.4">
  <types>
      ....
        <fieldType name="_nest_path_" class="solr.NestPathField"/>
      ....
    
  </types>
  <fields>
    
    <field name="_root_" type="string" docValues="true" indexed="true" stored="true"/>
    <field name="_nest_path_" type="_nest_path_" indexed="true" stored="true" multiValued="false"/>
        
    <field name="id" type="string"  required="true" indexed="true" stored="true" multiValued="false"/>

    <field name="col1" type="text" indexed="true" stored="true"/>
    
    <field name="child1_col1" type="text" indexed="true" stored="true"  multiValued="false" />
    <field name="child1_col2" type="text" indexed="true" stored="true"  multiValued="false" />
    
    <field name="child2_col1" type="text" indexed="true" stored="true"  multiValued="true"  />
    <field name="child2_col2" type="text" indexed="true" stored="true"  multiValued="true"  />
    
    <field name="_version_" type="long" indexed="true" stored="true" multiValued="false"/>
    <field name="defaultSearchField" type="text" multiValued="true"/>

  </fields>

  <uniqueKey>id</uniqueKey>
  <df>defaultSearchField</df>
  <solrQueryParser q.op="AND"/>

  <copyField source="child1_col1" dest="defaultSearchField"/>
  <copyField source="child1_col2" dest="defaultSearchField"/>
  <copyField source="child2_col1" dest="defaultSearchField"/>
  <copyField source="child2_col2" dest="defaultSearchField"/>
  <copyField source="col1" dest="defaultSearchField"/>

</schema>

```
bu scheme için upconfig yaptıktan sonra indexleme kısmına geçiyoruz indexleme için aşağıdaki şekilde istek gönderebiliriz.

```sh

curl --location --request POST 'http://{SOLR_HOST}:8983/solr/{COLLECTION}/update?commit=true' \
--header 'Content-Type: application/json' \
--data-raw '[
    {
        "id": "1",
        "col1": "val1",
        "child1": {
            "child1_col1": "val",
            "child1_col2": "val",
            "col1": "val"
        },
        "child2": [
            {
                "child2_col1": "val",
                "child2_col2": "val",
                "col1": "val"
            },
            {
                "child2_col1": "val",
                "child2_col2": "val",
                "col1": "val"
            }
        ]
    }
]'

```

bu şekilde indexlemeniz yapılmış olacaktır. arama için normalda search yaptığınızda tüm child docsları sanki ayrı docs gibi göreceksiniz heyacan yapmayın :) solr child dökümanların hepsini asıl göküman gibi indexliyor zaten bu sebepten schemeda dikkat ederseniz child fieldlarda sanki parent obje field gibi tanımlandı. peki bunu json gibi görmek için ne yapıyoruz cevap çok basit :) 

fl parametresine *, [child] ekleyin yeterli ``&fl=*,[child]`` şeklinde burada [child] için çeşitli sorgulama metodları mevcuttur detaylı bilgi için solr docs a bakabilrisiniz

Kaynak : [Solr Docs](https://solr.apache.org/guide/8_7/searching-nested-documents.html)


