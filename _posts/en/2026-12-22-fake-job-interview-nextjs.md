---
layout: post
title: "A Job Interview, 182 Bytes and Next.js: An Attack Targeting Developers"
date: 2026-12-22
description: "A static analysis of a real developer recruitment email, from its attached PDF to a Next.js configuration file and a JavaScript loader disguised as an SVG."
lang: en-US
tags: [security, nextjs, supply-chain, social-engineering, malware]
translation_key: "fake-developer-interview-nextjs-2026-12-22"
permalink: /en/2026/12/22/fake-job-interview-nextjs.html
x_default_url: /tr/2026/12/22/sahte-is-gorusmesi-nextjs.html
published: true
image: /assets/img/recruitment-case/cover.png
image_alt: "Abstract cover showing a red geometric shape emerging from a folded file"
---

On December 22, 2026, an email with the subject “Software Engineer &#8212; CEX Platform” arrived in my inbox. The sender was recruiting a developer for a centralized cryptocurrency exchange. A four-page role description was attached, and one of the requests was to set up and run a demo project.

For a developer, this is a familiar request. Understanding a project, reviewing its code and preparing for a technical interview are all part of our everyday work. That is precisely what made this incident worth investigating.

The most important file I encountered during static analysis was a purported SVG, only 182 bytes long.

## From a job description to a demo project

