# Licenses in this repository

WebKit is not under a single license, and upstream does not ship one top-level license file. What applies depends on the directory:

| Where | License | Text |
|---|---|---|
| `Source/WebCore` | LGPL-2.0 or LGPL-2.1 (many files), BSD-2-Clause style (Apple's files) | `Source/WebCore/LICENSE-LGPL-2`, `LICENSE-LGPL-2.1`, `LICENSE-APPLE`, and the header of each file |
| `Source/JavaScriptCore` | LGPL-2.0 and BSD-2-Clause style | `Source/JavaScriptCore/COPYING.LIB` and the file headers |
| `Source/WTF` | BSD-2-Clause style, plus bundled code | `Source/WTF/LICENSE-*.txt` |
| `Source/ThirdParty` and other bundled code | each project's own license | the files next to that code |
| The Dot port (`Source/WebKit/Dot`-style files, CMake glue) | BSD-3-Clause, Copyright 2026 Reion Wong, as in the other Dot repositories | the header of each file |

Shipping a library that is partly LGPL means giving users the source of that library with your changes and letting them replace it with a modified version. Read the header of a file before you rely on its terms.
