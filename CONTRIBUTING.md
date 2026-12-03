# Contributing to Fine Font Preview

Thank you for your interest in improving Fine Font Preview.

1. For larger changes, open an issue first so we can agree on the approach.
2. Keep the PowerShell code compatible with Windows PowerShell 2.0. Do not use ternary operators, classes, or the `??` operator.
3. Use only ASCII characters in `.ps1`, `.bat`, and `.nsi` files. Windows PowerShell reads files without a byte order mark as ANSI text.
4. Test on Windows 7 or later, in both 32-bit and 64-bit PowerShell, before you open a pull request.
5. Describe what you changed and how you tested it.

Contributions are accepted under the MIT License (see LICENSE.txt).
