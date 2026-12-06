# DFSourceReader

Reads DataFlex source the way the compiler does. For every line of a source file it tells you what the line is: code, a block comment, the text of a DF 23 multi-line string, a `#HEADER` region line, or a legacy report image line. It also tells you which lines are macro code (`#COMMAND` and `#DATA` blocks, directive lines).

A tool that reads DataFlex source needs this before it can do anything else. Code inside a string or a comment is not code; a `#COMMAND` line inside a block comment opens no macro block; an `@"...` string can run over several lines and end in the middle of one. The rules here were measured on DataFlex 26 with compile probes.

DFSourceReader is a helper library for tools that read DataFlex source, used for example by:

- [DFRefactor](https://github.com/NilsSve/DfRefactor), the refactoring tool it was taken out of, where the same walk reads every file it changes, guarded by DFRefactor's unit tests;
- [DFUnitTestBuilder](https://github.com/NilsSve/DFUnitTestBuilder) (in preparation), which finds the methods that need a unit test and writes DFUnit test stubs for them.

> Work in progress: version 0.1 holds the line walk. Encoding-aware file reading may follow.

## Use it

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

## Install

- **DataFlex 26:** add the package `RDC-DFSourceReader-Library` (git source `https://github.com/NilsSve/Library-DFSourceReader.git`).
- **DataFlex 25:** clone the repository and add `DFSourceReader25.0.sws` to the workspace's libraries.

## Unit tests

Run `setup.bat` once: it clones [DFUnit](https://github.com/NilsSve/Library-DFUnit) as a sibling folder. Then open `DFSourceReaderDev26.0.sws` (or `25.0`) in the Studio and build `UnitTests.src`. The tests live in the `Tests` folder, which only the Dev workspaces use, so a workspace that uses the library never sees them.

## Licence

MIT - see [LICENSE](LICENSE).
