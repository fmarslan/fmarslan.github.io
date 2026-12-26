---
layout: post
title: "Windows 11’de Python sanal ortamını etkinleştirme hatası"
categories: Python
lang: tr-TR
description: "Windows 11’de PowerShell, Activate.ps1 dosyasını engellediğinde görülen UnauthorizedAccess hatasını tanıyın ve sanal ortamdaki Python’ı doğrudan çalıştırın."
translation_key: "windows-11-python-virtual-environment-unauthorizedaccess-problem-f2a5d708"
permalink: /python/2022/10/23/windows-11-python-virtual-environment-unauthorized-access-problem.html
---

Windows 11’de PowerShell `Activate.ps1` dosyasını çalıştırmıyorsa sanal ortamı yeniden kurmadan önce hata iletisine bakın. Bu örnekte betiği PowerShell yürütme ilkesi engelliyor.

```text

.\env\Scripts\activate : File D:\work\fmarslan\python\env\Scripts\Activate.ps1 cannot be loaded because running scripts is disabled on this system. For more information, see 
about_Execution_Policies at https:/go.microsoft.com/fwlink/?LinkID=135170.
At line:1 char:1
+ .\env\Scripts\activate
+ ~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : SecurityError: (:) [], PSSecurityException
    + FullyQualifiedErrorId : UnauthorizedAccess
```

Yürütme ilkesini değiştirmeden sanal ortamı kullanmak için proje dizininden o ortamdaki Python’ı çağırabilirsiniz. Bu örnekte ortamın dizini `env`.

```powershell
.\env\Scripts\python.exe --version
```

[Python belgelerinde sanal ortamların çalışma şekli](https://docs.python.org/3/library/venv.html#how-venvs-work)
