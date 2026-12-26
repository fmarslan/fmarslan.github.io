---
layout: post
title: "Python venv Activation Errors in Windows 11 PowerShell"
date: 2022-10-23
description: "PowerShell may block Activate.ps1 on Windows 11. Identify the UnauthorizedAccess message and run the virtual environment’s Python interpreter directly."
categories: Python
lang: en-US
translation_key: "windows-11-python-virtual-environment-unauthorizedaccess-problem-f2a5d708"
permalink: /en/2022/10/23/python-windows-11-virtual-environment-problem.html
---

If PowerShell blocks `Activate.ps1`, check the error message before recreating the environment. In this Windows 11 example, the execution policy blocks the activation script.

```text

.\env\Scripts\activate : File D:\work\fmarslan\python\env\Scripts\Activate.ps1 cannot be loaded because running scripts is disabled on this system. For more information, see 
about_Execution_Policies at https:/go.microsoft.com/fwlink/?LinkID=135170.
At line:1 char:1
+ .\env\Scripts\activate
+ ~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : SecurityError: (:) [], PSSecurityException
    + FullyQualifiedErrorId : UnauthorizedAccess
```

To use the environment without changing the execution policy, call its interpreter directly from the project directory. Here the environment folder is `env`.

```powershell
.\env\Scripts\python.exe --version
```

[Python documentation on how virtual environments work](https://docs.python.org/3/library/venv.html#how-venvs-work)
