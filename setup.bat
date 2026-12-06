@echo off
setlocal

REM ===========================================================================
REM  Library-DFSourceReader - one-time setup for STANDALONE development
REM
REM  It clones, as siblings of this folder:
REM    ..\vwin32fh  vWin32fh, the file-handling library that the library
REM                 itself uses (RefactorFileIO.pkg, SwsFileReader.pkg);
REM    ..\DFUnit    DFUnit, the unit-test library, used only by the test
REM                 program Tests\UnitTests.src.
REM  That is where the DFSourceReaderDev25.0 / 26.0 workspaces expect them.
REM
REM  DFSourceReader25.0.sws is what a DataFlex 25 workspace uses the library
REM  through, and RDC-DFSourceReader-Library.sws is the DataFlex 26 package.
REM  Neither knows DFUnit. The DataFlex 26 package fetches vWin32fh by
REM  itself; a DataFlex 25 workspace adds vWin32fh to its libraries too.
REM ===========================================================================

cd /d "%~dp0"

echo.
echo === Library-DFSourceReader standalone setup ===
echo Folder: %CD%
echo.

where git >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Git was not found on your PATH.
    echo         Install Git ^(or the GitHub Desktop app^), reopen the
    echo         command prompt, and run setup.bat again.
    echo.
    pause
    exit /b 1
)

if exist "..\vwin32fh\.git" (
    echo [vwin32fh] already present - pulling latest...
    git -C "..\vwin32fh" pull --ff-only
) else (
    echo [vwin32fh] cloning as a sibling...
    git clone https://github.com/NilsSve/Library-vwin32fh.git "..\vwin32fh"
    if errorlevel 1 (
        echo.
        echo [ERROR] Could not clone Library-vwin32fh.
        echo         Check your connection and that you can reach:
        echo           https://github.com/NilsSve/Library-vwin32fh.git
        echo.
        pause
        exit /b 1
    )
)

if exist "..\DFUnit\.git" (
    echo [DFUnit] already present - pulling latest...
    git -C "..\DFUnit" pull --ff-only
) else (
    echo [DFUnit] cloning as a sibling...
    git clone https://github.com/NilsSve/Library-DFUnit.git "..\DFUnit"
    if errorlevel 1 (
        echo.
        echo [ERROR] Could not clone Library-DFUnit.
        echo         Check your connection and that you can reach:
        echo           https://github.com/NilsSve/Library-DFUnit.git
        echo.
        pause
        exit /b 1
    )
)

echo.
echo === Setup complete ===
echo.
echo vwin32fh and DFUnit are now siblings of this folder. Open DFSourceReaderDev26.0.sws
echo (or 25.0) in the Studio and build UnitTests.src to run the unit tests
echo of the library.
echo.
pause
exit /b 0
