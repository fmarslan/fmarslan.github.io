---
layout: post
title: "EasyRSA ile OpenVPN istemci sertifikası oluşturma"
categories: easyrsa
lang: tr-TR
description: "Mevcut bir sertifika otoritesiyle OpenVPN istemci sertifikası oluşturma, imzalama ve doğrulama adımlarını 2021 tarihli EasyRSA çıktısı üzerinden izleyin."
translation_key: "openvpn-ve-easyrsa-ile-yeni-sertifika-olusturma-17052b82"
permalink: /easyrsa/2021/04/11/openvpn-ve-easyrsa-ile-yeni-sertifika-olusturma.html
x_default_url: /easyrsa/2021/04/11/openvpn-ve-easyrsa-ile-yeni-sertifika-olusturma.html
image: /assets/img/openvpn-client-certificate.png
image_alt: "Mühründe anahtar bulunan sertifika"
---

OpenVPN kuruluysa ve sertifika otoriteniz (CA) hazırsa yeni istemci için bir anahtar ve sertifika oluşturabilirsiniz. Bu örnekte `gen-req` ile başlayan isteği imzalayıp sertifikayı `openssl verify` ile doğruluyoruz.

**Sürüm kapsamı.** 11 Nisan 2021 tarihli bu notta terminal çıktısı OpenSSL 1.1.1c FIPS sürümünü gösteriyor. OpenVPN ve EasyRSA sürümleri kayıtta yer almıyor. Aşağıdaki tarihler ve geçerlilik süresi bu örneğe ait.

## Sertifika isteğini oluşturma

Tüm adımlarda `{name}` yerine aynı istemci adını yazın. Örnekteki [`nopass`](https://github.com/OpenVPN/easy-rsa/blob/master/easyrsa3/easyrsa) seçeneği istemcinin özel anahtarını şifrelemeden kaydeder. Bu dosyaya erişimi sınırlandırın.

```sh
./easyrsa gen-req {name} nopass

Note: using Easy-RSA configuration from: ./vars

Using SSL: openssl OpenSSL 1.1.1c FIPS  28 May 2019
Generating a RSA private key
..........+++++
..........+++++
writing new private key to '[easyrsapath]/pki/private/[name].key.[key]'
-----
You are about to be asked to enter information that will be incorporated
into your certificate request.
What you are about to enter is what is called a Distinguished Name or a DN.
There are quite a few fields but you can leave some blank
For some fields there will be a default value,
If you enter '.', the field will be left blank.
-----
Common Name (eg: your user, host, or server name) [name]:

Keypair and certificate request completed. Your files are:
req: [easyrsapath]/pki/reqs/[name].req
key: [easyrsapath]/pki/private/[name].key

```

## İstemci isteğini imzalama

```sh
./easyrsa sign-req client {name}

Note: using Easy-RSA configuration from: ./vars

Using SSL: openssl OpenSSL 1.1.1c FIPS  28 May 2019


You are about to sign the following certificate.
Please check over the details shown below for accuracy. Note that this request
has not been cryptographically verified. Please be sure it came from a trusted
source or that you have verified the request checksum with the sender.

Request subject, to be signed as a client certificate for 365 days:

subject=
    commonName                = [name]


Type the word 'yes' to continue, or any other input to abort.
  Confirm request details: yes
Using configuration from [easyrsapath]/pki/safessl-easyrsa.cnf
Enter pass phrase for [easyrsapath]/pki/private/ca.key:
Check that the request matches the signature
Signature ok
The Subject's Distinguished Name is as follows
commonName            :ASN.1 12:'[name]'
Certificate is to be certified until Apr 11 12:31:49 2022 GMT (365 days)

Write out database with 1 new entries
Data Base Updated

Certificate created at: [easyrsapath]/pki/issued/[name].crt

```

## Sertifikayı doğrulama

```sh
openssl verify -CAfile pki/ca.crt pki/issued/{name}.crt

pki/issued/[name].crt: OK

```

## İstemci sertifikasını ve anahtarını kopyalama

```sh

cp pki/issued/{name}.crt {openvpnpath}/client/.
cp pki/private/{name}.key {openvpnpath}/client/.

```

Bu kurulumda istemciye sabit IP atamak için `ccd` dizinindeki `{name}` dosyasına şu satırı ekliyoruz.

```sh
ifconfig-push 10.10.10.200 255.255.255.0
```
