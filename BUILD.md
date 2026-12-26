# Mine-imator build guide
The software is written using GameMaker Language and converted to a separate C++ environment using a custom built GML parser (CppGen). The final executable is built for Windows, Mac OS and Linux using the Qt framework, DirectX/OpenGL rendering and various other libraries.

## GameMaker project
You can open `GmProject/Mine-imator.yyp` directly in GameMaker-LTS2026 for development and debugging, but with the following restrictions:
* Windows-only due to `.dll` dependencies for file operations, window handling, audio importing and movie exporting
* Limitations with `sprite_add` and transparent PNGs, affecting certain blocks, item and cloud textures found in Minecraft resource packs and causes crashes (run `ConvertPng.ps1` to patch extracted files in AppData)
* Slower overall performance
* Invalid workbench thumbnails for assets
* No Minecraft world importer
* No build/placement mode
* No drag-n-drop support for files into Mine-imator
* No multi-window support for secondary views
* No "Cancel" option when closing Mine-imator

You will see "Project Directory Modified" warnings when running due to the "Shady.gml" shader plugin, disable this via File > Preferences > General Settings > Turn on "Automatically reload changed files"

To support all features you must prepare and compile the C++ project:

## C++ project
This guide uses the following folders on Windows:
* Mine-imator repo: `C:\Dev\Mine-imator`
* Third-party libraries: `C:\Dev\...`

For Mac OS/Linux:
* Mine-imator repo: `~/Dev/Mine-imator`
* Third-party libraries: `~/Dev/...`

To change the third-party source code location, set the `DEV_DIR` environment variable. To avoid command-length issues with Qt, it's recommended to be a short path.

## Building Mine-imator (Windows 64-bit)
1. Set up environment and `DEV_DIR` variable
    1. Open command prompt (via Start menu, right click and run as Administrator)
    2. Run `powershell -Command "Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force"` to enable PowerShell scripts.
    3. Run `setx DEV_DIR "C:\Dev" /M`
    4. Run `mkdir C:\Dev`
2. Get Visual Studio from https://visualstudio.microsoft.com/ (2022 or 2026)
    1. Under "Workloads", select "Desktop development with C++"
    2. Under "Individual Components", search for "Git for Windows" and select it
    3. Click "Install"
3. Get Strawberry Perl from https://strawberryperl.com/
4. Open Windows PowerShell (via Start menu)
5. Get Mine-imator sources
    1. Run `cd $env:DEV_DIR`
    2. Run `git clone https://github.com/stuffbydavid/Mine-imator.git`
    3. Run `cd Mine-imator`
6. Set up external libraries and build Qt
    * Run `.\Setup.ps1`
7. Generate Visual Studio project for debugging **(recommended)**
    1. Run `.\Setup.ps1 VisualStudio`
    2. The generated Mine-imator solution will open in Visual Studio
    3. To debug Qt types, install Qt Visual Studio Tools from Extensions > Manage Extensions **(recommended)**
        * Add `C:\Dev\Qt\5.15.19\install\bin\qmake.exe` to Tools > Options > Qt > Versions
    4. Run in Debug or RelWithDebInfo mode
8. GameMaker integration
    1. Scripts, shaders and sprites from the GameMaker project can be accessed in Visual Studio under Mine-imator > GmProject
    2. Changes to shader files are automatically detected during runtime and reloads them 
    3. Changes to GML script files are automatically detected and converted to C++ during compilation
    4. **Note**: The converted `.cpp` files under `CppProject/Generated/` should not be manually edited!
    5. **Note**: Assets must still be added, removed, reorganized or renamed via the GameMaker IDE
9. Generate Release build in `install\`
    * Run `.\Setup.ps1 Release`

## Building Mine-imator (Mac OS Intel)
1. Open terminal (⌘+Space and type terminal)
2. Set up environment and `DEV_DIR` variable
    1. Run `xcode-select --install`
    2. Run `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`
    3. Run `brew install cmake libomp`
    4. Run `export DEV_DIR=$HOME/Dev`, optionally add as a permanent environment variable: [See guide](https://phoenixnap.com/kb/set-environment-variable-mac) **(recommended)**
    5. Run `mkdir -p $DEV_DIR`
3. Get Mine-imator sources
    1. Run `cd $DEV_DIR`
    2. Run `git clone https://github.com/stuffbydavid/Mine-imator.git`
    3. Run `cd Mine-imator`
