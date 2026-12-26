---
layout: post
title: "How to Create an OpenVPN Client Certificate with EasyRSA"
date: 2021-04-11
description: "Request, sign and verify an OpenVPN client certificate with an existing CA. This 2021 EasyRSA example includes the original OpenSSL output."
categories: easyrsa
lang: en-US
translation_key: "openvpn-ve-easyrsa-ile-yeni-sertifika-olusturma-17052b82"
permalink: /en/2021/04/11/creating-a-new-certificate-with-openvpn-and-easyrsa.html
x_default_url: /easyrsa/2021/04/11/openvpn-ve-easyrsa-ile-yeni-sertifika-olusturma.html
image: /assets/img/openvpn-client-certificate.png
image_alt: "Certificate with a key in its seal"
---

With OpenVPN already configured and a certificate authority (CA) in place, each new client needs its own key and certificate. This example follows the request from `gen-req` through signing to verification with `openssl verify`.

**Version scope.** The terminal output in this April 11, 2021 note identifies OpenSSL 1.1.1c FIPS. It records neither the OpenVPN nor the EasyRSA version. The dates and validity period below belong to that example.

## Create the certificate request

Replace `{name}` with the same client name throughout. The original command uses [`nopass`](https://github.com/OpenVPN/easy-rsa/blob/master/easyrsa3/easyrsa), which leaves the client private key unencrypted. Protect access to that file.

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

## Sign the client request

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

## Verify the certificate

```sh
openssl verify -CAfile pki/ca.crt pki/issued/{name}.crt

pki/issued/[name].crt: OK

```

## Copy the client certificate and key

```sh

cp pki/issued/{name}.crt {openvpnpath}/client/.
cp pki/private/{name}.key {openvpnpath}/client/.

```

In this setup, the optional static IP assignment goes in the client’s `{name}` file under `ccd`.

```sh
ifconfig-push 10.10.10.200 255.255.255.0
```
