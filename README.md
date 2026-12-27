# LibreMerge for FreeBSD and OpenBSD

Created and directed by **Alfredo Llaquet-Alsina**. Implemented by **ChatGPT**.

LibreMerge shows two or three files or folders side by side. You can review each difference, copy changes between files, and save a report or patch. This repository provides independently maintained FreeBSD and OpenBSD versions of [LibreMerge](https://github.com/iagodpassos/libremerge).

[LibreMerge 1.10.0 for FreeBSD and OpenBSD](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.10.0-bsd.1) can [merge two sets of changes to the same file](#merge-two-edits-of-the-same-file). In folder comparisons, the new **Copy** submenu shows how many selected items you can copy in each direction. **Mark All** in the Find dialog highlights every match.

## Contents

- [FreeBSD](#freebsd)
  - [Install from a FreeBSD package](#install-from-a-freebsd-package)
  - [Verify the FreeBSD package](#verify-the-freebsd-package)
  - [Update from the FreeBSD package](#update-from-the-freebsd-package)
  - [Install on FreeBSD from source](#install-on-freebsd-from-source)
  - [Update on FreeBSD from source](#update-on-freebsd-from-source)
- [OpenBSD](#openbsd)
  - [Install from an OpenBSD package](#install-from-an-openbsd-package)
  - [Update from an OpenBSD package](#update-from-an-openbsd-package)
  - [Install on OpenBSD from source](#install-on-openbsd-from-source)
  - [Update on OpenBSD from source](#update-on-openbsd-from-source)
- [Compare files or folders](#compare-files-or-folders)
  - [Merge two edits of the same file](#merge-two-edits-of-the-same-file)
  - [Compare items from your file manager](#compare-items-from-your-file-manager)
  - [Save a report or patch](#save-a-report-or-patch)
- [Run the automated tests (optional)](#run-the-automated-tests-optional)
- [Compatibility](#compatibility)
- [About the Author](#about-the-author)
- [Nerd Section](#nerd-section)
- [Original LibreMerge README](#original-libremerge-readme)

## FreeBSD

For a ready-to-use copy, choose the package for your FreeBSD major version. In a terminal, run `freebsd-version -u` to check the version and `uname -m` to check the architecture. Both packages require `amd64`, the 64-bit Intel or AMD architecture. If you run **FreeBSD 15.2**, choose the **FreeBSD 15** package. The same download works with both FreeBSD package repositories, Quarterly and Latest.

### Install from a FreeBSD package

Save the package for your version of FreeBSD in a new directory. [Verify the download](#verify-the-freebsd-package) before installing it. Open a **root shell** in the directory where you saved it and run the matching command below.

| Release download | Command to run as root |
| --- | --- |
| [FreeBSD 14 amd64 package](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/libremerge-1.10.0_1-FreeBSD-14-amd64.pkg) | `pkg install ./libremerge-1.10.0_1-FreeBSD-14-amd64.pkg` |
| [FreeBSD 15 amd64 package](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/libremerge-1.10.0_1-FreeBSD-15-amd64.pkg) | `pkg install ./libremerge-1.10.0_1-FreeBSD-15-amd64.pkg` |

The `./` tells `pkg` to install the package in the current directory. `pkg` fetches any missing runtime dependencies from your configured FreeBSD repositories. Open **LibreMerge** from your desktop’s applications menu, or run `libremerge` in a terminal as your regular user.

### Verify the FreeBSD package

Save [SHA256SUMS for LibreMerge 1.10.0](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/SHA256SUMS) in the same directory as your `.pkg` file. Keep both original filenames. Before installing or updating, run this command in that directory as your regular user.

```sh
sha256sum --ignore-missing -c SHA256SUMS
```

Look for your package’s exact filename followed by `: OK`. This confirms that the download matches the published checksum. The command skips release files you did not download. If your package shows `FAILED`, download it again and repeat the check. If its name is missing from the output, check the directory, filenames, and release revision before proceeding.

### Update from the FreeBSD package

You can upgrade directly from `1.7.0_1`, `1.8.0_1`, `1.9.0_1`, or `1.9.0_2` to **`1.10.0_1`**. The same procedure works if the old copy will not open and the terminal reports that `Qt_6.12` is missing. You can keep your current FreeBSD package branch.

1. Close LibreMerge if it is running. Download the package for your FreeBSD major version from the [package table](#install-from-a-freebsd-package) or the [releases page](https://github.com/AlfredoLlaquet/libremerge-bsd/releases). Save it in a new directory.
2. [Verify the package](#verify-the-freebsd-package) with the new release’s `SHA256SUMS`. In a root shell, run the matching installation command from the table in that directory.
3. As your regular user, run `pkg query '%v' libremerge` in a terminal. You should see `1.10.0_1`. Run `libremerge --help` to check that the program starts and displays its command-line options.

The `_1` identifies the FreeBSD package revision. Running `libremerge --version` prints `LibreMerge 1.10.0`.

### Install on FreeBSD from source

These steps build LibreMerge with the base system’s Clang and `make` and install it under `/usr/local`.

1. In a root shell, install the dependencies.

   ```sh
   pkg install git cmake qt6-base qt6-svg qt6-imageformats qt6-translations \
       poco boost-libs icu re2c lemon googletest
   ```

2. As your regular user, clone this fork and build the application. The first time you run CMake, it downloads the grammars LibreMerge uses to highlight source code.

   ```sh
   git clone https://github.com/AlfredoLlaquet/libremerge-bsd.git
   cd libremerge-bsd
   cmake -S . -B build -G "Unix Makefiles" -DCMAKE_MAKE_PROGRAM=/usr/bin/make \
       -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
   cd build
   make -j2
   ```

3. From the same `build` directory, install with root privileges.

   ```sh
   su root -c 'make install'
   ```

4. In your graphical desktop session, start LibreMerge as your regular user.

   ```sh
   libremerge
   ```

The [complete FreeBSD source archive](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/libremerge-1.10.0_1-source.tar.gz) includes the syntax grammars used by the binary packages. To prepare for an offline build, install the dependencies in step 1 while you have internet access. Save the archive and [SHA256SUMS](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/SHA256SUMS) in the same directory. As your regular user, run the checksum command there and look for `libremerge-1.10.0_1-source.tar.gz: OK`.

```sh
sha256sum --ignore-missing -c SHA256SUMS
```

Once the checksum matches, run these commands in the same directory. When the build finishes, continue with step 3 in the `build` directory.

```sh
tar -xzf libremerge-1.10.0_1-source.tar.gz
cd libremerge-1.10.0_1
cmake -S . -B build -G "Unix Makefiles" -DCMAKE_MAKE_PROGRAM=/usr/bin/make \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DLM_TREE_SITTER_DOWNLOAD_DIR="$PWD/distfiles"
cd build
make -j2
```

### Update on FreeBSD from source

Close LibreMerge. If you built from a downloaded archive, repeat the [installation steps](#install-on-freebsd-from-source) with the new archive in a fresh directory.

If you used Git, open a terminal as your regular user at the **top level of your existing clone**, in the directory containing `CMakeLists.txt`. Run `git remote get-url origin` to check where Git fetches updates. If the address still includes `libremerge-freebsd`, run the command below to use `libremerge-bsd` instead.

```sh
git remote set-url origin https://github.com/AlfredoLlaquet/libremerge-bsd.git
```

Pull the latest changes and rebuild in the existing `build` directory.

```sh
git pull --ff-only
cmake -S . -B build -G "Unix Makefiles" -DCMAKE_MAKE_PROGRAM=/usr/bin/make \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
cd build
make -j2
```

From that same `build` directory, reinstall with root privileges. The next time you launch `libremerge`, it will run the updated version.

```sh
su root -c 'make install'
```

## OpenBSD

Choose the [package](#install-from-an-openbsd-package) for a quick installation or [build LibreMerge from source](#install-on-openbsd-from-source).

### Install from an OpenBSD package

The package is for **OpenBSD 8.0 on amd64**. Run `uname -r` and `machine -a` to check your system. Save the [OpenBSD 8.0 amd64 package](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/libremerge-1.10.0.tgz) and its [SHA256 file](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/SHA256) in a directory of their own. As your regular user, verify the download in that directory.

```sh
sha256 -C SHA256 libremerge-1.10.0.tgz
```

Once `sha256` reports `OK`, open a root shell in the directory containing the package and run the following command. The command trusts this directory for the fork’s unsigned package and uses your configured OpenBSD mirror for dependencies.

```sh
env TRUSTED_PKG_PATH="$PWD" PKG_PATH=installpath pkg_add libremerge-1.10.0
```

Run `libremerge` as your regular user in your graphical session, or open **LibreMerge** from the applications menu. To remove the package later, run `pkg_delete libremerge` as root.

### Update from an OpenBSD package

Close LibreMerge. Download the newer OpenBSD package and its matching `SHA256` file from the [installation section](#install-from-an-openbsd-package) or the [releases page](https://github.com/AlfredoLlaquet/libremerge-bsd/releases). Save them together in a fresh directory and verify the new filename as shown above. For this release, the expected package name is `libremerge-1.10.0`.

Run these commands in a root shell in the download directory to upgrade the installed package and check the result.

```sh
env TRUSTED_PKG_PATH="$PWD" PKG_PATH=installpath pkg_add -u libremerge
pkg_info -e libremerge-1.10.0
```

The second command prints the new package name when it is installed. Reopen LibreMerge in your desktop session as your regular user.

### Install on OpenBSD from source

Use an OpenBSD 8.0 installation with the compiler and X sets. The following commands install under `/usr/local`.

1. In a root shell, install the dependencies.

   ```sh
   pkg_add git cmake ninja qt6-qtbase qt6-qtsvg qt6-qtimageformats qt6-qttranslations \
       boost icu4c libarchive re2c gtest pcre2 libutf8proc vulkan-headers
   ```

2. As your regular user, clone the fork and build it. The first time you run CMake, it downloads the syntax-highlighting grammars, Poco Foundation, and SQLite Lemon. CMake verifies each download against its expected SHA-256 checksum. The [complete OpenBSD source archive](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/download/v1.10.0-bsd.1/libremerge-1.10.0-source.tar.gz) contains those same inputs for an [offline build](packaging/openbsd/README.md).

   ```sh
   git clone https://github.com/AlfredoLlaquet/libremerge-bsd.git
   cd libremerge-bsd
   cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
   cmake --build build --parallel 2
   ```

3. From the top of the same checkout, install with root privileges. Then start `libremerge` from your regular user’s desktop session.

   ```sh
   su root -c 'cmake --install build'
   ```

To make a binary package of your own, see [Building the OpenBSD port](packaging/openbsd/README.md).

### Update on OpenBSD from source

Close LibreMerge. If you built from a downloaded archive, repeat the [archive build](packaging/openbsd/README.md#build-from-the-complete-source-archive) with the new archive in a fresh directory.

If you used Git, open a terminal as your regular user at the **top level of your existing clone**, in the directory containing `CMakeLists.txt`. Run `git remote get-url origin` to check where Git fetches updates. If the address still includes `libremerge-freebsd`, run the command below to use `libremerge-bsd` instead.

```sh
git remote set-url origin https://github.com/AlfredoLlaquet/libremerge-bsd.git
```

Run these commands in the same directory to fetch the latest changes for your branch and rebuild LibreMerge.

```sh
git pull --ff-only
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
cmake --build build --parallel 2
```

From the same top-level directory, reinstall with root privileges. Then reopen `libremerge` as your regular user.

```sh
su root -c 'cmake --install build'
```

## Compare files or folders

Start LibreMerge from the applications menu. Select the left and right files or folders and choose **Compare**. You can also compare two files or two folders from a terminal. Replace the example names below with your own paths.

```sh
libremerge left.txt right.txt
libremerge old-folder new-folder
```

In a file comparison, press **F8** for the next difference. Use **Merge → Copy to Right** or **Copy to Left** to copy the selected change, then save the edited file. By default, saving creates a `.bak` copy beside the original. **Options → Backup Files** controls the location, naming, and whether folder comparisons also create backups. For a folder comparison, open a changed file from the results to review its differences.

### Merge two edits of the same file

Suppose two people edited separate copies of the same file. Open the two edited copies on the left and right, with the original in the middle. Click the middle pane before making any edits and choose **Merge → Auto Merge**. LibreMerge applies changes that do not conflict. Where the two copies disagree about how to change the same passage, the middle pane keeps the original text. Check the number of unresolved conflicts and review those passages before saving.

To keep all three files intact, you can write the result to a fourth file from a terminal. **Choose a new output filename.** An existing file with that name could be overwritten. In the directory containing the three text files, replace the example names with your own and run the following command.

```sh
libremerge -noninteractive -noprefs -u -am -o merged.txt left.txt original.txt right.txt
```

The `-am` option merges the edits into the middle pane. The `-o` option names the output file. The `-u` option keeps this comparison out of LibreMerge’s list of recent comparisons. If the terminal reports `Unresolved conflicts: 1`, the saved file still contains the original wording at one disputed passage. Compare the result with both edits before you use it.

### Compare items from your file manager

After installing or upgrading, open LibreMerge once from your applications menu. LibreMerge sets up the right-click menu for your account on supported desktops. In Dolphin, Nemo, or Nautilus, select two or three files or folders. Right-click the selection and choose **LibreMerge**. If you select just one item, LibreMerge opens the selection window so you can choose what to compare it with.

To compare files in different folders, use the advanced menu.

1. In LibreMerge, choose **Edit → Options → Shell Integration**. Check **Add to context menu** and **Enable advanced menu**, then click **OK**.
2. In your file manager, right-click the first file and choose **Select Left**.
3. Open the other folder, right-click the second file, and choose **Compare**.

Under **Shell Integration**, you can also add **New Text Compare** and **Options** to the application launcher’s menu.

Nautilus needs Python extension support. Restart Nautilus to load the menu. LibreMerge has no right-click menu for Thunar on Xfce or Caja on MATE. You can still start comparisons from LibreMerge or the terminal on those desktops.

### Save a report or patch

**Choose a new filename for each report or patch.** Writing to an existing file can replace its contents. A report can include your file paths, text, or pictures. Review the report before sharing it.

- To show someone the differences, open a comparison and choose **Tools → Generate Report**. For text files, tables, or images, LibreMerge creates an HTML page you can open in a browser. In a folder comparison, choose a comma-separated list, a tab-separated list, HTML, or XML. The folder report follows the filters and columns you see on screen.
- To save changes that someone can apply with a patch program, open a text comparison and choose **Tools → Generate Patch**. Check the order of the files, choose **Unified**, and select where to save the patch. The patch describes how to turn the left file into the right one.

To save a report from a terminal and have LibreMerge close when the comparison finishes, run these commands in a directory where you can write files. Replace the input names with your own. The first command writes an HTML page. The second uses the default comma-separated format for folders. The `-noprefs` option ignores your saved preferences for these runs.

```sh
libremerge -noninteractive -noprefs -or files.html left.txt right.txt
libremerge -noninteractive -noprefs -or folders.csv old-folder new-folder
```

## Run the automated tests (optional)

After building on either system, you can run CTest as your regular user from the `build` directory inside your clone. It checks the comparison engine and image merging, including file and folder comparisons, filters, and how dates are interpreted in your local time zone.

```sh
ctest --output-on-failure
```

CTest prints the name and output of each failed test. The full log for the most recent run is `Testing/Temporary/LastTest.log`, relative to the build directory.

## Compatibility

All packages listed here are for **amd64** (64-bit Intel or AMD). Choose the package for your operating system and release.

| Package | Built on | Installation tests passed |
| --- | --- | --- |
| FreeBSD 14 amd64 | 14.4-RELEASE | Quarterly and Latest on 14.4-RELEASE and 14.5-RELEASE |
| FreeBSD 15 amd64 | 15.1-RELEASE-p6 | Quarterly and Latest on 15.1-RELEASE-p6 and 15.2-RELEASE |
| OpenBSD 8.0 amd64 | 8.0 | Fresh installation on 8.0 and upgrade from the published `libremerge-1.9.0` package |

On **FreeBSD amd64**, later patch levels and minor releases in the same major series should work if compatible versions of Qt and the other required libraries are available. A later 14.x release would use the FreeBSD 14 package.

For each FreeBSD release and package branch in the table, we tested a fresh installation and direct upgrades from `1.7.0_1`, `1.8.0_1`, `1.9.0_1`, and `1.9.0_2`. All 40 installations passed. All 32 upgrades kept the installed Qt version and the saved appearance setting.

On **OpenBSD 8.0 amd64**, the tests also covered a fresh source build and an update from a LibreMerge 1.9.0 checkout. Both passed the file and folder comparison, merge, and backup checks. An OpenBSD binary package is specific to its release and architecture.

If you start LibreMerge from a terminal on OpenBSD, you may see a `GLib-CRITICAL` message mentioning `g_main_context_pop_thread_default`. The same warning appeared in 1.9.0. The installation tests reproduced it without any differences in the saved files, backups, or reports. The [investigation notes](BETTER_AGENTS.md#glib-critical-warnings-on-openbsd) describe what we know so far.

## About the Author

Alfredo Llaquet-Alsina is a BSD enthusiast and a writer. His literary work is freely available at [www.TheCrumbs.org](https://www.thecrumbs.org/).

## Nerd Section

LibreMerge combines a Qt 6 interface with WinMerge’s comparison engine. This checkout integrates [LibreMerge 1.10.0](https://github.com/iagodpassos/libremerge/tree/6847f0f91e7b6d344fa206955785ae50fdbdbf25). The application embeds its own translations, including Simplified Chinese. The Qt translations package supplies the text for standard controls such as the Cancel button. LibreMerge honors English when it comes before other supported languages in your system preferences.

On FreeBSD and OpenBSD, LibreMerge writes the menu definitions for your file manager and application launcher under `$XDG_DATA_HOME`, which defaults to `~/.local/share`. Since version 1.8.0 the packages have supplied a launcher and left the file manager menus to LibreMerge. When you update a source installation under `/usr/local`, CMake removes `/usr/local/share/kio/servicemenus/libremerge.desktop` only if the file matches the original 1.7.0 copy. If you edited that file, you may see both the old and new commands.

We build one package for each major FreeBSD release. For 1.10.0, the [FreeBSD release tests](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52120342177) built both packages with Qt 6.11.3_1 from Quarterly. The [FreeBSD 15.2 tests](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52121982622) installed the same FreeBSD 15 package on Quarterly and Latest. Each fresh installation and upgrade uses a separate virtual machine. The tests compare the installed versions of Qt, Poco and ICU with the selected repository, then run LibreMerge. This catches cases where FreeBSD can install a package but the program needs a newer Qt to start.

The OpenBSD port uses the 8.0 release ports tree and builds its own copies of Poco Foundation and SQLite Lemon. The [OpenBSD port guide](packaging/openbsd/README.md) covers offline builds and packaging. The [component notices](docs/VENDORED.md) identify bundled sources and licenses. The [repository guide](BETTER_AGENTS.md) maps the source tree and records the BSD adaptations, build rules, and release procedure.

For each release, we start two GitHub Actions workflows manually. The [FreeBSD workflow](.github/workflows/freebsd.yml) and [OpenBSD workflow](.github/workflows/openbsd.yml) build from source, exercise the installed application under X11, check the saved merge and backup against the original fixtures, and test fresh package installations and upgrades. The checks also verify the menu files and launcher commands LibreMerge creates. They do not operate Dolphin, Nemo, or Nautilus directly. The [OpenBSD release tests](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52120340539) also rebuild an existing source checkout. Both systems run Auto Merge with two independent edits and one conflict. The test compares the result with the expected text and checks that all three input files are unchanged.

<a id="original-libremerge-readme"></a>

Everything below the horizontal rule is the [upstream LibreMerge](https://github.com/iagodpassos/libremerge) README, reproduced verbatim from the revision used by this fork. Its download and installation instructions describe the upstream macOS and Linux releases.

<br><br>

---

<p align="center">
  <img src="packaging/linux/icons/libremerge-256.png" width="128" alt="LibreMerge's icon">
</p>

<h1 align="center">LibreMerge</h1>

<p align="center">
  <b>WinMerge, beyond Windows.</b><br>
  A free and open source tool for macOS and Linux that compares and merges
  files, folders, images and tables, with WinMerge's own comparison engine
  and the layout its users already know.
</p>

<p align="center">
  <a href="https://github.com/iagodpassos/libremerge/actions/workflows/ci.yml"><img
    alt="CI" src="https://github.com/iagodpassos/libremerge/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/iagodpassos/libremerge/releases/latest"><img
    alt="Latest release" src="https://img.shields.io/github/v/release/iagodpassos/libremerge"></a>
  <img alt="macOS 14.4 or later, Linux, FreeBSD and OpenBSD"
    src="https://img.shields.io/badge/platform-macOS%2014.4%2B%20%7C%20Linux%20%7C%20BSD-lightgrey">
  <a href="LICENSE"><img alt="License: GPL v3 or later"
    src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue"></a>
  <a href="https://github.com/iagodpassos/libremerge/stargazers"><img alt="GitHub stars"
    src="https://img.shields.io/github/stars/iagodpassos/libremerge?style=flat"></a>
</p>

<p align="center">
  <a href="https://github.com/iagodpassos/libremerge/releases/latest"><img
    alt="Download for macOS"
    src="https://img.shields.io/badge/Download-macOS-1f1f22?style=for-the-badge&logo=apple&logoColor=white"></a>
  <a href="#linux"><img alt="Get it for Linux"
    src="https://img.shields.io/badge/Get%20it-Linux-1f1f22?style=for-the-badge&logo=linux&logoColor=white"></a>
  <a href="#macos"><img alt="Install with Homebrew"
    src="https://img.shields.io/badge/brew%20install-libremerge-1f1f22?style=for-the-badge&logo=homebrew&logoColor=white"></a>
</p>

![A file comparison in LibreMerge, over a folder comparison](docs/images/readme-hero.png)

## What it does

LibreMerge reuses the battle-tested comparison engine of
[WinMerge](https://winmerge.org/) and rebuilds its interface with Qt 6,
since the original is written in MFC and cannot leave Windows. If you know
WinMerge, you already know LibreMerge: the layout, the colors, the menus and
the shortcuts are meant to be the same.

- **Files, two or three at a time**: side by side, every change highlighted
  down to the character, copied from one side to the other with a click.
  Type in the panes and the comparison follows.
- **Folders and archives**: a tree or a flat list, scanned in the
  background, with WinMerge's seven compare methods, its filters, and copy
  and delete between the sides. Zip, 7z and tar archives open as folders.
- **Images, tables and binaries**: WinMerge's image engine (overlays, blink,
  the pages of GIF, TIFF, SVG and PDF), CSV and TSV files compared cell by
  cell as grids, and a hex view with the editor WinMerge embeds.
- **Three-way merges for git**: conflicts open with the merged result in the
  middle pane, as `git mergetool` and `git difftool`.
- **WinMerge's engine, not a lookalike**: GNU diffutils and git's xdiff
  (Myers, minimal, patience and histogram), moved blocks, line and
  substitution filters, and differences in whitespace, case, blank lines,
  line endings or comments left out on request.
- **Syntax highlighting** for 48 languages with WinMerge's own parsers, and
  23 more through Tree-sitter; WinMerge's color schemes, for light and dark.
- **Patches**: diff's normal, context or unified output, or WinMerge's HTML,
  from the open comparisons or the files picked in a folder comparison.
- **Reports** as WinMerge writes them: of a folder comparison, a comma- or
  tab-separated list, HTML in the list's colors and icons (with a page for
  each file that differs, if asked) or its XML; of the open file
  comparisons, one HTML page with their texts, tables and images side by
  side.
- **At home with WinMerge's files**: its command line, its `.WinMerge`
  projects, its options exported and imported in its format, and a Finder,
  Dolphin, Nemo or Nautilus menu like its shell extension.

The interface follows the system language and supports English, Spanish,
Catalan, French, German, Brazilian Portuguese and Simplified Chinese.
The full list, menu by menu, is in
[docs/features.md](docs/features.md).

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/images/readme-merge.png"
      alt="A three-way merge of YAML files"><br>
      <sub>A three-way merge: what each side changed from the base, and the
      conflicts between them.</sub></td>
    <td width="50%"><img src="docs/images/readme-folder.png"
      alt="A folder comparison as a tree"><br>
      <sub>Two versions of a project, folder by folder, with sizes and
      dates.</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/readme-image.png"
      alt="Two versions of a chart compared as images"><br>
      <sub>Images compared by their pixels, SVG and PDF included.</sub></td>
    <td><img src="docs/images/readme-table.png"
      alt="Two CSV files compared as tables"><br>
      <sub>CSV and TSV files as tables, cell by cell.</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/readme-dark.png"
      alt="A C++ comparison in the dark theme"><br>
      <sub>The dark theme, following the system or picked in the
      Options.</sub></td>
    <td><img src="docs/screenshots/linux-debian.png"
      alt="LibreMerge on Debian, with GNOME"><br>
      <sub>The same LibreMerge on Linux (Debian, with GNOME).</sub></td>
  </tr>
</table>

## Install

### macOS

macOS 14.4 (Sonoma) or later, on Apple silicon or Intel. macOS 12 and 13
stay with [LibreMerge 0.9.9](https://github.com/iagodpassos/libremerge/releases/tag/v0.9.9),
the last release that runs on them.

- **Homebrew**: `brew install --cask iagodpassos/tap/libremerge`. Recent
  Homebrew asks you to trust third-party taps first:
  `brew trust iagodpassos/tap`.
- **Download** the disk image for your Mac from the
  [latest release](https://github.com/iagodpassos/libremerge/releases/latest).
  Choose `LibreMerge-<version>-arm64.dmg` for Apple silicon or
  `LibreMerge-<version>-x86_64.dmg` for Intel. The universal
  `LibreMerge-<version>.dmg`, when offered, works on both.
  Open the image and drag LibreMerge to Applications. The release builds
  are signed with a Developer ID and notarized by Apple.

LibreMerge adds itself to the Finder's context menu, as WinMerge does to
Explorer's, and *Options > Shell Integration* picks the simple menu or the
advanced one (*Select Left*, *Compare*, *Compare As*...). It turns the menu
on the first time it runs from Applications; the page's *Unregister* button,
or *System Settings > General > Login Items & Extensions*, turns it off.

### Linux

- **AppImage**, for any distribution on x86_64 or arm64 with glibc 2.35 or
  later (Debian 12, Ubuntu 22.04, Mint 21, Fedora 36, Arch and newer):
  download the one for your architecture from the
  [latest release](https://github.com/iagodpassos/libremerge/releases/latest),
  then `chmod +x LibreMerge-*.AppImage` and run it. Qt, ICU and POCO come
  inside. Run it once with `--install-desktop-integration` to add it to the
  applications menu and the file managers' context menu
  (`--remove-desktop-integration` takes them out again).
- **Homebrew on Linux**: `brew install --cask iagodpassos/tap/libremerge`
  installs the AppImage into `~/Applications`, with the menus and a
  `libremerge` command on your PATH.
- **Arch Linux**: `packaging/aur/PKGBUILD` builds and installs the latest
  release with `makepkg -si`, and `packaging/aur-git/PKGBUILD` the `main`
  branch, as `libremerge-git`.
- **Flatpak**: [`packaging/flatpak`](packaging/flatpak) has a manifest on
  the KDE runtime, and its README says how to build it. LibreMerge is not on
  Flathub yet.

The context menu of Dolphin, Nemo and Nautilus follows *Options > Shell
Integration*, as on the Mac. Nautilus needs its Python extensions
(`python3-nautilus` on Debian and Ubuntu, `nautilus-python` on Fedora,
`python-nautilus` on Arch). Native `.deb` packages come back if there is
demand: open an issue if you need them.

### FreeBSD and OpenBSD

Ports with binary packages and build instructions are maintained
downstream, in step with each release, at
[libremerge-bsd](https://github.com/AlfredoLlaquet/libremerge-bsd).

### From source

A C++17 compiler, CMake 3.24 or later, Ninja, Qt 6.4 or newer, POCO, ICU,
Boost (headers), libarchive, re2c and lemon. On macOS:
`brew install cmake ninja qt poco icu4c boost googletest re2c lemon libarchive`;
on Debian and Ubuntu, the packages are listed in
[`.github/workflows`](.github/workflows).

```sh
cmake -S . -B build -G Ninja  # -DLM_BUILD_TESTS=OFF leaves the tests out
cmake --build build
ctest --test-dir build        # the engine's test suite
./build/app/libremerge        # on macOS: open build/app/LibreMerge.app
```

The first configure downloads the sources of the Tree-sitter grammars
WinMerge uses, about 12 MB (`-DLM_TREE_SITTER_GRAMMARS=OFF` builds without
them).

On macOS, run `packaging/build_deps.sh` to prepare the universal toolchain.
Then `packaging/make_dmg.sh` builds once and packages separate Apple silicon
and Intel images. Use `--universal` for a single image that runs on both, or
`--native` for just the current architecture with the Homebrew toolchain.

## Use with git

Conflicts open in the familiar three panes, with the merged result in the
middle one.

```sh
git config --global merge.tool libremerge
git config --global mergetool.libremerge.cmd \
  '/Applications/LibreMerge.app/Contents/MacOS/LibreMerge "$LOCAL" "$MERGED" "$REMOTE"'

git config --global diff.tool libremerge
git config --global difftool.libremerge.cmd \
  '/Applications/LibreMerge.app/Contents/MacOS/LibreMerge "$LOCAL" "$REMOTE"'
```

On Linux, the same with `libremerge` (or the AppImage's path) in place of
the bundle's. Then run `git mergetool` after a conflict, resolve it in the
middle pane, save and close the window.

WinMerge's switches work here too: `-e -u -wl -wr -fm -dl Local -dm Merged
-dr Remote` in front of the paths makes Esc close the window, keeps the
files out of the recent comparisons, opens the outer panes read-only with
the focus on the middle one, and names the three panes. LibreMerge saves a
`.bak` copy next to the file, as WinMerge does (*Options > Backup Files*
turns it off), and `git mergetool` keeps a `.orig` file unless
`mergetool.keepBackup` is `false`.

## Command line

LibreMerge reads WinMerge's command line, with `-` in front of each switch
(`/` starts a path on macOS and Linux); `libremerge --help` lists them.

```sh
libremerge left.txt right.txt                  # two files
libremerge base.txt mine.txt theirs.txt        # three
libremerge -r old/ new/                        # two folders, with their subfolders
libremerge -e -u -wl -dl "Base" -dr "Mine" base.txt mine.txt
libremerge -noninteractive -enableexitcode -noprefs old/ new/ && echo same
```

<details>
<summary><b>The switches that work today</b></summary>

The descriptions (`-dl`, `-dm`, `-dr`), read-only sides (`-wl`, `-wm`,
`-wr`), the focus (`-fl`, `-fm`, `-fr`), `-e`, `-x` and `-xq`, `-u`, the
auto-merge of three files (`-al`, `-am`, `-ar`), the window type (`-t`), the
compare method (`-m`), the subfolders (`-r`, `-r-`),
the file filter (`-f`), the display filter (`-displayfilter`, `-fd`), the
line and character to go to (`-l`, `-c`),
`-fileext`, the codepage (`-cp`), the table switches, the compare options
(`-ignorews` and the like, and any option of the Options by WinMerge's name
with `-cfg`), the output file (`-o`), the comparison's report (`-or`: of
a folder comparison, in the style last picked in Tools > Generate Report; of
a file comparison, its HTML page), `-noprefs`,
`-inifile`, `-self-compare`, `-new`, `-minimize`, `-maximize`,
`-show-dialog`, `-show-compare-as-menu` (the window the paths compare in,
picked from a menu) and `-set-usertasks-to-jumplist` (the tasks of
*Options > Shell Integration*).

For scripts, `-noninteractive` answers every message box with Cancel (its
text goes to the terminal) and closes once the comparison is done, without
a window where Qt's offscreen platform is there, and `-enableexitcode` makes
the exit code 0 for identical files or folders, 1 for different ones and 2
on an error.

`-al`, `-am` and `-ar` merge into their pane what only one of the other two
changed, as *Merge > Auto Merge* does, and leave the conflicts for you;
with `-noninteractive -o merged.txt` the merged pane is written there.

Not yet: plugins (`-unpacker`, `-prediffer`, `-aligner`) and
`-clipboard-compare`; LibreMerge says so on the terminal when it meets them. Windows' own
switches for a single instance (`-s`, `-sw`, `-g`) are taken and have no
effect: each run is a separate LibreMerge, which a caller waits for anyway.
</details>

## FAQ

<details>
<summary><b>Is it free?</b></summary>

Yes, and open source, under the GNU GPL v3 or later: every feature, for
everyone, with no account. If it saves you time, you can
[support it](#support).
</details>

<details>
<summary><b>Does it send anything anywhere?</b></summary>

No. LibreMerge makes no network connections of its own: no telemetry, no
analytics, no crash reporter and no update checks. Your files and settings
stay on your computer. See the [privacy policy](PRIVACY.md).
</details>

<details>
<summary><b>How close is it to WinMerge?</b></summary>

The comparisons come from WinMerge's own engine, checked against its test
suite, and the windows, menus, options and shortcuts follow WinMerge's.
*Merge > Auto Merge* works as WinMerge's does with its merge result pane
turned off: the pane you are in takes the changes. Missing for now: plugins
and the merge result pane.
</details>

<details>
<summary><b>Can I bring my WinMerge settings and projects?</b></summary>

Yes. *File > Open Project* opens WinMerge's `.WinMerge` project files, and
*Options > Export* and *Import* read and write the options in WinMerge's
format, so the ones both have carry over.
</details>

<details>
<summary><b>Do PDF files compare on Linux?</b></summary>

With the distribution's Qt PDF image plugin installed:
`qt6-image-formats-plugin-pdf` on Debian, Ubuntu and their derivatives,
`qt6-webengine` on Arch. The AppImage cannot load Fedora's or openSUSE's,
which those distributions tie to their own Qt, nor the plugin of a Qt newer
than its own; built from source against the distribution's Qt, LibreMerge
takes its plugin there too.
</details>

<details>
<summary><b>Copy to Left and Advance does nothing on GNOME</b></summary>

GNOME keeps Ctrl+Alt+Left and Ctrl+Alt+Right for switching workspaces, so
they never reach LibreMerge; the toolbar buttons and the Merge menu still
work. These commands leave the workspace switch on GNOME's other keys
(Super+Page Up/Down and Super+Alt+Left/Right):

```sh
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-left "['<Super>Page_Up', '<Super><Alt>Left']"
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-right "['<Super>Page_Down', '<Super><Alt>Right']"
```
</details>

<details>
<summary><b>Windows?</b></summary>

On Windows, use [WinMerge](https://winmerge.org/) itself.
</details>

## Support

If LibreMerge saves you time, you can
[buy me a coffee](https://buymeacoffee.com/iagodpassos), or give the
repository a star.

<details>
<summary><b>Donate in crypto</b></summary>

**Bitcoin (BTC)**
```
bc1q6zqluhqta4lud8vmzepdfxyp87ags3yf6htfau
```

**Solana (SOL)**
```
FR2ncB2yHZQ1pB6KmwjWu7hsuM2hNY2xqCQC8GQjUAuP
```

**Ethereum (ETH)**
```
0xF82f53D4D38471b44A00D1e55e61325A1b268D48
```

**Monero (XMR)**
```
47JW4qR9z8RCSLBLqYiRN6hDg4QwZs1ad9XdzsziVWXD4fKyeUhCw6xdSQZ9Tp41dPbcfGGoCNuH2FaUyPGVsVJNQVBHDAb
```
</details>

## AI-assisted development

This port was built with the assistance of **Claude Fable 5**, an AI model
by [Anthropic](https://www.anthropic.com): the engine's portability layer,
the Qt interface and the release tooling came out of AI-assisted
pair-programming sessions. Everything that ships is validated against
WinMerge's own engine test suite and an application selftest suite, on
macOS and Linux CI.

## Relationship to WinMerge, license

LibreMerge is an independent port based on the comparison engine of
[WinMerge](https://winmerge.org/), © Dean P. Grimm / Thingamahoochie
Software and the WinMerge contributors, licensed GPL-2.0-or-later. Vendored
engine sources keep their original headers; the port layer and the Qt
application are new code. [docs/VENDORED.md](docs/VENDORED.md) has the
exact provenance and the policy for local changes.

LibreMerge as a whole is distributed under the **GNU GPL v3.0 or later**
([LICENSE](LICENSE)).

**LibreMerge is not affiliated with or endorsed by the WinMerge project.**
The name and the icon are original to this project.

## Roadmap and contributing

Next: Linux packages (the AUR first),
and, if it proves itself, offering the portable engine fixes back to
WinMerge ([WinMerge/winmerge#141](https://github.com/WinMerge/winmerge/issues/141)
tracks the idea of a cross-platform interface).

Issues and pull requests are welcome. Everyone who helps is credited in
[CONTRIBUTORS.md](CONTRIBUTORS.md), which the About box shows too.