4. Set up external libraries and build Qt
    * Run `./Setup.sh`
5. Generate Xcode project for debugging **(recommended)**
    1. Install Xcode from the App Store into `/Applications`
    2. Run `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
    3. Run `sudo xcodebuild -license accept`
    4. Run `sudo xcodebuild -runFirstLaunch`
    5. Run `./Setup.sh Xcode`
    6. The generated Mine-imator project file will open in Xcode
    7. Build project (⌘+B) or run (⌘+R)
6. GameMaker integration
    1. Scripts, shaders and sprites from the GameMaker project can be accessed in Xcode under Mine-imator > GmProject
    2. Changes to shader files are automatically detected during runtime and reloads them
    3. Changes to GML script files are automatically detected and converted to C++ during compilation
    4. **Note**: The converted `.cpp` files under `CppProject/Generated/` should not be manually edited!
    5. **Note**: Assets must still be added, removed, reorganized or renamed via the GameMaker IDE
7. Generate release build in `install/`
    * Run `./Setup.sh Release`

## Building Mine-imator (Mac OS ARM)
**Note**: Mine-imator has not been officially built or tested on the ARM architecture.
1. Follow steps 1-4 for Mac OS Intel setup
2. Run `brew install nasm yasm pkg-config`
3. Build libraries for Mac OS ARM
    * Run `./Setup.sh External`
4. Follow steps 5-7 for Mac OS Intel setup

## Building Mine-imator (Linux)
1. Open terminal
2. Install build dependencies
    * **Ubuntu**: Run `sudo apt update && sudo apt-get install -y software-properties-common && sudo add-apt-repository -y --enable-source --enable-source && sudo apt build-dep -y qtbase5-dev && sudo apt install -y git cmake perl clang libomp-dev`
    * **Debian/Linux Mint**: [Enable Source Code Repositories](https://wiki.debian.org/SourcesList), then run `sudo apt build-dep -y qtbase5-dev && sudo apt install -y git cmake perl clang libomp-dev`
    * **Fedora**: Run `sudo dnf install -y dnf-plugins-core && sudo dnf builddep -y qt5-qtbase && sudo dnf install -y git cmake perl clang libomp-devel`
    * **Arch Linux/CachyOS**: Run `sudo pacman -Syu --needed --noconfirm base-devel git cmake perl clang openmp`
3. Set up `DEV_DIR` variable
    1. Run `export DEV_DIR=$HOME/Dev`, optionally add as a permanent environment variable: [See guide](https://contabo.com/blog/how-to-set-and-list-linux-environment-variables/) **(recommended)**
    2. Run `mkdir -p $DEV_DIR`
4. Get Mine-imator sources
    1. Run `cd $DEV_DIR`
    2. Run `git clone https://github.com/stuffbydavid/Mine-imator.git`
    3. Run `cd Mine-imator`
5. Set up external libraries and build Qt
    * Run `./Setup.sh`
6. Use Visual Studio Code project for debugging **(recommended)**
    1. Get Visual Studio Code from https://code.visualstudio.com/
    2. Run `code CppProject` to open the Mine-imator C++ project
    3. Turn off Restricted Mode if needed (Click "Manage" at the top, then "Trust")
    4. Install the **C/C++** and **CMake Tools** extensions from Microsoft (Ctrl+Shift+X)
    5. Run command `CMake: Select a Kit` (Ctrl+Shift+P) and choose `Clang <version>`
    6. Run command `CMake: Set Launch/Debug Target` and choose `Mine-imator`
    7. Debug with Shift+F5 or command `CMake: Debug`
