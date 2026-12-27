# DFSourceReader

Reads DataFlex source the way the compiler does. For every line of a source file it tells you what the line is: code, a block comment, the text of a DF 23 multi-line string, a `#HEADER` region line, or a legacy report image line. It also tells you which lines are macro code (`#COMMAND` and `#DATA` blocks, directive lines).

A tool that reads DataFlex source needs this before it can do anything else. Code inside a string or a comment is not code; a `#COMMAND` line inside a block comment opens no macro block; an `@"...` string can run over several lines and end in the middle of one. The rules here were measured on DataFlex 26 with compile probes.

DFSourceReader is a helper library for tools that read DataFlex source, used for example by:

- [DFRefactor](https://github.com/NilsSve/DfRefactor), the refactoring tool it was taken out of, where the same walk reads every file it changes, guarded by DFRefactor's unit tests;
- [DFUnitTestBuilder](https://github.com/NilsSve/DFUnitTestBuilder) (in preparation), which finds the methods that need a unit test and writes DFUnit test stubs for them.

Since version 0.2 it also reads and writes the files the source lives in, in the encoding they have, and reads a DataFlex 26 `.sws` workspace file. The library uses [vWin32fh](https://github.com/NilsSve/Library-vwin32fh) for these.

## Use it: the line walk

```
Use DFSourceReader.pkg
```

Everything is a global function: there is no object to create.

| Function | What it does |
|---|---|
| `srScanSourceFile(&asLines)` | Every line of a file, in order: a `tLineInfo` per line, with `eKind` (`LK_Code`, `LK_BlockComment`, `LK_StringText`, …) and `eMacro` (`MC_None`, `MC_CommandBlock`, …) |
| `srScanSourceLine(sLine, sOpenIn, bCode)` | One line, told which string or block comment is open at its start (`""`, `'"""'`, `'"'`, `"'"` or `"/*"`): where its strings, end comment and block comment begin and end. With `bCode` True also the line's code, strings and comments blanked |
| `srCodeOnlyLine(sLine)` | One line's code: strings blanked, comments cut, every position kept |
| `srMacroCodeFlags(&asLines)` | One Boolean per line: True = macro code |
| `srIsImageStart`, `srIsImageEnd`, `srIsHeaderStart`, `srIsHeaderEnd` | The one-line tests the walk uses |
| `srIsCOMProxyFile(&asLines)`, `srIsCOMProxyFirstLine(sLine)`, `srIsCOMProxyCLSIDLine(sLine)` | A file of COM proxy classes the Studio generated (Import COM Object Library): its first line is the comment "DataFlex COM proxy classes generated from ...", or - the older form - one of its first five lines is the comment "// CLSID: {...}" and a class that is a Mixin, a cComAutomationObject or a cComActiveXControl follows (`srIsCOMProxyCLSIDLine(sLine)`). A tool that changes, ranks or tests a workspace's own code leaves it out |
| `srIsDUFUpdateFile(&asLines)`, `srIsDUFUpdateLine(sLine)` | A file of database update code the DUF Update Code Generator wrote: one of its first three lines is the comment "// Created by: 'DUF Update Code Generator' ...". It is run once by DUF, not tested, so a tool that changes, ranks or tests a workspace's own code leaves it out |

```
String[] asLines
tLineInfo[] aInfo
Integer i

// ... read the file into asLines ...
Move (srScanSourceFile(&asLines)) to aInfo
For i from 0 to (SizeOfArray(aInfo) - 1)
    If (aInfo[i].eKind = LK_Code and aInfo[i].eMacro = MC_None) Begin
        // a line of real code: srCodeOnlyLine gives it without strings and comments
    End
Loop
```

## Use it: files and workspaces

These are global functions too. Their names start with `rf`, because they were written for DFRefactor; DFRefactor calls them under the same names.

| Package | What it holds |
|---|---|
| `cEncodingHelpers.pkg` | Reading and writing a source file in its own encoding: OEM, or UTF-8 with a BOM, the line breaks kept. `rfReadEncodedFileAsStringArray(sFile)`, `rfWriteEncodedFileFromStringArray`, `rfFileHasBOM`, `rfDetectFileLineBreak`, `rfReadToolOutputLines` (a console tool's redirected output, each line in the encoding its own bytes have) |
| `RefactorFileIO.pkg` | File helpers: `rfFileSearch`, `rfDeleteFile`, `rfRenameFile` (it never overwrites), `rfIsFileReadOnly`, `rfDirectoryCreateEx`, `rfWriteFailureReason`, channel file I/O (`rfOpenInput` / `rfOpenOutput`), `rfParseJsonFile` |
| `SwsFileReader.pkg` | `rfReadSwsJsonFile(sFile)`: a DataFlex 26 JSON `.sws` file as a `tSwsFile` struct (paths, dependencies, overrides, projects, Studio settings, package data). `rfCanonicalPath` collapses `.` and `..` in a path |
| `SwsFile.h.pkg` | The `tSwsFile` structs alone, for a program that declares them early |

```
Use cEncodingHelpers.pkg

String[] asLines
Move (rfReadEncodedFileAsStringArray("C:\MyApp\AppSrc\Order.vw")) to asLines
```

## Install

- **DataFlex 26:** add the package `RDC-DFSourceReader-Library` (git source `https://github.com/NilsSve/Library-DFSourceReader.git`). It brings vWin32fh with it.
- **DataFlex 25:** clone the repository and add `DFSourceReader25.0.sws` to the workspace's libraries, and [vWin32fh](https://github.com/NilsSve/Library-vwin32fh)'s `StudioLibrary\vWin32fh-Library-DF25.0.sws` too.

## Unit tests

Run `setup.bat` once: it clones [vWin32fh](https://github.com/NilsSve/Library-vwin32fh) and [DFUnit](https://github.com/NilsSve/Library-DFUnit) as sibling folders. Then open `DFSourceReaderDev26.0.sws` (or `25.0`) in the Studio and build `UnitTests.src`. The tests live in the `Tests` folder, which only the Dev workspaces use, so a workspace that uses the library never sees them.

## Licence

MIT - see [LICENSE](LICENSE).