The sender address was `info@yugabound[.]com`. The [official Yuga Labs website](https://yuga.com/about/){:target="_blank" rel="noopener noreferrer"} uses the domain `yuga.com`. I could not verify any relationship between the sender or the vacancy and the company. A legitimate company's identity may have been impersonated.

A [third-party domain report dated December 19, 2026](https://www.uidomains.com/daily-report/bound/2026-12-19){:target="_blank" rel="noopener noreferrer"} lists the sender's domain among that day's registrations. I treat this as supporting context since I did not verify the registration date through official RDAP data.

What also surprised me was that the email reached my inbox. In our own company, we spend considerable effort ensuring that ordinary company emails get through spam filters. Here, according to a third-party report, the domain appeared in a registration list just three days earlier. Understanding why the message was accepted would require a separate examination of the email headers and delivery data.

The 71,849-byte PDF was titled “Blockchain / Exchange Engineer — CEX Platform.” Static inspection with pypdf, PyMuPDF and pdfinfo found no JavaScript, embedded files or automatic execution mechanisms. The final page instructed candidates to set up and run a demo project from Google Drive, then complete a Google Forms questionnaire.

Anonymous access to the form returned HTTP 401. I did not sign in or submit it.

The `ExTrade.zip` archive was retrieved as a raw ZIP from a public Drive folder and inspected with Python's `zipfile` module in a cloud sandbox. The 416,730-byte archive contained 171 entries, including 118 files. I did not run the project or install its dependencies.

The recruitment workflow builds trust step by step: an email, a professional PDF, an online application and a technical assignment. Giving a developer a demo project with source code is also perfectly ordinary. The archive contained actual application sources, but being downloadable from a public link establishes neither its provenance nor its open-source licensing. The form's contents could not be verified because anonymous access was unavailable.

## The 182-byte file

At the root of the archive was a familiar-looking `next.config.js`. Line 28 used `require` to load an SVG file.

![Redacted evidence showing the require statement and part of the loader](/assets/img/recruitment-case/evidence-en.png)

*Redacted reconstruction of actual static evidence. Complete source files and the Base64 value have been omitted.*

Despite its extension, `src/assets/watermark.svg` contained JavaScript. An asynchronous function decoded a Base64-hidden remote address, issued an HTTP GET request through `axios.get`, and evaluated the response through `eval(res.data)`.

Base64 provides no encryption here. It obscures the address at first glance. The `eval` call can interpret the server's response as JavaScript. If the server returns valid JavaScript, that code can run with the privileges of the executing process. Together, these behaviors form a loader capable of remote code execution.

## How a development server becomes an attack surface

The root `package.json` defined `dev` and `build` scripts that invoked `next dev` and `next build`, respectively. The [Next.js documentation](https://nextjs.org/docs/app/api-reference/config/next-config-js){:target="_blank" rel="noopener noreferrer"} describes this configuration as a Node.js module used by the server and build phases. Loading the configuration file could trigger its `require` call. As a result, the loader could be activated during an ordinary development workflow, even before the developer sees the application in a browser.

![Technical flow from the recruitment email to possible remote code execution](/assets/img/recruitment-case/flow-en.png)

*Redacted diagram based on actual static evidence. Dashed connectors indicate potential execution stages that were not dynamically verified.*

I did not contact the remote server, retrieve the second-stage payload or start Next.js. The potential execution sequence is inferred from the source code. I have no dynamic evidence of what the second stage would do in this particular case.

Source code, SSH keys, package registry credentials, browser sessions and cloud access keys can all be accessible to the same user on a development workstation. The impact of such a loader depends on the resources available to the process running it.

I think the Node.js ecosystem is particularly attractive for this kind of attack. A project's direct dependencies can bring in hundreds of other packages. JavaScript can run during development, package installation and builds. Inspecting every part of such a large dependency and execution chain is difficult. A suspicious call can easily go unnoticed in a package, import or configuration file. Clicking Debug in an IDE could reach the same trigger if it starts the development server.

Compiled languages have their own challenges. For a binary without source code, static analysis may involve disassembly or decompilation. Controlled behavioral analysis can also help us understand what a program actually does. In either case, I want to understand the full execution chain and which resources the program can access.

## How AI accelerated the investigation

In the past, finding behavior like this could mean inspecting hidden Base64 strings, embedded code and unusual files one at a time. This time, AI-assisted static analysis quickly drew my attention to the JavaScript behind the SVG extension and the remote code evaluation call. I then verified the findings against the file path, size, configuration line and hash values.

AI helped me identify where to begin looking in a large source tree. Today it can speed up dependency and source code reviews, help identify suspicious files, and assist with interpreting behavior logs collected in an isolated environment. Verifying the findings and deciding which privileges a program should have still requires engineering judgment.

For these reasons, I believe that the safest approach to an untrusted project is to start with static analysis in an isolated sandbox and, when needed, examine its behavior under controlled conditions. In this case, the static evidence was sufficient.

## Has this technique been used before?

Microsoft's March 2026 [Contagious Interview research](https://www.microsoft.com/en-us/security/blog/2026/03/11/contagious-interview-malware-delivered-through-fake-developer-job-interviews/){:target="_blank" rel="noopener noreferrer"} documents fake software engineering recruitment processes that induce developers to execute malicious code through technical assessments.

A more specific parallel appears in Guillain Bisimwa's [personal incident analysis](https://guillainbisimwa.medium.com/i-applied-for-a-job-they-opened-a-shell-on-my-mac-2e60e668fa44){:target="_blank" rel="noopener noreferrer"}, published on October 30, 2026. His sample used the same file path, 182-byte size, remote IP and path. The published first and last characters of the loader's hash also match the SHA-256 I calculated. That incident involved reported remote access tooling (RAT) and browser credential theft. I did not observe those activities in my investigation.

There is also a [user report on AbuseIPDB](https://www.abuseipdb.com/check/162.0.228.62){:target="_blank" rel="noopener noreferrer"} concerning the same endpoint. Third-party reports can support an investigation, but they cannot establish an actor's identity on their own.

The evidence shows strong technical similarities to a campaign such as Contagious Interview. I cannot conclusively attribute this incident to a specific attacker or organization.

## Inspect the execution chain first

When reviewing a project, we often focus on its business logic. With an assignment like this, the first thing I need to understand is how the code begins to execute.

- Verify recruitment requests independently through the company's official channels.
- Avoid opening or running an untrusted project in an IDE on your personal or corporate development machine. Review the archive and source files as text in a safe environment first.
- Inspect `package.json`, lockfiles, dependencies, lifecycle scripts, build configuration and unexpected imports. Check the actual contents of files named as images.
- If dynamic analysis is necessary, use an empty, isolated virtual machine with no production keys, personal accounts, credentials or shared working folders. Restrict network access to what is needed.

If a suspicious project has already been executed, isolate the device from the network, notify the security team and initiate incident response. Revoke and replace sessions, SSH keys and API tokens from a clean device. Preserve evidence and investigate potentially affected accounts.

## Indicators of compromise (IOCs)

These indicators are provided for correlation and defense. Network addresses are defanged to prevent accidental connections.

| Indicator | Value |
|---|---|
| Sender domain | `yugabound[.]com` |
| Remote IP and port | `162[.]0[.]228[.]62:3000` |
| Remote path | `/task/parser5` |
| Project archive | `ExTrade.zip` |
| Configuration file | `next.config.js` |
| Loader file | `src/assets/watermark.svg` |

The following table lists the SHA-256 file hashes.

| File | SHA-256 |
|---|---|
| PDF | <code style="overflow-wrap:anywhere;word-break:break-all">f8fae4ba97ecd3ea90de213ff40ae4a88234d4e91bf5d8c42191f3e6555b4438</code> |
| ExTrade.zip | <code style="overflow-wrap:anywhere;word-break:break-all">26fc67e140e9f3deeb556bc5f8297043b39cfd6e67b723a18da209163f9a590d</code> |
| src/assets/watermark.svg | <code style="overflow-wrap:anywhere;word-break:break-all">a79dee440e8660d9117a447abba9e0bfa84e6be7ae31fd850dc5912c2afe5b2c</code> |
| next.config.js | <code style="overflow-wrap:anywhere;word-break:break-all">9363dcbac878cda3cf6fabfbae6ce9bcdda549c8a002341cf05ab9b01c255570</code> |

The investigation was limited to static analysis. No antivirus engine was available, and a VirusTotal hash lookup returned no results. This provides no evidence that the files are safe. The original evidence files, private links and the Base64 value hiding the address have been withheld.

## Final thought

Being able to review a project quickly is a valuable skill for a developer. Allowing code someone sends us to run is a decision about trust. A filename, extension or professionally presented job description cannot make that decision for us.

In this incident, 182 bytes mattered more than the rest of the project.