7. GameMaker integration
    1. Changes to shader files under `GmProject/shaders/` are automatically detected during runtime and reloads them
    2. Changes to GML script files under `GmProject/scripts/` are automatically detected and converted to C++ during compilation
    3. **Note**: The converted `.cpp` files under `CppProject/Generated/` should not be manually edited!
8. Generate Release build in `install/`
    * Run `./Setup.sh Release`

## Building libraries (Windows 64-bit) (optional)
1. Get MSYS2 from https://www.msys2.org/
    1. Install into `C:\Dev\msys64`
    2. Open MSYS2 MSYS prompt (via Start menu)
    3. Run `pacman -S --noconfirm make nasm pkgconf`
2. Open Windows PowerShell
3. Run `cd $env:DEV_DIR\Mine-imator`
4. With Qt installed for the target architecture, build all non-Qt libraries
    * Run `.\Setup.ps1 External` for 64-bit or `.\Setup.ps1 External x86` for 32-bit
    * Libraries are copied into `CppProject\External\Win64` or `CppProject\External\Win32`

To build a specific library, use `.\Setup.ps1 <LibraryName>` with `Qt`, `OpenSSL`, `FFmpeg`, `Libzip`, `OpenAL`, `Zstd` or `Assimp`. Append `x86` for 32-bit builds, for example `.\Setup.ps1 Qt x86`.

## Building libraries (Mac OS Intel/ARM) (optional)
1. Open terminal
2. Run `brew install nasm yasm pkg-config`
3. Run `cd $DEV_DIR/Mine-imator`
4. With Qt installed for the target architecture, run `./Setup.sh External` to build all non-Qt libraries
5. Libraries are copied into `CppProject/External/Mac`

To build a specific library, use `./Setup.sh <LibraryName>` with `Qt`, `FFmpeg`, `Libzip`, `OpenAL`, `Zstd` or `Assimp`. Append `x86_64` or `arm64` to select an architecture.

## Building libraries (Linux) (optional)
1. Open terminal
2. Install build dependencies
    * **Ubuntu/Debian/Linux Mint**: Run `sudo apt install -y nasm yasm pkg-config`
    * **Fedora**: Run `sudo dnf install -y nasm yasm pkgconf-pkg-config`
    * **Arch Linux/CachyOS**: Run `sudo pacman -S --needed --noconfirm nasm yasm pkgconf`
3. Run `cd $DEV_DIR/Mine-imator`
4. With Qt installed, run `./Setup.sh External` to build all non-Qt libraries
5. Libraries are copied into `CppProject/External/Linux`

To build a specific library, use `./Setup.sh <LibraryName>` with `Qt`, `OpenSSL`, `FFmpeg`, `Libzip`, `OpenAL`, `Zstd` or `Assimp`.

## Building Mine-imator (on Windows 64-bit for 32-bit)
1. Follow steps 1-5 for Windows 64-bit setup
2. Set up external libraries and build Qt for Windows 32-bit
    * Run `.\Setup.ps1 Qt x86`
3. Generate Release build in `install-Win32\`
    * Run `.\Setup.ps1 Release x86`

## Building Mine-imator (on Mac OS ARM for Intel)
**Note**: Mine-imator has not been officially built or tested on the ARM architecture.
1. Follow steps 1-3 for Mac OS Intel setup
2. Run `sudo softwareupdate --install-rosetta --agree-to-license`
3. Run `brew install nasm yasm pkg-config`
4. Build libraries for Mac OS Intel
    1. Run `./Setup.sh Qt x86_64`
    2. Run `./Setup.sh External x86_64`
5. Generate Release build in `install/`
    * Run `./Setup.sh Release x86_64`

## Guide coverage
This guide has been tested on the following systems. If you run into troubles or errors, please [open a Github issue](https://github.com/stuffbydavid/Mine-imator/issues) with details.
* Windows 11 25H2 64-bit
* Mac OS Sonoma 14
* Ubuntu 20.04.6
* Ubuntu 26.04
* Fedora Workstation 44
* Linux Mint LMDE 7
* CachyOS
