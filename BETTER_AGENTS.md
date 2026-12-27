In this file, the agents must maintain the change history, record the decisions made, keep an up-to-date map of all repository files explaining their purpose, explain the directives to be followed, and document how new decisions translate into new or updated directives and files. This documentation file can grow as much as convenience requires. At the same time, information about old decisions, functionalities, or actions that are no longer applicable and whose interest has become only historic may be erased.


# LibreMerge for FreeBSD and OpenBSD — Project Purpose and Working Rules

> [!IMPORTANT]
> **Never send any request upstream.** Treat LibreMerge, WinMerge, and every other upstream project as read-only. Never push changes upstream, open a pull request or issue there, ask for a feature, review, or support, or contact upstream maintainers by comment, discussion, email, or private message. This rule covers everyone acting on behalf of this project, including automated workflows. Reading documentation and fetching upstream source and tags are part of normal maintenance.
>
> Keep fixes and proposals in `AlfredoLlaquet/libremerge-bsd`. Before opening an issue or pull request, check the destination on GitHub. For a pull request, the **base repository** must be this fork.

[Purpose](#purpose-and-name) · [BSD change markers](#marking-freebsdopenbsd-code-changes) · [Release and validation](#following-libremerge-releases) · [README rules](#keeping-the-readme-in-sync) · [Packages](#licensing-and-bsd-packages) · [Working with Alfredo](#working-with-alfredo) · [History](#downstream-change-history) · [Decisions and files](#how-decisions-change-the-repository) · [File map](#repository-file-map)

## Purpose and name

Use the following repository description verbatim.

> Independently maintained ports for FreeBSD and OpenBSD of LibreMerge

Keep the application name **LibreMerge**. The goal is to make the existing Qt 6 file and folder comparison and merge application build and run natively on FreeBSD and OpenBSD. Its immediate upstream is `iagodpassos/libremerge`, which uses WinMerge’s comparison engine. Keep BSD changes focused so the interface and comparison behavior stay familiar and future releases are easy to merge. [Upstream LibreMerge](https://github.com/iagodpassos/libremerge)

Since November 26, 2026, the same fork also targets OpenBSD. Keep both platforms together on the working branch. Preserve existing FreeBSD source, binary, and upgrade coverage when extending OpenBSD support. The initial OpenBSD target is 8.0 amd64, with both installation from source and a binary produced by OpenBSD’s ports framework.

Created and directed by **Alfredo Llaquet-Alsina**. Implemented by **ChatGPT**.

## Marking FreeBSD/OpenBSD code changes

Use one pair of `LM4BSD` markers around each logical block changed for FreeBSD, OpenBSD, or both. Keep the marker words the same in every language and use the file’s own comment syntax. Add a short reason to the opening marker when it helps explain the change. Preserve the native formats of machine-readable manifests, checksums, and packing lists. Keep unmodified third-party sources as distributed.

For a replacement, start with `LM4BSD BEGIN` and preserve the complete upstream block immediately below it as comments, retaining its line breaks and indentation. Put `LM4BSD REPLACEMENT` on its own comment line, followed by the active replacement block and then `LM4BSD END`. This C++ example shows the five parts together.

```cpp
// LM4BSD BEGIN — Honor the configured temporary directory.
// const QString directory = QStringLiteral("/tmp");
// return QDir(directory).filePath(fileName);
// LM4BSD REPLACEMENT
const QString directory = QDir::tempPath();
return QDir(directory).filePath(fileName);
// LM4BSD END
```

For entirely new code, put the active block directly between `LM4BSD BEGIN ADDITION` and `LM4BSD END`. A CMake addition uses the same markers with `#` comments.

```cmake
# LM4BSD BEGIN ADDITION
if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD" OR CMAKE_SYSTEM_NAME STREQUAL "OpenBSD")
    message(STATUS "Building LibreMerge for ${CMAKE_SYSTEM_NAME}")
endif()
# LM4BSD END
```

The commented original must match the upstream revision currently used by this fork. When a later upstream version changes that block, refresh the commented copy and review the active replacement for each affected BSD system as part of the same update.

## Following LibreMerge releases

### Release procedure

Keep changes on the long-lived working branch until the implementation is verified. For a release, build the packages on GitHub, verify them, publish the tested commit and its assets as an immutable release, then update the public download links on the working branch. Only when Alfredo authorizes promotion, confirm that `main` is an ancestor of the working branch and fast-forward `main` without forcing the change. Verify both branch tips, the tag and any intervening documentation changes. Keep the working branch.

1. Use `origin` for this fork and `upstream` for `iagodpassos/libremerge`. For each new stable LibreMerge release, fetch its tag and merge it into the fork. Resolve conflicts here and review which BSD patches are still needed.
2. Before publishing, build and test the merged version in native FreeBSD and OpenBSD virtual machines. Run the CTest suite and application self-tests. Verify that the Qt application launches, compares files and folders, and saves a merge result and its backup. Fix regressions in this fork.
3. Identify the upstream revision and tested commit in each downstream release. Record the FreeBSD and OpenBSD versions, architectures, installation and upgrade results, and any gaps. Publish the complete corresponding source archives alongside the packages.

Before starting an unattended job, commit and push the changes with a short note here identifying the candidate, completed work, unresolved problems, tests still needed, and next steps. Add the run links as soon as GitHub assigns them. Check the jobs periodically. Resolve an uncertain branch update by reading the remote branch before retrying.

Start **FreeBSD** and **OpenBSD** manually under **Actions** on the same working branch commit for a release. These workflows produce the packages and their corresponding sources. GitHub must report success for both before publication. Keep the inherited **CI** workflow disabled. No workflow should start on a push, tag or pull request. Never run release jobs just to change a guide.

For changes outside a release that affect code, dependencies, tests, installation or packaging, use the FreeBSD and OpenBSD QEMU desktops from Alfredo’s agenttools catalog. Use a disposable disk for each system. Transfer a Git archive of the candidate and the verified dependencies, install the prerequisites listed in the README and run its source build commands in the guest. From the checkout, run `ctest --test-dir build --output-on-failure --no-tests=error` and `sh packaging/run_selftests.sh /usr/local/bin/libremerge` as the desktop account. Repeat in UTC and Europe/Madrid. Compare two short text files, save a merge, and check its backup. For a package change, repeat the installation and upgrade in separate clean guests. Record the guest version, commit, test results and any missing dependencies. Reserve GitHub machines for releases and for Windows or macOS work.

### Engineering priorities

Use one AI fellow unless Alfredo directs otherwise. Keep the code easy for the next fellow to navigate. Prioritize speed, reliability, and robustness. Prefer a better solution to preserving an old design. Trace changes through the application, tests, packages, and documentation. Test existing behavior as well as additions. Keep related behavior consistent, favor small cohesive components, and avoid duplicated work.

Collect decisions before starting a long operation. Show progress and the effect of each action. Let people pause, resume, or cancel where applicable. Report recoverable errors as they occur, continue safe work, and summarize problems afterward. Preserve critical data and recover as much useful work as possible. Cache expensive results when safe. Write in plain American English, including messages, comments and commit descriptions. Explain who does what and why. Review installation instructions from the reader’s perspective before publication.

### Desktop menus on both BSD systems

Use the per-user desktop menus in `app/ShellIntegration.cpp` and `app/ShellMenus.cpp`. Keep the Linux AppImage installation command and the macOS Finder extension specific to their platforms. The BSD packages provide the application launcher. On first interactive use, LibreMerge writes menu definitions in the account’s data directory. Keep the old system-wide Dolphin command out of the OpenBSD packing list. On a source upgrade, CMake removes that command only if the file still matches the original. Check the installed program’s first launch, both launcher actions and the generated files for Dolphin, Nemo and Nautilus. These tests do not exercise clicks in the actual file managers.

### Native FreeBSD validation

Use `.github/workflows/freebsd.yml` for a FreeBSD release. After each upstream merge verify that `.github/workflows/ci.yml` still requires a manual start and remains disabled in GitHub’s settings.

The initial FreeBSD changes date from November 23, 2026. The fork starts at upstream commit `7ae6fb9e3e306729675745f4fc7add809c57fda7`, 15 commits after `v1.5.0`. Its initial validation target was FreeBSD 15.1-RELEASE on amd64. The fork’s FreeBSD workflow builds with base Clang and `/usr/bin/make` as a regular user, installs into `/usr/local` as root, and exercises the installed program as the regular user.

Keep coverage for the following FreeBSD behaviors when integrating upstream changes.

- The engine locates its executable through `KERN_PROC_PATHNAME`, including when procfs is unmounted.
- Folder operations can use the desktop Trash on a fresh account. An overwritten file must remain recoverable with its original contents.
- Filters interpret local dates using the time zone and daylight-saving offset for the date being compared. Preserve coverage for dates on both sides of a daylight-saving change.

Build the release candidate natively on FreeBSD 14.4 and 15.1 amd64. Use the oldest supported minor release selected for each major series as its binary build baseline. Run the complete CTest suite, the installed application’s self-tests, and the virtual X11 checks in both `UTC` and `Europe/Madrid`, with fresh XDG settings and data for each zone. The X11 checks open file and folder comparisons and verify a saved merge and its backup against the expected bytes.

Build each FreeBSD package once with **Quarterly**. The virtual machine image can default to Latest even on a release of FreeBSD. Before installing Qt, select the ports repository in the disposable guest and refresh its catalog. Check the installed Qt, Poco and ICU versions against that catalog. A newer Qt can run programs built with an older Qt 6, but the reverse can fail before the program starts. Never assume that a successful installation proves the program can load its libraries.

Test those same package bytes on **Quarterly and Latest**. Give each starting version and each fresh installation its own virtual machine. Set the starting versions in the FreeBSD workflow. Include the previous working package and every later package affected by a compatibility fix. Fetch each published package from its immutable release and check its checksum. Record whether the old command starts. An older package that fails the Qt version check must still be replaceable with an ordinary installation. Verify the new package revision with `pkg query`, check the saved preference and Qt version across the upgrade, and run `--version`, `--help` and the desktop tests on the installed program.

In separate fresh VMs, install the actual candidate with `pkg install ./filename.pkg`, verify its version and contents, and test a real upgrade from the previous revision. Exercise the 14 package on both 14.4 and 14.5, and the 15 package on 15.1 and 15.2. Record the actual kernel and userland patch levels. When coverage changes, update both the workflow and the README’s tested and expected compatibility. Keep a successful source build distinct from a verified binary installation.

### Native OpenBSD validation

Build and install the documented source checkout with base Clang as a regular user, elevating privileges for installation. Use the OpenBSD release’s ports tree to build the binary package from the matching complete source archive. Keep all pinned sources and license notices needed for an offline rebuild in that archive. The overlay and build instructions are in [packaging/openbsd](packaging/openbsd/README.md).

Install the resulting `.tgz` in a separate VM created from official OpenBSD media on an empty disk with the base and X sets. Use the normal OpenBSD mirrors for runtime dependencies. Test a fresh installation and an upgrade from the previous available package, verifying its installed version before and after the upgrade. Verify the source-update commands from an existing checkout. Cover file and folder comparison, a saved merge and its backup, application self-tests, and the source build’s CTest suite. Record the release, architecture, tested commit, and workflow results.

#### GLib critical warnings on OpenBSD

**Investigated December 21, 2026. Cause provisionally identified.**

During the validation of `v1.9.0-bsd.2`, LibreMerge repeatedly produced the following diagnostic on OpenBSD 8.0 amd64.

```text
GLib-CRITICAL: g_main_context_pop_thread_default: assertion 'stack != NULL' failed
```

##### Observations

| Test environment | Warnings recorded |
| --- | ---: |
| [OpenBSD source installation and upgrade](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50691125338/job/156421560306) | 100 |
| [OpenBSD package installation and upgrade](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50691125338/job/156431018528) | 102 |
| [FreeBSD builds, installations, and upgrades](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50691127051) | 0 |

The OpenBSD warnings followed an exceptionally consistent pattern.

- They occurred even when executing `libremerge --version` and `libremerge --help`.
- Each complete sequence of installed application checks produced exactly 25 visible warnings, across eight repetitions. The two separate `--version` checks accounted for the other two warnings.
- All warnings belonging to the same process occurred within seven milliseconds of one another.
- Their timing strongly suggests that they occur during cleanup as LibreMerge terminates. The logs do not explicitly record when shutdown begins.
- The previous OpenBSD release produced the same diagnostic.

All automated tests passed. File comparisons, folder comparisons, reports, saved merges, and backups produced the expected results.

Alfredo Llaquet-Alsina personally tested LibreMerge 1.9.0 on an OpenBSD 8.0 virtual machine and confirmed that the graphical interface worked normally. No visible malfunction was observed.

The recorded warning counts are lower bounds because [the application test script](packaging/run_selftests.sh) suppresses diagnostic output from successful individual tests.

##### Probable cause

The leading hypothesis concerns the interaction between Qt, GLib, and OpenBSD's handling of thread termination.

Qt uses GLib to manage events. When Qt destroys its GLib event dispatcher, it calls `g_main_context_pop_thread_default()`, the precise function producing the warning.

FreeBSD and OpenBSD implement the cleanup of thread-specific information differently.

- **FreeBSD** processes cleanup functions in ascending order of their assigned key numbers.
- **OpenBSD** processes the most recently created thread-specific storage entries first.

Neither operating system guarantees applications a particular cleanup order.

The suspected sequence on OpenBSD is that GLib releases a thread's event-handling information before Qt requests its removal. GLib then reports that the expected information no longer exists.

The relevant Qt source file, `qeventdispatcher_glib.cpp`, is byte-for-byte identical in Qt 6.11.2, used by OpenBSD, and Qt 6.11.3, used by FreeBSD Quarterly.

The evidence strongly suggests a compatibility problem between Qt and OpenBSD's thread cleanup behavior. If this hypothesis is correct, the defect lies outside LibreMerge's implementation.

##### References

- [OpenBSD thread-specific storage implementation](https://github.com/openbsd/src/blob/master/lib/libc/thread/rthread_tls.c)
- [FreeBSD thread-specific storage implementation](https://github.com/freebsd/freebsd-src/blob/releng/15.1/lib/libthr/thread/thr_spec.c)
- [Qt 6.11.2 event dispatcher](https://github.com/qt/qtbase/blob/v6.11.2/src/corelib/kernel/qeventdispatcher_glib.cpp)
- [Qt 6.11.2 thread implementation](https://github.com/qt/qtbase/blob/v6.11.2/src/corelib/thread/qthread_unix.cpp)
- [GLib 2.88.3 event-handling implementation](https://github.com/GNOME/glib/blob/2.88.3/glib/gmain.c)

##### Guidance for future investigations

To confirm the hypothesis, examine the sequence of function calls with a debugger when GLib emits its first critical warning. A minimal Qt application containing no LibreMerge code could also help establish whether the defect can be reproduced independently.

Preserve these observations so future agents can distinguish this known diagnostic from newly introduced problems. Do not suppress the warnings or modify LibreMerge to compensate for the suspected defect without establishing its cause.

### Keeping the README in sync

Maintain the BSD notice at the top of `README.md`. Place the programming credit from “Purpose and name” immediately after the main title. Follow it with the introduction to LibreMerge and its independently maintained FreeBSD and OpenBSD ports. Keep installation and usage instructions above technical details and the upstream project link in the explanation of the divider. Keep downstream README edits in the notice. Preserve the visible space before the first horizontal rule (`---`) and the blank line after it.

Write the notice for people installing, updating, and using LibreMerge. Link directly to the published packages and checksums under `AlfredoLlaquet/libremerge-bsd`. Use the default branch for a new clone and the current tracking branch for source updates (`git pull --ff-only`). Keep links to temporary test downloads in project reports. Keep historical test results in their release notes.

In **Install from a FreeBSD package**, give the download link and matching install command for each supported FreeBSD major version and architecture. Follow it with **Verify the FreeBSD package**. Keep its direct `SHA256SUMS` link on the same release tag as the package links. In **Update from the FreeBSD package**, direct readers to both the download table above and the fork’s releases page.

Keep source installation and source update instructions in step with the commands verified in the VM, including dependencies, cloning this fork, building as a regular user, and installing with root privileges. On FreeBSD, run `make install` from the build directory. Specify the starting directory for rebuilding an existing clone. Give automated testing its own optional section after the installation and update instructions. Explain what CTest checks, where to run it, how to see failure output, and where to find the full test log.

On OpenBSD, use `cmake --install build` as root from the top of the checkout. Put **Update from an OpenBSD package** immediately after **Install from an OpenBSD package**, and **Update on OpenBSD from source** immediately after **Install on OpenBSD from source**. Document the ports-built filename, native `SHA256` check, local trusted download directory, and targeted `pkg_add -u libremerge` upgrade.

Place **Compatibility** last, after the optional tests and before Alfredo’s author paragraph. Follow the table of tested versions immediately with the expected compatibility for untested versions.

Use the repository directive’s verbatim `## About the Author` section immediately before `## Nerd Section`. End the Nerd Section with the explanation of the upstream README and divider.

Keep the linked Contents immediately after the introduction. Link to the original README once, at the divider. When integrating an upstream tag or commit, copy the complete `README.md` from that exact revision below the divider. Verify that the text after the divider and its blank line matches the upstream file byte for byte.

## Licensing and BSD packages

LibreMerge as a whole is licensed under **GNU GPL version 3 or later**. Preserve copyright and license notices, retain the notices for bundled components, and identify and date downstream modifications. When distributing a binary, make its complete corresponding source available, including the BSD patches and build scripts used for that release. [License](LICENSE) · [Bundled components and their licenses](docs/VENDORED.md)

Use the package name `libremerge`, a monotonically increasing FreeBSD package version (for example `1.5.0_4` for tag `v1.5.0-bsd.4`), and a distinct filename for each major ABI. Set the candidate version in `packaging/freebsd/release.conf` before testing. Update the public download links and corresponding README commands after publication. Test upgrades with the previously published binary for each ABI. On OpenBSD, use the release’s ports framework and bump the port’s `REVISION` when repackaging the same upstream version. Omit `REVISION` for the first package of a new upstream version. Point the OpenBSD upgrade test at the previous published tag, source commit, package name, and SHA-256 in `packaging/openbsd/ci/previous.conf`.

Take the two tested FreeBSD packages, the complete FreeBSD source archive and `SHA256SUMS` from the verified run’s `libremerge-FreeBSD-amd64` artifact. Take the tested OpenBSD package, its corresponding source archive and native `SHA256` from the matching `libremerge-OpenBSD-8.0-amd64` artifact for the same commit. The FreeBSD source includes the build scripts, BSD changes, license notices and grammar distfiles. For an offline FreeBSD grammar build from the unpacked source, pass `-DLM_TREE_SITTER_DOWNLOAD_DIR="$PWD/distfiles"` at configure time. The OpenBSD archive also supplies the sources used for its private Poco Foundation and SQLite Lemon builds.

For an authorized immutable release, check that release immutability is enabled, tag the tested commit, and create a draft release. Attach the three tested packages, both complete source archives, and both checksum files. Verify the draft assets against the tested downloads before publishing. Then check that the public README links download the same bytes, the tag resolves to the tested commit, and GitHub shows **Immutable**.

When only the FreeBSD package changes, reuse the published OpenBSD package, source archive and checksum file from the same upstream version. Recheck both platforms when the installed program tests change. Do not replace an unchanged OpenBSD version with a second build that has different checksums.

A ports maintainer can independently keep a recipe and checksum in the FreeBSD Ports Collection and fetch a tagged source archive from this fork. The FreeBSD Project decides on inclusion and can mirror the source archive and distribute binary packages.

For a future ports recipe, `engine/TreeSitterGrammars.cmake` lists the pinned grammar archives and their SHA-256 checksums. A port can fetch them as distfiles and pass their directory to CMake as `LM_TREE_SITTER_DOWNLOAD_DIR` to configure offline.

## Working with Alfredo

ChatGPT handles the engineering work Alfredo requests, including implementation, builds, testing, upstream release integration, documentation, packaging, and publication of authorized releases. Alfredo provides authorization when a step requires it, performs any additional testing he chooses, and uses the application.

When Alfredo asks a question, including a suggested change phrased as a question or a message beginning with **`Question:`**, answer it and wait for a separate instruction before making changes.

## Keeping this guide current

Update this file whenever a new project decision is made, an existing decision changes, or something relevant needs to be taken into account in future work. Make the update as part of the work it governs. Replace superseded guidance and distinguish settled decisions from open questions.

## Downstream change history

| Date | Decision or change | Repository record |
| --- | --- | --- |
| Nov 23, 2026 | Started the FreeBSD port from LibreMerge commit `7ae6fb9`. Established independent maintenance, upstream read-only access, downstream change markers, and a fork-specific notice above the upstream README. | [c5de96e](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/c5de96ea7b009370e20b37b9b928581f9f416a8f), [29cc27c](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/29cc27ca02d65280a115f2d6d14ca5ec6453a27b), [9cb3bc0](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/9cb3bc0d40ab4a4ba881d102b56784c20157f5c7) |
| Nov 23, 2026 | Added native build and install checks, executable discovery without procfs, desktop integration, and recoverable Trash operations. The first FreeBSD tag was `v1.5.0-freebsd.1`. Historical local-time handling in filters followed at `v1.5.0-freebsd.2`. | [23be906](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/23be906d6b7a019f13601bdd6e1c4aa5328ace6e), [7e58ee6](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/7e58ee656484b3804064114ae4c3e3aecdecb6b9), [2d1df6b](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/2d1df6b0f1b58ee0d2528c83e867ce065d8df656), [c57c89d](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/c57c89d758043b8fd10dccab8602295a1460c251), [28e7fbc](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/28e7fbc93ce18f24457ff63168b87ef69299b7ef) |
| Nov 24, 2026 | Added separate packages for the FreeBSD 14 and 15 ABIs, clean installation and upgrade tests, a settings-preservation check, and kernel and userland version reporting. The README gained download, checksum, and compatibility instructions. | [71dac33](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/71dac33e910ab319bb34c2aea2927e46a412ced8), [31ac1df](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/31ac1dfa2549998c25ff8586b1480b7bfd914e67), [6b4b06a](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/6b4b06aadd309e29b815911d643bf65e61ef2446), [392a226](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/392a22652b373767488465deb15a642b577a0b94) (`v1.5.0-freebsd.3`), [8bfd411](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/8bfd4117f6e42224d2f01721154ead670c9deda7) |
| Nov 26, 2026 | Added an OpenBSD 8.0 amd64 source build, an offline ports build, and installation tests on a clean system. Follow-up work covered privilege-separated ports builds, test catalogs, the release ABI, and bounds on moved-line detection. | [4d435d8](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/4d435d827337dc016105eca18d3ab9cd4812e903), [221eefc](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/221eefc9674d38c641d59d13b08476492bc81a31), [3ed8b9a](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/3ed8b9adaffd82a5145c8963ef5223cd179d6f2a), [806cc6e](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/806cc6e36b8756d977fb07392c6d8fc48742b35b) |
| Nov 26, 2026 | Adopted `LM4BSD` markers for both operating systems, updated project links for the renamed fork, and prepared `v1.5.0-bsd.4` with source and binary upgrade coverage. | [ef83620](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/ef836207f18f0f7bf55ff91bf83fc2ef70702db0), [83dcd04](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/83dcd0496d1f7ff36ec241781e31f94bccc44830), [4b78496](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/4b7849643e2272b834d6e91137c14a5baafb5b2d) |
| Nov 27, 2026 | Merged upstream LibreMerge 1.6.0 (`ba46080`). Tag `v1.6.0-bsd.1` uses FreeBSD package version `1.6.0_1` and OpenBSD package name `libremerge-1.6.0`. Both upgrade tests start from `v1.5.0-bsd.4`. | [ba46080](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/ba460801d54bc492b6230aa7eb060d11859bea60), [7124c3c](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/7124c3c8db3e92c230e99dcfd59ceb062c0d4c51) |
| Nov 30, 2026 | Both branches began at the same commit. The GitHub Repository Documentation directive moved the working rules into `BETTER_AGENTS.md`, added the history, decision record, and file map, and made `AGENTS.md` the one-line pointer. | Starting commit [7124c3c](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/7124c3c8db3e92c230e99dcfd59ceb062c0d4c51). The two root guides record this change. |
| Dec 4, 2026 | Updated the guide’s opening paragraph to match the current repository directive. The instructions for this documentation update used `[skip ci]` for the promotion commit. The update needed no new build or release. | Documentation changes including [1ae654f](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/1ae654f1e565ce48aeafb64af5ba38419e67f07b). |
| Dec 4, 2026 | Merged the 13 upstream commits through 1.7.0. Set the first BSD package versions to FreeBSD `1.7.0_1` and OpenBSD `1.7.0`. Pin upgrades to the published 1.6.0 binaries and the previous OpenBSD source commit. The new backup and settings round-trip self-tests run on both BSDs. Upstream already limits its distribution-specific PDF loader to Linux. | [Upstream 1.7.0](https://github.com/iagodpassos/libremerge/commit/f17bda7b680d61f1b114adb854b03957e4471cab), [previous BSD release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.6.0-bsd.1). |
| Dec 5, 2026 | Published immutable `v1.7.0-bsd.1` from tested commit `4ff596d`. Source, package installation, and upgrade checks passed on the two BSD systems. Verified all seven release assets, then updated the download instructions for promotion to `main`. | [Release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.7.0-bsd.1), [tested commit](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/4ff596db19d57d9c64e4fb7b4152e19a834760f2), [FreeBSD validation](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/47435163500), [OpenBSD validation](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/47435163399). |
| Dec 11, 2026 | Merged 11 upstream commits through 1.8.0, including the tar hard-link fix and the fix for ampersands in tab titles. Enabled per-user menus and launcher actions on both BSDs, replaced the old Dolphin installation checks and set the upgrade tests to use the published 1.7.0 packages. | [Upstream 1.8.0](https://github.com/iagodpassos/libremerge/commit/430ba4b17a1a8e96992572f12a82509ac5b0a8b0), [previous BSD release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.7.0-bsd.1). |
| Dec 12, 2026 | Moved the FreeBSD test installation ahead of the privileged installation so the build account can write CMake’s manifest. Restricted both workflows to branch pushes that include changes beyond the four guides, avoiding duplicate builds on release tags. | [FreeBSD build script](packaging/freebsd/build-packages.sh), [FreeBSD workflow](.github/workflows/freebsd.yml), [OpenBSD workflow](.github/workflows/openbsd.yml). |
| Dec 12, 2026 | The first [FreeBSD run](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/48893420518) found the installation manifest problem. The [first OpenBSD run](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/48893420302) was canceled once both replacements were running. Both corrected workflows passed. Each native source build passed 428 CTest checks and 112 application tests in both UTC and Europe/Madrid. Fresh installations and upgrades from the 1.7.0 packages passed on FreeBSD 14.4, 14.5, and 15.1 and OpenBSD 8.0 (amd64). The tests checked the generated menus without operating the file managers directly. | [Tested commit](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/da2640694baa5ef3904be24b5597196fa3466be5), [FreeBSD run 48894821270](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/48894821270), [OpenBSD run 48894821269](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/48894821269). |
| Dec 12, 2026 | Published immutable `v1.8.0-bsd.1` from `da26406`. Verified the three packages, the two source archives and both checksum files before and after publication. Updated the installation guides for the fast-forward to `main`. | [Release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.8.0-bsd.1), [BSD installation guide](README.md), [OpenBSD port guide](packaging/openbsd/README.md). |
| Dec 20, 2026 | Merged 21 upstream commits through 1.9.0. Kept desktop menus on both BSDs alongside the new sandbox test. Extended the portable shell tests to include Simplified Chinese and the English fallback. Added checks for file and folder reports written by the installed command. | [Upstream 1.9.0](https://github.com/iagodpassos/libremerge/commit/a5b24b1f92360e9635d488c91b54c0ea1d7e97bf), [application tests](packaging/run_selftests.sh), [installed program](packaging/freebsd/check-installed.sh). |
| Dec 20, 2026 | Set the first 1.9.0 packages to `1.9.0_1` on FreeBSD and `1.9.0` on OpenBSD. Upgrades start at 1.8.0, which no longer installed the old Dolphin action. Test removal of the stock 1.7.0 action and preservation of local edits separately. Start release builds manually. Run the OpenBSD source installation and port build in independent machines. Both must pass along with the clean installation. | [Previous release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.8.0-bsd.1), [FreeBSD](.github/workflows/freebsd.yml), [OpenBSD](.github/workflows/openbsd.yml). |
| Dec 20, 2026 | Both release workflows passed on amd64 at `f650581`. We tested the source builds in UTC and Europe/Madrid. Each pass completed all 428 CTest checks and 122 application test runs without a failure. The OpenBSD source update reused the 1.8.0 checkout and build directory. Fresh installations and upgrades from 1.8.0 passed on FreeBSD 14.4-RELEASE, 14.5-RELEASE, 15.1-RELEASE-p6, and OpenBSD 8.0. The tests checked saved merges, backups, reports, and per-user menu files without operating the file managers directly. | [Tested commit](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/f65058127acb42ca47aef78e2d44ad89b39ca0aa), [FreeBSD run 50681358240](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50681358240), [OpenBSD run 50681358210](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50681358210). |
| Dec 20, 2026 | Published immutable `v1.9.0-bsd.1` at the tested merge. Verified the three packages, both complete source archives, and both checksum files before and after publication. Updated both installation guides and this history for the fast-forward to `main`. | [Release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.9.0-bsd.1), [BSD installation guide](README.md), [OpenBSD port guide](packaging/openbsd/README.md). |
| Dec 20, 2026 | Prepared FreeBSD `1.9.0_2` after the first package required Qt 6.12 on machines with Qt 6.11. Build on Quarterly and test the same download on both branches. The 24 installations cover fresh systems and upgrades from `1.7.0_1`, `1.8.0_1` and `1.9.0_1`. | [FreeBSD workflow](.github/workflows/freebsd.yml), [repository selection](packaging/freebsd/ports-branch.sh), [package tests](packaging/freebsd/check-package.sh). |
| Dec 21, 2026 | Published immutable `v1.9.0-bsd.2` from `7831bf1`. All 24 FreeBSD installations passed. All 18 upgrades kept Qt and the saved appearance setting. On Quarterly, the tests reproduced the startup failure with `1.9.0_1` on all three systems and with `1.8.0_1` on FreeBSD 15.1. OpenBSD 8.0 passed the source, package, and upgrade checks. Its logs showed the same GLib warning about `g_main_context_pop_thread_default` as revision 1. Kept all three OpenBSD downloads unchanged. Verified all seven files before and after publication and updated both guides. | [Release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.9.0-bsd.2), [tested commit](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/7831bf1fb4130c3116298aa97b31f3090f748966), [FreeBSD tests](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50691127051), [OpenBSD tests](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/50691125338). |
| Dec 21, 2026 | Documented the GLib warnings on OpenBSD 8.0, Alfredo’s desktop test, and the hypothesis that Qt and GLib clean up thread-specific information in an unexpected order. | [GLib critical warnings on OpenBSD](#glib-critical-warnings-on-openbsd) |
| Dec 27, 2026 | Merged LibreMerge 1.10.0. Kept the BSD date filters, shell tests, menus and build settings. Added an installed application test for a three-way merge with two independent edits and a conflict. Added FreeBSD package `1.9.0_2` to the upgrade tests. OpenBSD upgrades use the original 1.9.0 package and its source commit. | [Upstream release](https://github.com/iagodpassos/libremerge/commit/6847f0f91e7b6d344fa206955785ae50fdbdbf25), [installed application checks](packaging/freebsd/check-installed.sh), [FreeBSD workflow](.github/workflows/freebsd.yml), [OpenBSD starting version](packaging/openbsd/ci/previous.conf). |
| Dec 27, 2026 | Added FreeBSD 15.2 to the installation tests for the package built on 15.1. Use version 1.6.1 of the FreeBSD virtual machine action on 15.2. Keep version 1.6.0 on the other systems. Both steps use the same test commands and package checks. | [FreeBSD release workflow](.github/workflows/freebsd.yml), [15.2 test run](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52121982622). |
| Dec 27, 2026 | All 40 FreeBSD installations passed on amd64. The 32 upgrades kept Qt and the appearance setting. On Quarterly, `1.9.0_1` failed to start on all four systems and `1.8.0_1` failed to start on 15.1 and 15.2. All six upgraded successfully. The package checksum in all ten 15.2 jobs matched the published FreeBSD 15 download. | [14.4, 14.5 and 15.1](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52120342177), [15.2](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52121982622). |
| Dec 27, 2026 | On OpenBSD 8.0 amd64, fresh installations and upgrades from 1.9.0 passed for both the package and the source build. The source update reused the existing build directory. The known GLib warning appeared 108 times in the source tests and 110 times in the package tests. All eight OpenBSD runs of the merge and backup checks passed. | [Source build and update](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52120340539/job/161163509934), [package installation and upgrade](https://github.com/AlfredoLlaquet/libremerge-bsd/actions/runs/52120340539/job/161171742662), [GLib investigation](#glib-critical-warnings-on-openbsd). |
| Dec 27, 2026 | Published immutable `v1.10.0-bsd.1` at `23085f0`. Verified the three packages, both complete source archives and both checksum files before publication. Downloaded all seven files again and compared them byte for byte with the tested copies. Updated the two installation guides. | [Release](https://github.com/AlfredoLlaquet/libremerge-bsd/releases/tag/v1.10.0-bsd.1), [tested commit](https://github.com/AlfredoLlaquet/libremerge-bsd/commit/23085f0682accd787c906b745c3705fb19b01d9c), [BSD installation guide](README.md), [OpenBSD port guide](packaging/openbsd/README.md). |

## How decisions change the repository

When a decision changes, record how it affects the software in the history and revise the affected working rule. Keep private discussions out of the repository, commit messages and release notes. Add or revise entries when files are created, moved, or given a new purpose. Remove entries when files leave the tree. The table connects established decisions with the files that implement them.

| Decision | Where the decision takes effect |
| --- | --- |
| Keep repository instructions in one maintained guide. | `AGENTS.md` contains exactly “Read, follow, and update BETTER_AGENTS.md. This applies to any modification to the repository.” The mandated opening paragraph is the first content of `BETTER_AGENTS.md`. History, directives, and the file map belong here. |
| Keep development and support in the fork. | Use the long-lived working branch and direct project links in `app/ProjectLinks.cpp` and the downstream notice in `README.md` to the fork. The working rules above govern contact with upstream and the scope of each request. |
| Keep BSD adaptations traceable to their upstream originals. | Use the marker formats above in affected sources and build scripts. Examples include `engine/ports/environment_posix.cpp` for executable discovery, `engine/Src/FilterEngine/FilterExpressionNodes.cpp` for local dates, `app/FileOps.cpp` for recoverable folder operations, and `engine/Src/MovedBlocks.cpp` for moved-line bounds. Record relevant provenance in `docs/VENDORED.md`. |
| Verify native behavior and packages separately. | `.github/workflows/freebsd.yml` drives native builds and clean package tests through `packaging/freebsd/`. `.github/workflows/openbsd.yml` uses `packaging/openbsd/ci/` and the clean VM installer. `packaging/run_selftests.sh` and `tests/selftest-languages.sh` cover the catalogs passed to the application checks. |
| Keep OpenBSD builds reproducible against the release ABI. | `packaging/openbsd/distfiles.list` pins dependencies, `OpenBSDDependencies.cmake` in that directory consumes them, and its `make-source.sh` bundles the build inputs. Review the Poco patch, notices, port recipe, packing list, and corresponding archive together when those inputs change. |
| Publish the tested binaries with their corresponding sources. | Set the version in `packaging/freebsd/release.conf` and the upgrade cases in `.github/workflows/freebsd.yml`. OpenBSD uses `packaging/openbsd/port/Makefile` and `packaging/openbsd/ci/previous.conf`. Both workflows assemble the downloads. Update the package and checksum links in the downstream README notice and the OpenBSD port guide when their release changes. |
| Preserve the upstream README and distinguish tested configurations from expectations. | Maintain the BSD notice and compatibility table in `README.md`. When integrating upstream, verify the bytes below the divider against that same upstream revision. `docs/VENDORED.md` records component origins, licenses, and local changes. |

## Repository file map

The map accounts for 1,371 tracked paths, including four symbolic links. Each file has its own link. Related headers and implementations appear together with their component’s purpose.

[Repository and GitHub](#repository-and-github) · [Documentation and presets](#documentation-and-presets) · [BSD builds and packages](#bsd-builds-and-packages) · [Other packaging and desktop integration](#other-packaging-and-desktop-integration) · [Qt application](#qt-application) · [Translations and folder comparison icons](#translations-and-folder-comparison-icons) · [Comparison engine](#comparison-engine) · [Engine utilities and comparison backends](#engine-utilities-and-comparison-backends) · [POSIX compatibility](#posix-compatibility) · [GNU diff and xdiff](#gnu-diff-and-xdiff) · [Crystal Edit](#crystal-edit) · [Tree-sitter and WinIMerge](#tree-sitter-and-winimerge) · [Test programs and harness](#test-programs-and-harness) · [Project and encoding fixtures](#project-and-encoding-fixtures) · [Directory comparison fixtures](#directory-comparison-fixtures)

### Repository and GitHub

| Files | Purpose |
| --- | --- |
| [.github/FUNDING.yml](.github/FUNDING.yml) | Supplies the funding link shown by GitHub. |
| [.github/workflows/ci.yml](.github/workflows/ci.yml) | Inherited macOS and Linux CI definition. The fork’s working rules call for this workflow to be disabled in repository settings. |
| [.github/workflows/freebsd.yml](.github/workflows/freebsd.yml) | Builds with Quarterly on FreeBSD 14.4 and 15.1, tests both package branches on 14.4, 14.5 and 15.1, and assembles verified downloads. |
| [.github/workflows/openbsd.yml](.github/workflows/openbsd.yml) | Builds the OpenBSD 8.0 source and port, tests fresh installation and upgrade in a separate VM, and uploads the package, source, and checksums. |
| [.gitignore](.gitignore) | Lists build products and local development files Git should ignore. |
| [AGENTS.md](AGENTS.md) | Directs anyone modifying the repository to read, follow, and update this guide. |
| [BETTER_AGENTS.md](BETTER_AGENTS.md) | Holds the working rules, downstream history, decisions, and tracked file map. |
| [CMakeLists.txt](CMakeLists.txt) | Sets up the C and C++ build, dependencies, optional Qt application, packaging, and tests. |
| [CONTRIBUTORS.md](CONTRIBUTORS.md) | Credits LibreMerge, WinMerge, and Crystal Edit contributors, translators, and bundled projects. The application also displays these acknowledgments. |
| [Data](Data) | Symbolic link to tests/Data. Recreates a relative fixture path expected by upstream tests. |
| [LICENSE](LICENSE) | Contains the GNU GPL v3 license text. The project’s licensing rule appears above. |
| [PRIVACY.md](PRIVACY.md) | Explains how the upstream application handles data. |
| [README.md](README.md) | Gives BSD installation, verification, update, and compatibility instructions, followed by the upstream README. |

### Documentation and presets

| Files | Purpose |
| --- | --- |
| [ColorSchemes/Default.ini](ColorSchemes/Default.ini) | Defines the Default color scheme available in Options > Colors. |
| [ColorSchemes/Midnight.ini](ColorSchemes/Midnight.ini) | Defines the Midnight color scheme available in Options > Colors. |
| [ColorSchemes/Modern.ini](ColorSchemes/Modern.ini) | Defines the Modern color scheme available in Options > Colors. |
| [ColorSchemes/Solarized Dark.ini](ColorSchemes/Solarized%20Dark.ini) | Defines the Solarized Dark color scheme available in Options > Colors. |
| [ColorSchemes/Solarized Light.ini](ColorSchemes/Solarized%20Light.ini) | Defines the Solarized Light color scheme available in Options > Colors. |
| [ColorSchemes/Twilight.ini](ColorSchemes/Twilight.ini) | Defines the Twilight color scheme available in Options > Colors. |
| [ColorSchemes/VS Dark.ini](ColorSchemes/VS%20Dark.ini) | Defines the VS Dark color scheme available in Options > Colors. |
| [features.md](docs/features.md) | Describes the comparison, merging, reporting and editing features. |
| [readme-dark.png](docs/images/readme-dark.png) | Shows a comparison with the dark theme. |
| [readme-folder.png](docs/images/readme-folder.png) | Shows a folder comparison. |
| [readme-hero.png](docs/images/readme-hero.png) | Shows overlapping file and folder comparisons. |
| [readme-image.png](docs/images/readme-image.png) | Shows an image comparison. |
| [readme-merge.png](docs/images/readme-merge.png) | Shows a merge. |
| [readme-table.png](docs/images/readme-table.png) | Shows a table comparison. |
| [social-preview.png](docs/images/social-preview.png) | Provides the picture for links to the upstream repository. |
| [docs/screenshots/file-compare-dark.png](docs/screenshots/file-compare-dark.png) | Shows a file comparison with the dark theme. |
| [docs/screenshots/file-compare-light.png](docs/screenshots/file-compare-light.png) | Shows a file comparison with the light theme. |
| [docs/screenshots/folder-compare-light.png](docs/screenshots/folder-compare-light.png) | Shows folder comparison results with the light theme. |
| [docs/screenshots/image-compare.png](docs/screenshots/image-compare.png) | Shows the image comparison interface. |
| [docs/screenshots/linux-debian.png](docs/screenshots/linux-debian.png) | Shows LibreMerge running on Debian Linux. |
| [docs/VENDORED.md](docs/VENDORED.md) | Identifies imported components, upstream revisions and licenses, excluded parts, and local adaptations. |
| [Filters/ADAMulti.flt](Filters/ADAMulti.flt) | Hides binary build products in ADAMulti source trees. |
| [Filters/ASPNET.flt](Filters/ASPNET.flt) | Selects files used in ASP.NET development. |
| [Filters/CSharp_loose.flt](Filters/CSharp_loose.flt) | Hides common binary products in Visual C# trees. |
| [Filters/Delphi.flt](Filters/Delphi.flt) | Selects Delphi Pascal source and form files. |
| [Filters/FileFilter.tmpl](Filters/FileFilter.tmpl) | Provides the starting text for a new filter. |
| [Filters/Frontpage.flt](Filters/Frontpage.flt) | Excludes FrontPage metadata and system directories. |
| [Filters/MASM.flt](Filters/MASM.flt) | Hides common binary products in MASM source trees. |
| [Filters/Merge_GnuC_loose.flt](Filters/Merge_GnuC_loose.flt) | Hides common binary products in GNU C source trees. |
| [Filters/Merge_VB_loose.flt](Filters/Merge_VB_loose.flt) | Hides common binary products in Visual Basic source trees. |
| [Filters/Merge_VC_loose.flt](Filters/Merge_VC_loose.flt) | Hides common binary products in Visual C++ source trees. |
| [Filters/README.md](Filters/README.md) | Documents the preset filter format, source, installation paths, and path-separator convention. |
| [Filters/SourceControl.flt](Filters/SourceControl.flt) | Excludes version-control files and directories. |
| [Filters/Symbian.flt](Filters/Symbian.flt) | Hides Visual C++ build products from Symbian source comparisons. |
| [Filters/XML_html.flt](Filters/XML_html.flt) | Selects files used in XML and HTML development. |

### BSD builds and packages

The FreeBSD scripts create a native package for each major ABI. The OpenBSD port builds a package against the release ports tree from its corresponding source archive.

| Files in `packaging/` | Purpose |
| --- | --- |
| [freebsd/build-packages.sh](packaging/freebsd/build-packages.sh) | Builds the checkout on the target ABI, tests the installed application, and prepares the package and source downloads. |
| [freebsd/check-installed.sh](packaging/freebsd/check-installed.sh) | Checks first-launch menus, launcher actions, comparisons, reports, three-way Auto Merge output, all three original inputs, saved merges and backups as a regular account in two time zones. |
| [freebsd/check-package.sh](packaging/freebsd/check-package.sh) | Checks one fresh installation or direct upgrade, the installed revision, Qt compatibility and saved preferences. |
| [freebsd/package.py](packaging/freebsd/package.py) | Stages the CMake installation, assembles its manifest, and creates the native FreeBSD package. |
| [freebsd/ports-branch.sh](packaging/freebsd/ports-branch.sh) | Selects the ports branch in each disposable machine and verifies its installed libraries against the catalog. |
| [freebsd/release.conf](packaging/freebsd/release.conf) | Sets the FreeBSD package version for both builds and all installation tests. |
| [openbsd/ci/build.sh](packaging/openbsd/ci/build.sh) | Runs either the source installation and upgrade checks or the offline port build in an OpenBSD guest. |
| [openbsd/ci/check-package.sh](packaging/openbsd/ci/check-package.sh) | Tests a clean binary install and an upgrade from the pinned previous package. |
| [openbsd/ci/previous.conf](packaging/openbsd/ci/previous.conf) | Pins the previous release tag, source commit, package name, and package checksum for upgrade tests. |
| [openbsd/clean-vm/run.sh](packaging/openbsd/clean-vm/run.sh) | Installs OpenBSD from official media onto a blank virtual disk and drives the binary-package checks. |
| [openbsd/distfiles.list](packaging/openbsd/distfiles.list) | Pins the Poco and SQLite source downloads and their SHA-256 hashes. |
| [openbsd/make-source.sh](packaging/openbsd/make-source.sh) | Combines a Git revision and verified dependencies into the corresponding offline source archive. |
| [openbsd/openbsd-dependencies.txt](packaging/openbsd/openbsd-dependencies.txt) | Supplies the notices shipped for the OpenBSD-specific build dependencies. |
| [openbsd/OpenBSDDependencies.cmake](packaging/openbsd/OpenBSDDependencies.cmake) | Verifies pinned sources and builds private Poco Foundation and SQLite Lemon for OpenBSD. |
| [openbsd/poco-openbsd.patch](packaging/openbsd/poco-openbsd.patch) | Adapts Poco Foundation’s platform and build settings to the OpenBSD build. |
| [openbsd/port/Makefile](packaging/openbsd/port/Makefile) | Declares the native port’s version, dependencies, offline build flags, and installation of license notices. |
| [openbsd/port/pkg/DESCR](packaging/openbsd/port/pkg/DESCR) | Supplies the human-readable package description. |
| [openbsd/port/pkg/PLIST](packaging/openbsd/port/pkg/PLIST) | Lists the files and directories expected in the OpenBSD package. |
| [openbsd/prepare-port.sh](packaging/openbsd/prepare-port.sh) | Creates an isolated ports overlay and generates distinfo for the specified local source archive. |
| [openbsd/README.md](packaging/openbsd/README.md) | Documents source builds, ports packaging, release ABI requirements, and candidate verification. |

### Other packaging and desktop integration

These files support the upstream project’s macOS and Linux distributions and desktop tests.

| Files in `packaging/` | Purpose |
| --- | --- |
| [appimage_in_docker.sh](packaging/appimage_in_docker.sh) | Runs the Linux AppImage build and checks in a container. |
| [aur-git/.SRCINFO](packaging/aur-git/.SRCINFO) | Publishes Arch package metadata for the development snapshot recipe. |
| [aur-git/PKGBUILD](packaging/aur-git/PKGBUILD) | Builds the upstream Git branch as the Arch libremerge-git package. |
| [aur/.SRCINFO](packaging/aur/.SRCINFO) | Publishes Arch package metadata for the release recipe. |
| [aur/PKGBUILD](packaging/aur/PKGBUILD) | Builds the release version as an Arch Linux package. |
| [build_deps.sh](packaging/build_deps.sh) | Builds the universal dependencies used for the macOS disk image. |
| [CMakeLists.txt](packaging/CMakeLists.txt) | Defines the on-demand macOS icon generator build target. |
| [fake_portal.py](packaging/fake_portal.py) | Simulates desktop portal appearance changes for application self-tests. |
| [flatpak/io.github.iagodpassos.libremerge.yml](packaging/flatpak/io.github.iagodpassos.libremerge.yml) | Defines the KDE runtime, build dependencies, and modules used by Flatpak Builder. |
| [flatpak/README.md](packaging/flatpak/README.md) | Explains how to build, install, and run the Flatpak. |
| [icon_tool/main.cpp](packaging/icon_tool/main.cpp) | Generates the original application icon artwork in the requested icon set directory. |
| [Info.plist.in](packaging/Info.plist.in) | Defines macOS bundle metadata, supported document types, and Services integration. |
| [linux/appimage_container.sh](packaging/linux/appimage_container.sh) | Builds and tests the AppImage inside the Linux container. |
| [linux/build_qt.sh](packaging/linux/build_qt.sh) | Builds the Qt libraries used by the Linux AppImage toolchain. |
| [linux/icons/libremerge-128.png](packaging/linux/icons/libremerge-128.png) | Supplies the 128 × 128 application icon for Linux desktops. |
| [linux/icons/libremerge-16.png](packaging/linux/icons/libremerge-16.png) | Supplies the 16 × 16 application icon for Linux desktops. |
| [linux/icons/libremerge-256.png](packaging/linux/icons/libremerge-256.png) | Supplies the 256 × 256 application icon for Linux desktops. |
| [linux/icons/libremerge-32.png](packaging/linux/icons/libremerge-32.png) | Supplies the 32 × 32 application icon for Linux desktops. |
| [linux/icons/libremerge-512.png](packaging/linux/icons/libremerge-512.png) | Supplies the 512 × 512 application icon for Linux desktops. |
| [linux/icons/libremerge-64.png](packaging/linux/icons/libremerge-64.png) | Supplies the 64 × 64 application icon for Linux desktops. |
| [linux/io.github.iagodpassos.libremerge.appdata.xml](packaging/linux/io.github.iagodpassos.libremerge.appdata.xml) | Provides AppStream metadata for software centers, including the fork’s support link. |
| [linux/libremerge.desktop](packaging/linux/libremerge.desktop) | Defines the desktop applications-menu entry for LibreMerge. |
| [make_appimage.sh](packaging/make_appimage.sh) | Assembles the standalone Linux AppImage and its runtime dependencies. |
| [mac_bundle.sh](packaging/mac_bundle.sh) | Assembles the macOS application bundle. |
| [make_mas.sh](packaging/make_mas.sh) | Builds the Mac App Store package. |
| [LibreMerge.entitlements](packaging/appstore/LibreMerge.entitlements) | Declares the permissions for LibreMerge. |
| [LibreMergeFinder.entitlements](packaging/appstore/LibreMergeFinder.entitlements) | Declares the permissions for its Finder extension. |
| [make_screenshots.sh](packaging/appstore/make_screenshots.sh) | Creates the upstream screenshots from example comparisons. |
| [make_dmg.sh](packaging/make_dmg.sh) | Builds the macOS disk image and supports Developer ID signing and Apple notarization. |
| [run_selftests.sh](packaging/run_selftests.sh) | Runs the application’s self-test switches, including catalog-specific localization checks. |

### Mac App Store listing and examples

The upstream screenshot script uses these sample files. Each pair of example folders represents two versions of the same website.

| Files under `packaging/appstore/` | Purpose |
| --- | --- |
| [copyright.txt](packaging/appstore/metadata/copyright.txt), [primary_category.txt](packaging/appstore/metadata/primary_category.txt), [review_notes.txt](packaging/appstore/metadata/review_notes.txt), [secondary_category.txt](packaging/appstore/metadata/secondary_category.txt) | Defines copyright, categories and review notes. |
| [description.txt](packaging/appstore/metadata/en-US/description.txt), [keywords.txt](packaging/appstore/metadata/en-US/keywords.txt), [marketing_url.txt](packaging/appstore/metadata/en-US/marketing_url.txt), [name.txt](packaging/appstore/metadata/en-US/name.txt), [privacy_url.txt](packaging/appstore/metadata/en-US/privacy_url.txt), [promotional_text.txt](packaging/appstore/metadata/en-US/promotional_text.txt), [subtitle.txt](packaging/appstore/metadata/en-US/subtitle.txt), [support_url.txt](packaging/appstore/metadata/en-US/support_url.txt) | Supplies the American English store listing and links. |
| [description.txt](packaging/appstore/metadata/pt-BR/description.txt), [keywords.txt](packaging/appstore/metadata/pt-BR/keywords.txt), [marketing_url.txt](packaging/appstore/metadata/pt-BR/marketing_url.txt), [name.txt](packaging/appstore/metadata/pt-BR/name.txt), [privacy_url.txt](packaging/appstore/metadata/pt-BR/privacy_url.txt), [promotional_text.txt](packaging/appstore/metadata/pt-BR/promotional_text.txt), [subtitle.txt](packaging/appstore/metadata/pt-BR/subtitle.txt), [support_url.txt](packaging/appstore/metadata/pt-BR/support_url.txt) | Supplies the Brazilian Portuguese store listing and links. |
| [shapes_v1.cpp](packaging/appstore/samples/cpp/shapes_v1.cpp), [shapes_v2.cpp](packaging/appstore/samples/cpp/shapes_v2.cpp) | Supplies C++ code for the file comparison. |
| [sales_q3.csv](packaging/appstore/samples/csv/sales_q3.csv), [sales_q3_revised.csv](packaging/appstore/samples/csv/sales_q3_revised.csv) | Supplies sales data for the table comparison. |
| [LICENSE](packaging/appstore/samples/folders/web-app-1.4/LICENSE), [README.md](packaging/appstore/samples/folders/web-app-1.4/README.md), [config.json](packaging/appstore/samples/folders/web-app-1.4/config.json) | Supplies version 1.4 of the example website for the folder comparison. |
| [logo.svg](packaging/appstore/samples/folders/web-app-1.4/assets/logo.svg) | Supplies version 1.4 of the example website for the folder comparison. |
| [setup.md](packaging/appstore/samples/folders/web-app-1.4/docs/setup.md) | Supplies version 1.4 of the example website for the folder comparison. |
| [app.ts](packaging/appstore/samples/folders/web-app-1.4/src/app.ts), [router.ts](packaging/appstore/samples/folders/web-app-1.4/src/router.ts) | Supplies version 1.4 of the example website for the folder comparison. |
| [Footer.tsx](packaging/appstore/samples/folders/web-app-1.4/src/components/Footer.tsx), [Header.tsx](packaging/appstore/samples/folders/web-app-1.4/src/components/Header.tsx) | Supplies version 1.4 of the example website for the folder comparison. |
| [dates.ts](packaging/appstore/samples/folders/web-app-1.4/src/utils/dates.ts), [format.ts](packaging/appstore/samples/folders/web-app-1.4/src/utils/format.ts) | Supplies version 1.4 of the example website for the folder comparison. |
| [app.test.ts](packaging/appstore/samples/folders/web-app-1.4/tests/app.test.ts) | Supplies version 1.4 of the example website for the folder comparison. |
| [LICENSE](packaging/appstore/samples/folders/web-app-1.5/LICENSE), [README.md](packaging/appstore/samples/folders/web-app-1.5/README.md), [config.json](packaging/appstore/samples/folders/web-app-1.5/config.json) | Supplies version 1.5 of the example website for the folder comparison. |
| [logo.svg](packaging/appstore/samples/folders/web-app-1.5/assets/logo.svg) | Supplies version 1.5 of the example website for the folder comparison. |
| [app.ts](packaging/appstore/samples/folders/web-app-1.5/src/app.ts), [router.ts](packaging/appstore/samples/folders/web-app-1.5/src/router.ts) | Supplies version 1.5 of the example website for the folder comparison. |
| [Dashboard.tsx](packaging/appstore/samples/folders/web-app-1.5/src/components/Dashboard.tsx), [Header.tsx](packaging/appstore/samples/folders/web-app-1.5/src/components/Header.tsx), [Sidebar.tsx](packaging/appstore/samples/folders/web-app-1.5/src/components/Sidebar.tsx) | Supplies version 1.5 of the example website for the folder comparison. |
| [dates.ts](packaging/appstore/samples/folders/web-app-1.5/src/utils/dates.ts), [format.ts](packaging/appstore/samples/folders/web-app-1.5/src/utils/format.ts) | Supplies version 1.5 of the example website for the folder comparison. |
| [app.test.ts](packaging/appstore/samples/folders/web-app-1.5/tests/app.test.ts), [format.test.ts](packaging/appstore/samples/folders/web-app-1.5/tests/format.test.ts) | Supplies version 1.5 of the example website for the folder comparison. |
| [chart_v1.svg](packaging/appstore/samples/img/chart_v1.svg), [chart_v2.svg](packaging/appstore/samples/img/chart_v2.svg) | Supplies charts for the image comparison. |
| [base.yaml](packaging/appstore/samples/merge/base.yaml), [mine.yaml](packaging/appstore/samples/merge/mine.yaml), [theirs.yaml](packaging/appstore/samples/merge/theirs.yaml) | Supplies three versions of a configuration for merging. |
| [inventory_v1.py](packaging/appstore/samples/py/inventory_v1.py), [inventory_v2.py](packaging/appstore/samples/py/inventory_v2.py) | Supplies Python code for the file comparison. |

### Qt application

The Qt front end owns windows and panes, delegates comparisons to the engine, and exposes the application self-tests through its entry point.

| Files in `app/` | Purpose |
| --- | --- |
| [AboutDialog.h](app/AboutDialog.h), [AboutDialog.cpp](app/AboutDialog.cpp) | Displays the application version, credits, license notice, and project links in the About box. |
| [AutoMerge.h](app/AutoMerge.h), [AutoMerge.cpp](app/AutoMerge.cpp) | Chooses which pane supplies each change in a three-way merge and reports the changes and unresolved conflicts. |
| [AppIcon.icns](app/AppIcon.icns) | Supplies the macOS application bundle icon. |
| [ArchiveCompare.h](app/ArchiveCompare.h), [ArchiveCompare.cpp](app/ArchiveCompare.cpp) | Detects supported archives and extracts comparison inputs with libarchive. |
| [BinaryFiles.h](app/BinaryFiles.h) | Defines the default filename patterns for binary comparison. |
| [CMakeLists.txt](app/CMakeLists.txt) | Builds and installs the Qt application and its resources. On BSD source upgrades it retires the unmodified system-wide Dolphin menu. |
| [ColorButton.h](app/ColorButton.h), [ColorButton.cpp](app/ColorButton.cpp) | Provides a button that displays a color and opens its chooser. |
| [ColorSettings.h](app/ColorSettings.h), [ColorSettings.cpp](app/ColorSettings.cpp) | Reads and applies the color settings used to display differences. |
| [CommandLine.h](app/CommandLine.h), [CommandLine.cpp](app/CommandLine.cpp) | Parses WinMerge-style switches and positional comparison paths. |
| [ComparisonResultFilterDialog.h](app/ComparisonResultFilterDialog.h), [ComparisonResultFilterDialog.cpp](app/ComparisonResultFilterDialog.cpp) | Builds a folder filter condition from selected comparison outcomes. |
| [DesktopIntegration.h](app/DesktopIntegration.h), [DesktopIntegration.cpp](app/DesktopIntegration.cpp) | Installs and removes user-level Linux AppImage menu entries and icons. |
| [Dialogs.h](app/Dialogs.h) | Supplies window-modal Qt message-box helpers. |
| [DiffTextEdit.h](app/DiffTextEdit.h), [DiffTextEdit.cpp](app/DiffTextEdit.cpp) | Implements the text editor used in a comparison pane, including alignment rows. |
| [DisplayFilterBar.h](app/DisplayFilterBar.h), [DisplayFilterBar.cpp](app/DisplayFilterBar.cpp) | Edits the display expression used to filter folder results or file comparison lines. |
| [EngineOptions.h](app/EngineOptions.h), [EngineOptions.cpp](app/EngineOptions.cpp) | Installs the engine’s options manager and connects it to application settings. |
| [FileCompareView.h](app/FileCompareView.h), [FileCompareView.cpp](app/FileCompareView.cpp) | Coordinates the text comparison panes, difference navigation, editing, and merge actions. |
| [finder/FinderSync.entitlements](app/finder/FinderSync.entitlements) | Declares the permissions the macOS Finder extension needs. |
| [finder/FinderSync.m](app/finder/FinderSync.m) | Supplies the Finder context menu and sends the selected paths to LibreMerge. |
| [finder/Info.plist.in](app/finder/Info.plist.in) | Defines the Finder extension’s bundle information and registration details. |
| [finder/embed.sh](app/finder/embed.sh) | Embeds the Finder extension in the macOS application and signs both for local use. |
| [FileFilterCombo.h](app/FileFilterCombo.h), [FileFilterCombo.cpp](app/FileFilterCombo.cpp) | Validates file masks and filter expressions as they are entered in the combo box. |
| [FileFilterMenu.h](app/FileFilterMenu.h), [FileFilterMenu.cpp](app/FileFilterMenu.cpp) | Builds the menu that edits file masks and folder filter conditions. |
| [FileFilters.h](app/FileFilters.h), [FileFilters.cpp](app/FileFilters.cpp) | Manages the active file filter and the preset or user-defined filters it can reference. |
| [FileOps.h](app/FileOps.h), [FileOps.cpp](app/FileOps.cpp) | Copies, overwrites, and removes filesystem items, including configurable pre-save backups and recoverable desktop Trash operations. |
| [FilepathEdit.h](app/FilepathEdit.h), [FilepathEdit.cpp](app/FilepathEdit.cpp) | Displays and edits a pane’s path and caption and provides their context menu. |
| [FilterConditionDialog.h](app/FilterConditionDialog.h), [FilterConditionDialog.cpp](app/FilterConditionDialog.cpp) | Builds a filter condition from a property, comparison operator, and values. |
| [FiltersDialog.h](app/FiltersDialog.h), [FiltersDialog.cpp](app/FiltersDialog.cpp) | Edits file, line, and substitution filter settings. |
| [FindDialogs.h](app/FindDialogs.h), [FindDialogs.cpp](app/FindDialogs.cpp) | Provides the file editor’s Find and Replace dialogs. |
| [FindText.h](app/FindText.h), [FindText.cpp](app/FindText.cpp) | Implements text matching, regex replacement, search history, and text markers. |
| [FolderCompareDriver.h](app/FolderCompareDriver.h), [FolderCompareDriver.cpp](app/FolderCompareDriver.cpp) | Runs the engine for two- or three-way folders and converts results into rows for the UI. |
| [FolderCompareView.h](app/FolderCompareView.h), [FolderCompareView.cpp](app/FolderCompareView.cpp) | Displays folder results and handles filtering, navigation, and file operations on selected items. |
| [GoToDialog.h](app/GoToDialog.h), [GoToDialog.cpp](app/GoToDialog.cpp) | Selects a line or numbered difference to navigate to. |
| [HexCompareView.h](app/HexCompareView.h), [HexCompareView.cpp](app/HexCompareView.cpp) | Coordinates binary comparisons and merge actions across hex-editing panes. |
| [HexDialogs.h](app/HexDialogs.h), [HexDialogs.cpp](app/HexDialogs.cpp) | Provides the search, edit, and settings dialogs used by the hex editor. |
| [HexView.h](app/HexView.h), [HexView.cpp](app/HexView.cpp) | Displays and edits an individual binary file as bytes and characters. |
| [Icons.h](app/Icons.h), [Icons.cpp](app/Icons.cpp) | Draws toolbar icons and selects the matching comparison-status image. |
| [ImageCompareView.h](app/ImageCompareView.h), [ImageCompareView.cpp](app/ImageCompareView.cpp) | Coordinates image comparison, navigation between differences, and image merge actions. |
| [ImageFormats.h](app/ImageFormats.h) | Defines the default filename patterns for image comparisons. |
| [ImagePane.h](app/ImagePane.h), [ImagePane.cpp](app/ImagePane.cpp) | Displays one image with comparison zoom, scrolling, and transparency settings. |
| [ItemCheckStyle.h](app/ItemCheckStyle.h), [ItemCheckStyle.cpp](app/ItemCheckStyle.cpp) | Keeps item checkboxes visible in Qt lists and trees on styles that omit them. |
| [LineFilterMenu.h](app/LineFilterMenu.h), [LineFilterMenu.cpp](app/LineFilterMenu.cpp) | Builds line expressions for the filter bar in a file comparison. |
| [LocationPane.h](app/LocationPane.h), [LocationPane.cpp](app/LocationPane.cpp) | Draws the overview of differences and moved blocks and navigates to a selected position. |
| [MacPlatform.h](app/MacPlatform.h), [MacPlatform.mm](app/MacPlatform.mm) | Connects LibreMerge to native macOS menus, appearance settings and application tests. |
| [main.cpp](app/main.cpp) | Starts Qt and dispatches comparisons, command-line modes, and application self-tests. |
| [MainWindow.h](app/MainWindow.h), [MainWindow.cpp](app/MainWindow.cpp) | Owns the top-level Qt window, commands, menus, toolbars, and comparison tabs. |
| [MatchInsideDialog.h](app/MatchInsideDialog.h), [MatchInsideDialog.cpp](app/MatchInsideDialog.cpp) | Builds pairs of line expressions that select the inside or outside of matching ranges. |
| [MemoryOptions.h](app/MemoryOptions.h) | Records typed options and their save order in memory for settings import and export. |
| [MessageBoxes.h](app/MessageBoxes.h), [MessageBoxes.cpp](app/MessageBoxes.cpp) | Manages prompts that can be suppressed and the saved responses used afterward. |
| [NewComparisonView.h](app/NewComparisonView.h), [NewComparisonView.cpp](app/NewComparisonView.cpp) | Implements the selection screen for comparison paths, file types, and options. |
| [OptionsDialog.h](app/OptionsDialog.h), [OptionsDialog.cpp](app/OptionsDialog.cpp) | Presents and applies LibreMerge preferences. |
| [OptionsFile.h](app/OptionsFile.h), [OptionsFile.cpp](app/OptionsFile.cpp) | Imports and exports WinMerge-compatible INI files for engine and application options. |
| [PaneSearch.h](app/PaneSearch.h), [PaneSearch.cpp](app/PaneSearch.cpp) | Connects Find, Replace, selection, and highlighting to an individual text comparison pane. |
| [PopupList.h](app/PopupList.h), [PopupList.cpp](app/PopupList.cpp) | Displays a selectable popup list at a field or button. |
| [PortalAppearance.h](app/PortalAppearance.h), [PortalAppearance.cpp](app/PortalAppearance.cpp) | Reads and follows the Linux desktop portal’s light or dark preference. |
| [ProjectFile.h](app/ProjectFile.h), [ProjectFile.cpp](app/ProjectFile.cpp) | Reads and writes WinMerge project XML with paths and per-comparison settings. |
| [ProjectLinks.h](app/ProjectLinks.h), [ProjectLinks.cpp](app/ProjectLinks.cpp) | Supplies project, support, and translation URLs used by the UI, including the BSD fork links. |
| [ReplaceLists.h](app/ReplaceLists.h), [ReplaceLists.cpp](app/ReplaceLists.cpp) | Loads named replacement lists for plain-text and regular-expression line filters. |
| [Settings.h](app/Settings.h), [Settings.cpp](app/Settings.cpp) | Stores and retrieves application preferences and histories with Qt settings. |
| [ShellIntegration.h](app/ShellIntegration.h), [ShellIntegration.cpp](app/ShellIntegration.cpp) | Registers file-manager menus, remembers comparison selections and applies launcher tasks. The Linux and BSD builds share the desktop menu code. |
| [ShellMenus.h](app/ShellMenus.h), [ShellMenus.cpp](app/ShellMenus.cpp) | Writes and removes per-user menus for Dolphin, Nemo and Nautilus and adds the selected actions to the application launcher. |
| [StoreTips.swift](app/StoreTips.swift) | Connects the store edition to Apple’s purchase service. |
| [StarPrompt.h](app/StarPrompt.h), [StarPrompt.cpp](app/StarPrompt.cpp) | Manages the optional prompt to star the project. |
| [SubeditList.h](app/SubeditList.h), [SubeditList.cpp](app/SubeditList.cpp) | Implements an editable list with per-cell text and wildcard editors. |
| [SyntaxHighlighter.h](app/SyntaxHighlighter.h), [SyntaxHighlighter.cpp](app/SyntaxHighlighter.cpp) | Applies syntax coloring to the text in a comparison pane. |
| [SystemPdfPlugin.h](app/SystemPdfPlugin.h), [SystemPdfPlugin.cpp](app/SystemPdfPlugin.cpp) | Finds a compatible system Qt PDF image plugin for Linux builds. |
| [TableCompareView.h](app/TableCompareView.h), [TableCompareView.cpp](app/TableCompareView.cpp) | Displays and compares delimited tables and handles table merge actions. |
| [TableFiles.h](app/TableFiles.h), [TableFiles.cpp](app/TableFiles.cpp) | Selects table file patterns and resolves separator, quote, and related parsing options. |
| [TextMarkerDialog.h](app/TextMarkerDialog.h), [TextMarkerDialog.cpp](app/TextMarkerDialog.cpp) | Edits the named text markers used to highlight matches. |
| [Theme.h](app/Theme.h), [Theme.cpp](app/Theme.cpp) | Applies the application’s color theme and responds to system appearance changes. |
| [FileReport.h](app/FileReport.h), [FileReport.cpp](app/FileReport.cpp) | Writes HTML comparisons of text, tables and pictures. |
| [FileReportDialog.h](app/FileReportDialog.h), [FileReportDialog.cpp](app/FileReportDialog.cpp) | Lets readers choose which open comparisons to include in a report. |
| [FolderReport.h](app/FolderReport.h), [FolderReport.cpp](app/FolderReport.cpp) | Formats the visible folder results as comma-separated text, tab-separated text, HTML or XML. |
| [FolderReportDialog.h](app/FolderReportDialog.h), [FolderReportDialog.cpp](app/FolderReportDialog.cpp) | Collects the folder report format and destination. |
| [PatchDialog.h](app/PatchDialog.h), [PatchDialog.cpp](app/PatchDialog.cpp) | Lets readers select file pairs, patch style, context, and output. |
| [PatchTool.h](app/PatchTool.h), [PatchTool.cpp](app/PatchTool.cpp) | Collects comparison pairs and asks the engine to generate the patch. |
| [SandboxAccess.h](app/SandboxAccess.h), [SandboxAccess.cpp](app/SandboxAccess.cpp) | Manages file access for the sandboxed Mac App Store edition. |
| [Screenshots.h](app/Screenshots.h), [Screenshots.cpp](app/Screenshots.cpp) | Frames the screenshots used in upstream documentation and store listings. |
| [TipJar.h](app/TipJar.h), [TipJar.cpp](app/TipJar.cpp) | Coordinates optional purchases in the Mac App Store edition. |
| [TipJarDialog.h](app/TipJarDialog.h), [TipJarDialog.cpp](app/TipJarDialog.cpp) | Displays the available tips and purchase status in the store edition. |
| [Translations.h](app/Translations.h), [Translations.cpp](app/Translations.cpp) | Chooses the first supported interface language, including English. |
| [WindowListWidget.h](app/WindowListWidget.h), [WindowListWidget.cpp](app/WindowListWidget.cpp) | Lists the comparisons available for a patch or report. |
| [WildcardDropList.h](app/WildcardDropList.h), [WildcardDropList.cpp](app/WildcardDropList.cpp) | Edits wildcard patterns using a grid of selectable patterns. |

### Translations and folder comparison icons

| Interface language | Editable Qt catalog | Compiled catalog used at runtime |
| --- | --- | --- |
| Brazilian Portuguese | [libremerge_pt_BR.ts](app/i18n/libremerge_pt_BR.ts) | [libremerge_pt_BR.qm](app/i18n/libremerge_pt_BR.qm) |
| Catalan | [libremerge_ca.ts](app/i18n/libremerge_ca.ts) | [libremerge_ca.qm](app/i18n/libremerge_ca.qm) |
| French | [libremerge_fr.ts](app/i18n/libremerge_fr.ts) | [libremerge_fr.qm](app/i18n/libremerge_fr.qm) |
| German | [libremerge_de.ts](app/i18n/libremerge_de.ts) | [libremerge_de.qm](app/i18n/libremerge_de.qm) |
| Simplified Chinese | [libremerge_zh_CN.ts](app/i18n/libremerge_zh_CN.ts) | [libremerge_zh_CN.qm](app/i18n/libremerge_zh_CN.qm) |
| Spanish | [libremerge_es.ts](app/i18n/libremerge_es.ts) | [libremerge_es.qm](app/i18n/libremerge_es.qm) |

The folder comparison icons come from WinMerge. Their provenance and size conversion are recorded in [app/diffimages/README.md](app/diffimages/README.md). A dash marks a size absent from the tracked set.

| Result or action | 16 px | 24 px | 32 px | 48 px |
| --- | --- | --- | --- | --- |
| Comparison canceled | [aborted-16.png](app/diffimages/aborted-16.png) | [aborted-24.png](app/diffimages/aborted-24.png) | [aborted-32.png](app/diffimages/aborted-32.png) | [aborted-48.png](app/diffimages/aborted-48.png) |
| Different binary files | [binarydiff-16.png](app/diffimages/binarydiff-16.png) | [binarydiff-24.png](app/diffimages/binarydiff-24.png) | [binarydiff-32.png](app/diffimages/binarydiff-32.png) | [binarydiff-48.png](app/diffimages/binarydiff-48.png) |
| Identical binary files | [equalbinary-16.png](app/diffimages/equalbinary-16.png) | [equalbinary-24.png](app/diffimages/equalbinary-24.png) | [equalbinary-32.png](app/diffimages/equalbinary-32.png) | [equalbinary-48.png](app/diffimages/equalbinary-48.png) |
| Identical files | [equalfile-16.png](app/diffimages/equalfile-16.png) | [equalfile-24.png](app/diffimages/equalfile-24.png) | [equalfile-32.png](app/diffimages/equalfile-32.png) | [equalfile-48.png](app/diffimages/equalfile-48.png) |
| Identical folders | [equalfolder-16.png](app/diffimages/equalfolder-16.png) | [equalfolder-24.png](app/diffimages/equalfolder-24.png) | [equalfolder-32.png](app/diffimages/equalfolder-32.png) | [equalfolder-48.png](app/diffimages/equalfolder-48.png) |
| Identical images | [equalimage-16.png](app/diffimages/equalimage-16.png) | [equalimage-24.png](app/diffimages/equalimage-24.png) | [equalimage-32.png](app/diffimages/equalimage-32.png) | [equalimage-48.png](app/diffimages/equalimage-48.png) |
| Identical text files | [equaltextfile-16.png](app/diffimages/equaltextfile-16.png) | [equaltextfile-24.png](app/diffimages/equaltextfile-24.png) | [equaltextfile-32.png](app/diffimages/equaltextfile-32.png) | [equaltextfile-48.png](app/diffimages/equaltextfile-48.png) |
| Comparison failed | [error-16.png](app/diffimages/error-16.png) | [error-24.png](app/diffimages/error-24.png) | [error-32.png](app/diffimages/error-32.png) | [error-48.png](app/diffimages/error-48.png) |
| File skipped | [fileskip-16.png](app/diffimages/fileskip-16.png) | [fileskip-24.png](app/diffimages/fileskip-24.png) | [fileskip-32.png](app/diffimages/fileskip-32.png) | [fileskip-48.png](app/diffimages/fileskip-48.png) |
| File with no result | [fileunknown-16.png](app/diffimages/fileunknown-16.png) | [fileunknown-24.png](app/diffimages/fileunknown-24.png) | [fileunknown-32.png](app/diffimages/fileunknown-32.png) | [fileunknown-48.png](app/diffimages/fileunknown-48.png) |
| Folder with no result | [folder-16.png](app/diffimages/folder-16.png) | [folder-24.png](app/diffimages/folder-24.png) | [folder-32.png](app/diffimages/folder-32.png) | [folder-48.png](app/diffimages/folder-48.png) |
| Folder skipped | [folderskip-16.png](app/diffimages/folderskip-16.png) | [folderskip-24.png](app/diffimages/folderskip-24.png) | [folderskip-32.png](app/diffimages/folderskip-32.png) | [folderskip-48.png](app/diffimages/folderskip-48.png) |
| Go to parent folder | [folderup-16.png](app/diffimages/folderup-16.png) | [folderup-24.png](app/diffimages/folderup-24.png) | [folderup-32.png](app/diffimages/folderup-32.png) | [folderup-48.png](app/diffimages/folderup-48.png) |
| Parent navigation unavailable | [folderup_disable-16.png](app/diffimages/folderup_disable-16.png) | [folderup_disable-24.png](app/diffimages/folderup_disable-24.png) | [folderup_disable-32.png](app/diffimages/folderup_disable-32.png) | [folderup_disable-48.png](app/diffimages/folderup_disable-48.png) |
| File present only on the left | [lfile-16.png](app/diffimages/lfile-16.png) | [lfile-24.png](app/diffimages/lfile-24.png) | [lfile-32.png](app/diffimages/lfile-32.png) | [lfile-48.png](app/diffimages/lfile-48.png) |
| Folder present only on the left | [lfolder-16.png](app/diffimages/lfolder-16.png) | [lfolder-24.png](app/diffimages/lfolder-24.png) | [lfolder-32.png](app/diffimages/lfolder-32.png) | [lfolder-48.png](app/diffimages/lfolder-48.png) |
| File missing only on the left | [lmissing-16.png](app/diffimages/lmissing-16.png) | [lmissing-24.png](app/diffimages/lmissing-24.png) | [lmissing-32.png](app/diffimages/lmissing-32.png) | [lmissing-48.png](app/diffimages/lmissing-48.png) |
| Folder missing only on the left | [lmissingfolder-16.png](app/diffimages/lmissingfolder-16.png) | — | — | — |
| File present only on the middle | [mfile-16.png](app/diffimages/mfile-16.png) | [mfile-24.png](app/diffimages/mfile-24.png) | [mfile-32.png](app/diffimages/mfile-32.png) | [mfile-48.png](app/diffimages/mfile-48.png) |
| Folder present only on the middle | [mfolder-16.png](app/diffimages/mfolder-16.png) | — | — | — |
| File missing only on the middle | [mmissing-16.png](app/diffimages/mmissing-16.png) | [mmissing-24.png](app/diffimages/mmissing-24.png) | [mmissing-32.png](app/diffimages/mmissing-32.png) | [mmissing-48.png](app/diffimages/mmissing-48.png) |
| Folder missing only on the middle | [mmissingfolder-16.png](app/diffimages/mmissingfolder-16.png) | — | — | — |
| Different files | [notequalfile-16.png](app/diffimages/notequalfile-16.png) | [notequalfile-24.png](app/diffimages/notequalfile-24.png) | [notequalfile-32.png](app/diffimages/notequalfile-32.png) | [notequalfile-48.png](app/diffimages/notequalfile-48.png) |
| Different folders | [notequalfolder-16.png](app/diffimages/notequalfolder-16.png) | [notequalfolder-24.png](app/diffimages/notequalfolder-24.png) | [notequalfolder-32.png](app/diffimages/notequalfolder-32.png) | [notequalfolder-48.png](app/diffimages/notequalfolder-48.png) |
| Different images | [notequalimage-16.png](app/diffimages/notequalimage-16.png) | [notequalimage-24.png](app/diffimages/notequalimage-24.png) | [notequalimage-32.png](app/diffimages/notequalimage-32.png) | [notequalimage-48.png](app/diffimages/notequalimage-48.png) |
| Different text files | [notequaltextfile-16.png](app/diffimages/notequaltextfile-16.png) | [notequaltextfile-24.png](app/diffimages/notequaltextfile-24.png) | [notequaltextfile-32.png](app/diffimages/notequaltextfile-32.png) | [notequaltextfile-48.png](app/diffimages/notequaltextfile-48.png) |
| File present only on the right | [rfile-16.png](app/diffimages/rfile-16.png) | [rfile-24.png](app/diffimages/rfile-24.png) | [rfile-32.png](app/diffimages/rfile-32.png) | [rfile-48.png](app/diffimages/rfile-48.png) |
| Folder present only on the right | [rfolder-16.png](app/diffimages/rfolder-16.png) | [rfolder-24.png](app/diffimages/rfolder-24.png) | [rfolder-32.png](app/diffimages/rfolder-32.png) | [rfolder-48.png](app/diffimages/rfolder-48.png) |
| File missing only on the right | [rmissing-16.png](app/diffimages/rmissing-16.png) | [rmissing-24.png](app/diffimages/rmissing-24.png) | [rmissing-32.png](app/diffimages/rmissing-32.png) | [rmissing-48.png](app/diffimages/rmissing-48.png) |
| Folder missing only on the right | [rmissingfolder-16.png](app/diffimages/rmissingfolder-16.png) | — | — | — |

### Comparison engine

The build definitions sit above the imported comparison code in Src. The platform-specific implementations used on BSD are listed under POSIX compatibility.

| Files in `engine/` | Purpose |
| --- | --- |
| [CMakeLists.txt](engine/CMakeLists.txt) | Builds the portable engine and image targets, selects platform sources, and generates the filter lexer and parser. |
| [Src/codepage_detect.h](engine/Src/codepage_detect.h), [Src/codepage_detect.cpp](engine/Src/codepage_detect.cpp) | Detects text encodings from bytes and file declarations. |
| [Src/CompareOptions.h](engine/Src/CompareOptions.h), [Src/CompareOptions.cpp](engine/Src/CompareOptions.cpp) | Defines comparison methods and their options, including whitespace and patch-format choices. |
| [Src/CompareStats.h](engine/Src/CompareStats.h), [Src/CompareStats.cpp](engine/Src/CompareStats.cpp) | Accumulates counts and progress by comparison result during directory scans. |
| [Src/Constants.h](engine/Src/Constants.h) | Defines engine constants, including upstream names, URLs, and paths. |
| [Src/Diff3.h](engine/Src/Diff3.h) | Combines pairwise changes into three-way difference ranges. |
| [Src/DiffContext.h](engine/Src/DiffContext.h), [Src/DiffContext.cpp](engine/Src/DiffContext.cpp) | Holds the paths, options, filters, and item state for a directory comparison. |
| [Src/DiffFileData.h](engine/Src/DiffFileData.h), [Src/DiffFileData.cpp](engine/Src/DiffFileData.cpp) | Owns the per-file buffers and structures passed to diffutils. |
| [Src/DiffFileInfo.h](engine/Src/DiffFileInfo.h), [Src/DiffFileInfo.cpp](engine/Src/DiffFileInfo.cpp) | Stores comparison metadata for a file, including size, dates, and encoding. |
| [Src/DiffItem.h](engine/Src/DiffItem.h), [Src/DiffItem.cpp](engine/Src/DiffItem.cpp) | Represents a folder comparison item and its status flags for each side. |
| [Src/DiffItemList.h](engine/Src/DiffItemList.h), [Src/DiffItemList.cpp](engine/Src/DiffItemList.cpp) | Maintains and traverses the tree of folder comparison items. |
| [Src/DiffList.h](engine/Src/DiffList.h), [Src/DiffList.cpp](engine/Src/DiffList.cpp) | Stores line-difference ranges and provides navigation between them. |
| [Src/DiffThread.h](engine/Src/DiffThread.h) | Declares the worker interface and messages for threaded folder comparison. |
| [Src/DiffWrapper.h](engine/Src/DiffWrapper.h), [Src/DiffWrapper.cpp](engine/Src/DiffWrapper.cpp) | Connects file comparison options, preprocessing, and diff algorithms to the engine’s result ranges. |
| [Src/DirItem.h](engine/Src/DirItem.h), [Src/DirItem.cpp](engine/Src/DirItem.cpp) | Represents the metadata for one file or directory entry during scanning. |
| [Src/DirItemIterator.h](engine/Src/DirItemIterator.h) | Defines iterators for directory comparison items. |
| [Src/DirScan.h](engine/Src/DirScan.h), [Src/DirScan.cpp](engine/Src/DirScan.cpp) | Matches entries across directories and schedules their comparison. |
| [Src/DirTravel.h](engine/Src/DirTravel.h), [Src/DirTravel.cpp](engine/Src/DirTravel.cpp) | Enumerates files and subdirectories with platform-specific filesystem access. |
| [Src/Exceptions.h](engine/Src/Exceptions.h) | Provides upstream exception-handling declarations and macros. |
| [Src/FileFilter.h](engine/Src/FileFilter.h), [Src/FileFilter.cpp](engine/Src/FileFilter.cpp) | Represents and applies one file or directory filter definition. |
| [Src/FileFilterHelper.h](engine/Src/FileFilterHelper.h), [Src/FileFilterHelper.cpp](engine/Src/FileFilterHelper.cpp) | Resolves masks, named filters, and expressions for comparing paths. |
| [Src/FileFilterMgr.h](engine/Src/FileFilterMgr.h), [Src/FileFilterMgr.cpp](engine/Src/FileFilterMgr.cpp) | Loads, stores, and looks up file filter definitions. |
| [Src/FileFlags.h](engine/Src/FileFlags.h), [Src/FileFlags.cpp](engine/Src/FileFlags.cpp) | Represents file attributes used in comparison results. |
| [Src/FileLocation.h](engine/Src/FileLocation.h) | Pairs a file path with its encoding. |
| [Src/FileTextEncoding.h](engine/Src/FileTextEncoding.h), [Src/FileTextEncoding.cpp](engine/Src/FileTextEncoding.cpp) | Represents a file’s code page, Unicode encoding, and byte-order mark. |
| [Src/FileTextStats.h](engine/Src/FileTextStats.h) | Records text statistics such as line-ending and zero-byte counts. |
| [Src/FileTransform.h](engine/Src/FileTransform.h) | Declares file preprocessing, unpacking, and plugin-pipeline interfaces. |
| [Src/FileVersion.h](engine/Src/FileVersion.h), [Src/FileVersion.cpp](engine/Src/FileVersion.cpp) | Stores and formats the components of a file version. |
| [Src/FilterErrorMessages.h](engine/Src/FilterErrorMessages.h), [Src/FilterErrorMessages.cpp](engine/Src/FilterErrorMessages.cpp) | Formats filter-parser errors for display. |
| [Src/FilterList.h](engine/Src/FilterList.h), [Src/FilterList.cpp](engine/Src/FilterList.cpp) | Manages and matches lists of regular expressions. |
| [Src/FolderCmp.h](engine/Src/FolderCmp.h), [Src/FolderCmp.cpp](engine/Src/FolderCmp.cpp) | Chooses a comparison method for individual items in a folder comparison. |
| [Src/I18n.h](engine/Src/I18n.h) | Declares the engine’s translation helpers. |
| [Src/IAbortable.h](engine/Src/IAbortable.h) | Defines the cancellation callback checked by directory scans. |
| [Src/LineFilterHelper.h](engine/Src/LineFilterHelper.h), [Src/LineFilterHelper.cpp](engine/Src/LineFilterHelper.cpp) | Builds and parses text searches and line-filter expressions. |
| [Src/LineFiltersList.h](engine/Src/LineFiltersList.h), [Src/LineFiltersList.cpp](engine/Src/LineFiltersList.cpp) | Manages the configured list of line filters. |
| [Src/Logger.h](engine/Src/Logger.h), [Src/Logger.cpp](engine/Src/Logger.cpp) | Provides the engine’s diagnostic log interface and output. |
| [Src/markdown.h](engine/Src/markdown.h), [Src/markdown.cpp](engine/Src/markdown.cpp) | Scans markup tags, attributes, and entities for the engine. |
| [Src/MergeApp.h](engine/Src/MergeApp.h) | Declares services the engine expects its host application to provide. |
| [Src/MovedBlocks.cpp](engine/Src/MovedBlocks.cpp) | Detects moved blocks and limits matching to valid lines in both files. |
| [Src/MovedLines.h](engine/Src/MovedLines.h), [Src/MovedLines.cpp](engine/Src/MovedLines.cpp) | Maps matched moved lines between the two sides of a comparison. |
| [Src/OptionsCustomColors.h](engine/Src/OptionsCustomColors.h), [Src/OptionsCustomColors.cpp](engine/Src/OptionsCustomColors.cpp) | Loads and saves custom colors through the engine’s options manager. |
| [Src/OptionsDef.h](engine/Src/OptionsDef.h) | Defines the names used to store engine options. |
| [Src/OptionsDiffColors.h](engine/Src/OptionsDiffColors.h), [Src/OptionsDiffColors.cpp](engine/Src/OptionsDiffColors.cpp) | Manages colors for differences in file views. |
| [Src/OptionsDirColors.h](engine/Src/OptionsDirColors.h), [Src/OptionsDirColors.cpp](engine/Src/OptionsDirColors.cpp) | Manages colors for folder comparison results. |
| [Src/OptionsEditorSyntax.h](engine/Src/OptionsEditorSyntax.h), [Src/OptionsEditorSyntax.cpp](engine/Src/OptionsEditorSyntax.cpp) | Manages the file extensions associated with syntax definitions. |
| [Src/OptionsProject.h](engine/Src/OptionsProject.h), [Src/OptionsProject.cpp](engine/Src/OptionsProject.cpp) | Controls which settings a WinMerge project loads and saves. |
| [Src/OptionsSyntaxColors.h](engine/Src/OptionsSyntaxColors.h), [Src/OptionsSyntaxColors.cpp](engine/Src/OptionsSyntaxColors.cpp) | Reads and writes syntax-highlighting colors. |
| [Src/PatchHTML.h](engine/Src/PatchHTML.h), [Src/PatchHTML.cpp](engine/Src/PatchHTML.cpp) | Writes HTML output for differences and their enclosing document. |
| [Src/pch.h](engine/Src/pch.h) | Collects common includes for engine sources. |
| [Src/PropertySystem.h](engine/Src/PropertySystem.h) | Declares property lookups and values used by the engine. |
| [Src/RenameMoveDetection.h](engine/Src/RenameMoveDetection.h), [Src/RenameMoveDetection.cpp](engine/Src/RenameMoveDetection.cpp) | Detects renamed or moved items during folder comparison. |
| [Src/stringdiffs.h](engine/Src/stringdiffs.h), [Src/stringdiffs.cpp](engine/Src/stringdiffs.cpp) | Computes inline differences between strings at word or byte granularity. |
| [Src/stringdiffsi.h](engine/Src/stringdiffsi.h) | Declares internal data structures for inline string matching. |
| [Src/SubstitutionFiltersList.h](engine/Src/SubstitutionFiltersList.h), [Src/SubstitutionFiltersList.cpp](engine/Src/SubstitutionFiltersList.cpp) | Stores editable substitution filter definitions. |
| [Src/SubstitutionList.h](engine/Src/SubstitutionList.h), [Src/SubstitutionList.cpp](engine/Src/SubstitutionList.cpp) | Compiles and applies substitution rules to compared text. |
| [Src/SyntaxParserHelper.h](engine/Src/SyntaxParserHelper.h), [Src/SyntaxParserHelper.cpp](engine/Src/SyntaxParserHelper.cpp) | Uses syntax parsers to identify and filter comments by line. |
| [Src/TableProps.h](engine/Src/TableProps.h) | Defines delimited-table parsing properties used by file comparisons and filters. |
| [Src/TempFile.h](engine/Src/TempFile.h), [Src/TempFile.cpp](engine/Src/TempFile.cpp) | Owns temporary files or directories and handles their cleanup. |
| [Src/TFile.h](engine/Src/TFile.h) | Adapts Poco file operations and path access for the engine. |
| [Src/TreeSitterParser.h](engine/Src/TreeSitterParser.h), [Src/TreeSitterParser.cpp](engine/Src/TreeSitterParser.cpp) | Loads Tree-sitter grammars and uses their queries for highlighting and comment detection. |
| [Src/Win_VersionHelper.h](engine/Src/Win_VersionHelper.h) | Provides runtime checks for Windows versions. |
| [Src/xdiff_gnudiff_compat.h](engine/Src/xdiff_gnudiff_compat.h), [Src/xdiff_gnudiff_compat.cpp](engine/Src/xdiff_gnudiff_compat.cpp) | Translates xdiff results into GNU diff change structures for the engine. |
| [TreeSitterGrammars.cmake](engine/TreeSitterGrammars.cmake) | Pins grammar archives and checksums, builds the modules, and stages queries and licenses. Accepts a local distfile directory. |

### Engine utilities and comparison backends

| Files in `engine/Src/` | Purpose |
| --- | --- |
| [Common/charsets.h](engine/Src/Common/charsets.h), [Common/charsets.c](engine/Src/Common/charsets.c) | Maps character set names and identifiers. |
| [Common/cio.h](engine/Src/Common/cio.h), [Common/cio.cpp](engine/Src/Common/cio.cpp) | Wraps low-level file input and output for engine callers. |
| [Common/Concurrent.h](engine/Src/Common/Concurrent.h), [Common/Concurrent.cpp](engine/Src/Common/Concurrent.cpp) | Provides task creation and thread-management helpers for the imported code. |
| [Common/coretools.h](engine/Src/Common/coretools.h), [Common/coretools.cpp](engine/Src/Common/coretools.cpp) | Provides the bounded line-length helper used by the engine. |
| [Common/DebugNew.h](engine/Src/Common/DebugNew.h) | Declares debug allocation hooks used by imported engine code. |
| [Common/Environment.h](engine/Src/Common/Environment.h), [Common/Environment.cpp](engine/Src/Common/Environment.cpp) | Declares environment and program-path helpers and supplies their Windows implementation. |
| [Common/ExConverter.h](engine/Src/Common/ExConverter.h), [Common/ExConverter.cpp](engine/Src/Common/ExConverter.cpp) | Declares encoding conversion services and supplies their Windows implementation. |
| [Common/IniOptionsMgr.h](engine/Src/Common/IniOptionsMgr.h), [Common/IniOptionsMgr.cpp](engine/Src/Common/IniOptionsMgr.cpp) | Implements an INI-backed options manager. |
| [Common/locality.h](engine/Src/Common/locality.h), [Common/locality.cpp](engine/Src/Common/locality.cpp) | Declares locale formatting helpers and supplies their Windows implementation. |
| [Common/OptionsMgr.h](engine/Src/Common/OptionsMgr.h), [Common/OptionsMgr.cpp](engine/Src/Common/OptionsMgr.cpp) | Defines the options manager, stored values, defaults, and lookup operations. |
| [Common/PathContext.h](engine/Src/Common/PathContext.h), [Common/PathContext.cpp](engine/Src/Common/PathContext.cpp) | Keeps the set of paths participating in a comparison. |
| [Common/paths.h](engine/Src/Common/paths.h), [Common/paths.cpp](engine/Src/Common/paths.cpp) | Declares path operations and supplies their Windows implementation. |
| [Common/ScopeExit.h](engine/Src/Common/ScopeExit.h) | Runs a cleanup action when a C++ scope ends. |
| [Common/unicoder.h](engine/Src/Common/unicoder.h), [Common/unicoder.cpp](engine/Src/Common/unicoder.cpp) | Converts between character encodings and handles Unicode byte sequences. |
| [Common/UnicodeString.h](engine/Src/Common/UnicodeString.h), [Common/UnicodeString.cpp](engine/Src/Common/UnicodeString.cpp) | Provides engine string types, formatting, and operations on them. |
| [Common/UniFile.h](engine/Src/Common/UniFile.h), [Common/UniFile.cpp](engine/Src/Common/UniFile.cpp) | Reads and writes text files with explicit encodings. |
| [Common/varprop.h](engine/Src/Common/varprop.h), [Common/varprop.cpp](engine/Src/Common/varprop.cpp) | Stores typed variant values used by options and properties. |
| [Common/VersionInfo.h](engine/Src/Common/VersionInfo.h) | Declares access to file version resources. |
| [CompareEngines/BinaryCompare.h](engine/Src/CompareEngines/BinaryCompare.h), [CompareEngines/BinaryCompare.cpp](engine/Src/CompareEngines/BinaryCompare.cpp) | Compares files as binary data for folder results. |
| [CompareEngines/ByteComparator.h](engine/Src/CompareEngines/ByteComparator.h), [CompareEngines/ByteComparator.cpp](engine/Src/CompareEngines/ByteComparator.cpp) | Compares buffers for the quick-contents method with the selected ignore rules. |
| [CompareEngines/ByteCompare.h](engine/Src/CompareEngines/ByteCompare.h), [CompareEngines/ByteCompare.cpp](engine/Src/CompareEngines/ByteCompare.cpp) | Runs the quick byte-oriented file comparison. |
| [CompareEngines/ExistenceCompare.h](engine/Src/CompareEngines/ExistenceCompare.h), [CompareEngines/ExistenceCompare.cpp](engine/Src/CompareEngines/ExistenceCompare.cpp) | Classifies items by their presence across comparison sides. |
| [CompareEngines/FullQuickCompare.h](engine/Src/CompareEngines/FullQuickCompare.h), [CompareEngines/FullQuickCompare.cpp](engine/Src/CompareEngines/FullQuickCompare.cpp) | Runs the full-contents file comparison for folder results. |
| [CompareEngines/ImageCompare.h](engine/Src/CompareEngines/ImageCompare.h) | Declares the image comparator used by folder comparisons. |
| [CompareEngines/TimeSizeCompare.h](engine/Src/CompareEngines/TimeSizeCompare.h), [CompareEngines/TimeSizeCompare.cpp](engine/Src/CompareEngines/TimeSizeCompare.cpp) | Compares file timestamps, sizes, or both. |
| [CompareEngines/Wrap_DiffUtils.h](engine/Src/CompareEngines/Wrap_DiffUtils.h), [CompareEngines/Wrap_DiffUtils.cpp](engine/Src/CompareEngines/Wrap_DiffUtils.cpp) | Adapts GNU diffutils to the folder comparison engine. |
| [FilterEngine/FileContentRef.h](engine/Src/FilterEngine/FileContentRef.h), [FilterEngine/FileContentRef.cpp](engine/Src/FilterEngine/FileContentRef.cpp) | Exposes file content and file metadata to filter expressions. |
| [FilterEngine/FilterError.h](engine/Src/FilterEngine/FilterError.h) | Defines error codes for parsing and evaluating filters. |
| [FilterEngine/FilterExpression.h](engine/Src/FilterEngine/FilterExpression.h), [FilterEngine/FilterExpression.cpp](engine/Src/FilterEngine/FilterExpression.cpp) | Parses and evaluates the filter expression language. |
| [FilterEngine/FilterExpressionNodes.h](engine/Src/FilterEngine/FilterExpressionNodes.h), [FilterEngine/FilterExpressionNodes.cpp](engine/Src/FilterEngine/FilterExpressionNodes.cpp) | Evaluates expression nodes and built-in operations, including date and time handling. |
| [FilterEngine/FilterLexer.h](engine/Src/FilterEngine/FilterLexer.h) | Declares the tokenizer for filter expressions. |
| [FilterEngine/FilterLexer.re](engine/Src/FilterEngine/FilterLexer.re) | Provides the re2c rules that generate the tokenizer. |
| [FilterEngine/FilterParser.cpp](engine/Src/FilterEngine/FilterParser.cpp) | Compiles the filter parser by including the Lemon-generated C source. |
| [FilterEngine/FilterParser.h](engine/Src/FilterEngine/FilterParser.h) | Lists token identifiers for the filter grammar. |
| [FilterEngine/FilterParser.out](engine/Src/FilterEngine/FilterParser.out) | Records Lemon’s parse states and actions for the grammar. |
| [FilterEngine/FilterParser.y](engine/Src/FilterEngine/FilterParser.y) | Defines the Lemon grammar and reductions for filter expressions. |
| [FilterEngine/FolderStats.h](engine/Src/FilterEngine/FolderStats.h), [FilterEngine/FolderStats.cpp](engine/Src/FilterEngine/FolderStats.cpp) | Collects file and directory statistics for expressions. |
| [FilterEngine/FunctionNodeProperty.cpp](engine/Src/FilterEngine/FunctionNodeProperty.cpp) | Implements property functions used in the filter expression tree. |
| [FilterEngine/ILineDataProvider.h](engine/Src/FilterEngine/ILineDataProvider.h) | Defines how filter expressions access lines and their flags. |
| [FilterEngine/ReplaceList.h](engine/Src/FilterEngine/ReplaceList.h), [FilterEngine/ReplaceList.cpp](engine/Src/FilterEngine/ReplaceList.cpp) | Loads plain and regular-expression replacement lists for filter expressions. |

### POSIX compatibility

| Files in `engine/ports/` | Purpose |
| --- | --- |
| [debug_new.cpp](engine/ports/debug_new.cpp) | Maps upstream debug allocation operators to the standard allocator. |
| [environment_posix.cpp](engine/ports/environment_posix.cpp) | Finds executable and temporary paths on POSIX systems, including native BSD executable discovery. |
| [exconverter_icu.cpp](engine/ports/exconverter_icu.cpp) | Implements character-set detection and code-page conversion through ICU. |
| [file_transform_posix.cpp](engine/ports/file_transform_posix.cpp) | Resolves file-transform pipelines and implements built-in line-expression transformations on POSIX. |
| [image_compare_hook.h](engine/ports/image_compare_hook.h) | Declares how the application registers an image comparator with the Qt-free engine. |
| [image_compare_stub.cpp](engine/ports/image_compare_stub.cpp) | Dispatches folder image comparisons through the registered image backend. |
| [imgmerge/image.hpp](engine/ports/imgmerge/image.hpp) | Adapts QImage to WinIMerge’s pixel-buffer and image manipulation interfaces. |
| [imgmerge/ImageWriters.hpp](engine/ports/imgmerge/ImageWriters.hpp) | Writes animated GIF and multipage TIFF images for the merge view. |
| [imgmerge/ImgConverter.hpp](engine/ports/imgmerge/ImgConverter.hpp) | Renders PDF pages and SVG inputs through available Qt image plugins. |
| [io.h](engine/ports/io.h) | Adapts the low-level MSVC file I/O header for POSIX builds. |
| [lm_icu.h](engine/ports/lm_icu.h) | Declares shared ICU conversion helpers used in the portability layer. |
| [lm_utf8_break.h](engine/ports/lm_utf8_break.h) | Provides a UTF-8 character-break iterator for inline text comparisons. |
| [locality_posix.cpp](engine/ports/locality_posix.cpp) | Implements locale-specific formatting through the POSIX locale facilities. |
| [merge_app_posix.cpp](engine/ports/merge_app_posix.cpp) | Supplies host application and translation services expected by the imported engine. |
| [normalize_icu.cpp](engine/ports/normalize_icu.cpp) | Implements Unicode normalization using ICU. |
| [options_global.h](engine/ports/options_global.h), [options_global.cpp](engine/ports/options_global.cpp) | Connects the host-provided options manager to engine code. |
| [paths_posix.cpp](engine/ports/paths_posix.cpp) | Implements path handling and filesystem operations on POSIX systems. |
| [posix_compat.h](engine/ports/posix_compat.h) | Defines compatibility types, macros, and small functions for imported engine sources on POSIX. |
| [property_system_posix.cpp](engine/ports/property_system_posix.cpp) | Supplies the POSIX stub for Windows shell property lookups. |
| [StdAfx.h](engine/ports/StdAfx.h) | Supplies the standard includes expected by Crystal Edit’s MFC-style precompiled header. |
| [table_props_hook.h](engine/ports/table_props_hook.h) | Declares how the Qt application supplies table properties to the engine. |
| [table_props_posix.cpp](engine/ports/table_props_posix.cpp) | Obtains table layout options through the registered application callback. |
| [tchar.h](engine/ports/tchar.h) | Maps Microsoft generic-text types and operations to the portable character layer. |
| [win_codepage.cpp](engine/ports/win_codepage.cpp) | Emulates the Win32 code-page conversion interfaces on POSIX. |
| [win_ini.cpp](engine/ports/win_ini.cpp) | Provides Win32-style INI operations used to export engine settings on POSIX. |
| [windows.h](engine/ports/windows.h) | Provides the Windows color types and constants needed by the imported color settings on POSIX. |

### GNU diff and xdiff

WinMerge uses the GNU diff sources for line comparison and patch output. The xdiff library supplies additional algorithms, including patience and histogram.

| Files in `engine/` | Purpose |
| --- | --- |
| [Externals/xdiff/COPYING](engine/Externals/xdiff/COPYING) | Contains the license distributed with the xdiff sources. |
| [Externals/xdiff/xdiff.h](engine/Externals/xdiff/xdiff.h) | Declares the public xdiff comparison and merge interfaces. |
| [Externals/xdiff/xdiffi.h](engine/Externals/xdiff/xdiffi.h), [Externals/xdiff/xdiffi.c](engine/Externals/xdiff/xdiffi.c) | Runs the core line diff algorithm and produces change scripts. |
| [Externals/xdiff/xemit.h](engine/Externals/xdiff/xemit.h), [Externals/xdiff/xemit.c](engine/Externals/xdiff/xemit.c) | Emits change hunks and context from xdiff results. |
| [Externals/xdiff/xhistogram.c](engine/Externals/xdiff/xhistogram.c) | Implements the histogram diff algorithm. |
| [Externals/xdiff/xinclude.h](engine/Externals/xdiff/xinclude.h) | Collects internal headers for xdiff’s C modules. |
| [Externals/xdiff/xmacros.h](engine/Externals/xdiff/xmacros.h) | Defines shared macros for the xdiff implementation. |
| [Externals/xdiff/xmerge.c](engine/Externals/xdiff/xmerge.c) | Combines change scripts for a three-way merge. |
| [Externals/xdiff/xnone.c](engine/Externals/xdiff/xnone.c) | Compares corresponding lines directly in the engine’s no-alignment mode. |
| [Externals/xdiff/xpatience.c](engine/Externals/xdiff/xpatience.c) | Implements the patience diff algorithm. |
| [Externals/xdiff/xprepare.h](engine/Externals/xdiff/xprepare.h), [Externals/xdiff/xprepare.c](engine/Externals/xdiff/xprepare.c) | Prepares files and line records for comparison. |
| [Externals/xdiff/xtypes.h](engine/Externals/xdiff/xtypes.h) | Defines internal file, record, and comparison types. |
| [Externals/xdiff/xutils.h](engine/Externals/xdiff/xutils.h), [Externals/xdiff/xutils.c](engine/Externals/xdiff/xutils.c) | Provides shared hashing, line matching, and buffer utilities. |
| [Src/diffutils/config.h](engine/Src/diffutils/config.h) | Supplies the bundled feature configuration for GNU diff. |
| [Src/diffutils/GnuVersion.c](engine/Src/diffutils/GnuVersion.c) | Defines the version string of the bundled GNU diff code. |
| [Src/diffutils/lib/cmpbuf.h](engine/Src/diffutils/lib/cmpbuf.h), [Src/diffutils/lib/cmpbuf.c](engine/Src/diffutils/lib/cmpbuf.c) | Calculates a common buffer size for two input streams. |
| [Src/diffutils/src/analyze.c](engine/Src/diffutils/src/analyze.c) | Computes edit scripts and change boundaries between line sequences. |
| [Src/diffutils/src/context.c](engine/Src/diffutils/src/context.c) | Emits context and unified diff output. |
| [Src/diffutils/src/Diff.cpp](engine/Src/diffutils/src/Diff.cpp) | Contains the adapted GNU diff entry logic used by WinMerge. |
| [Src/diffutils/src/diff.h](engine/Src/diffutils/src/diff.h) | Declares the GNU diff structures, options, and functions shared by its modules. |
| [Src/diffutils/src/ed.c](engine/Src/diffutils/src/ed.c) | Writes changes as ed scripts. |
| [Src/diffutils/src/ifdef.c](engine/Src/diffutils/src/ifdef.c) | Writes merged differences with conditional sections. |
| [Src/diffutils/src/io.c](engine/Src/diffutils/src/io.c) | Reads files and prepares line buffers for comparison. |
| [Src/diffutils/src/mystat.cpp](engine/Src/diffutils/src/mystat.cpp) | Provides the bundled Windows file-status compatibility implementation. |
| [Src/diffutils/src/normal.c](engine/Src/diffutils/src/normal.c) | Writes traditional normal-format diff output. |
| [Src/diffutils/src/side.c](engine/Src/diffutils/src/side.c) | Writes side-by-side diff output. |
| [Src/diffutils/src/system.h](engine/Src/diffutils/src/system.h) | Provides system compatibility definitions for the bundled diff sources. |
| [Src/diffutils/src/util.c](engine/Src/diffutils/src/util.c) | Supplies shared output, change-script, and diagnostic helpers. |

### Crystal Edit

The built-in highlighter uses these language definitions, line parsers, keyword helpers, and text utilities.

| Files in `engine/Externals/crystaledit/editlib/` | Purpose |
| --- | --- |
| [cecolor.h](engine/Externals/crystaledit/editlib/cecolor.h) | Represents and manipulates RGB colors for Crystal Edit. |
| [cepoint.h](engine/Externals/crystaledit/editlib/cepoint.h) | Provides the two-coordinate point type used by Crystal Edit. |
| [CrystalLineSyntaxParser.h](engine/Externals/crystaledit/editlib/CrystalLineSyntaxParser.h), [CrystalLineSyntaxParser.cpp](engine/Externals/crystaledit/editlib/CrystalLineSyntaxParser.cpp) | Adapts the built-in line parsers to the syntax parser interface. |
| [ISyntaxParser.h](engine/Externals/crystaledit/editlib/ISyntaxParser.h) | Defines the parser and parser-factory interfaces. |
| [ITextBuffer.h](engine/Externals/crystaledit/editlib/ITextBuffer.h) | Declares the text-buffer interface used by the syntax parsers. |
| [parsers/abap.cpp](engine/Externals/crystaledit/editlib/parsers/abap.cpp) | Tokenizes ABAP lines for the built-in syntax highlighter. |
| [parsers/abl.cpp](engine/Externals/crystaledit/editlib/parsers/abl.cpp) | Tokenizes Progress ABL lines for the built-in syntax highlighter. |
| [parsers/ada.cpp](engine/Externals/crystaledit/editlib/parsers/ada.cpp) | Tokenizes Ada lines for the built-in syntax highlighter. |
| [parsers/asp.cpp](engine/Externals/crystaledit/editlib/parsers/asp.cpp) | Tokenizes ASP lines for the built-in syntax highlighter. |
| [parsers/autoit.cpp](engine/Externals/crystaledit/editlib/parsers/autoit.cpp) | Tokenizes AutoIt lines for the built-in syntax highlighter. |
| [parsers/basic.cpp](engine/Externals/crystaledit/editlib/parsers/basic.cpp) | Tokenizes BASIC lines for the built-in syntax highlighter. |
| [parsers/batch.cpp](engine/Externals/crystaledit/editlib/parsers/batch.cpp) | Tokenizes Windows batch lines for the built-in syntax highlighter. |
| [parsers/cobol.cpp](engine/Externals/crystaledit/editlib/parsers/cobol.cpp) | Parses COBOL source for syntax coloring. |
| [parsers/cplusplus.cpp](engine/Externals/crystaledit/editlib/parsers/cplusplus.cpp) | Tokenizes C and C++ lines for the built-in syntax highlighter. |
| [parsers/crystallineparser.h](engine/Externals/crystaledit/editlib/parsers/crystallineparser.h) | Declares the built-in line parsers, shared keyword helpers, and parsing state. |
| [parsers/csharp.cpp](engine/Externals/crystaledit/editlib/parsers/csharp.cpp) | Tokenizes C# lines for the built-in syntax highlighter. |
| [parsers/css.cpp](engine/Externals/crystaledit/editlib/parsers/css.cpp) | Tokenizes CSS lines for the built-in syntax highlighter. |
| [parsers/dcl.cpp](engine/Externals/crystaledit/editlib/parsers/dcl.cpp) | Tokenizes DCL lines for the built-in syntax highlighter. |
| [parsers/dlang.cpp](engine/Externals/crystaledit/editlib/parsers/dlang.cpp) | Tokenizes D lines for the built-in syntax highlighter. |
| [parsers/fortran.cpp](engine/Externals/crystaledit/editlib/parsers/fortran.cpp) | Tokenizes Fortran lines for the built-in syntax highlighter. |
| [parsers/fsharp.cpp](engine/Externals/crystaledit/editlib/parsers/fsharp.cpp) | Tokenizes F# lines for the built-in syntax highlighter. |
| [parsers/go.cpp](engine/Externals/crystaledit/editlib/parsers/go.cpp) | Tokenizes Go lines for the built-in syntax highlighter. |
| [parsers/html.cpp](engine/Externals/crystaledit/editlib/parsers/html.cpp) | Tokenizes HTML lines for the built-in syntax highlighter. |
| [parsers/ini.cpp](engine/Externals/crystaledit/editlib/parsers/ini.cpp) | Tokenizes INI lines for the built-in syntax highlighter. |
| [parsers/innosetup.cpp](engine/Externals/crystaledit/editlib/parsers/innosetup.cpp) | Tokenizes Inno Setup lines for the built-in syntax highlighter. |
| [parsers/is.cpp](engine/Externals/crystaledit/editlib/parsers/is.cpp) | Tokenizes InstallShield lines for the built-in syntax highlighter. |
| [parsers/isx.cpp](engine/Externals/crystaledit/editlib/parsers/isx.cpp) | Supplies shared keyword lookup and HTML keyword tables used by the line parsers. |
| [parsers/java.cpp](engine/Externals/crystaledit/editlib/parsers/java.cpp) | Tokenizes Java lines for the built-in syntax highlighter. |
| [parsers/javascript.cpp](engine/Externals/crystaledit/editlib/parsers/javascript.cpp) | Tokenizes JavaScript lines for the built-in syntax highlighter. |
| [parsers/lisp.cpp](engine/Externals/crystaledit/editlib/parsers/lisp.cpp) | Tokenizes AutoLISP lines for the built-in syntax highlighter. |
| [parsers/lua.cpp](engine/Externals/crystaledit/editlib/parsers/lua.cpp) | Tokenizes Lua lines for the built-in syntax highlighter. |
| [parsers/matlab.cpp](engine/Externals/crystaledit/editlib/parsers/matlab.cpp) | Tokenizes MATLAB lines for the built-in syntax highlighter. |
| [parsers/nsis.cpp](engine/Externals/crystaledit/editlib/parsers/nsis.cpp) | Tokenizes NSIS lines for the built-in syntax highlighter. |
| [parsers/pascal.cpp](engine/Externals/crystaledit/editlib/parsers/pascal.cpp) | Tokenizes Pascal lines for the built-in syntax highlighter. |
| [parsers/perl.cpp](engine/Externals/crystaledit/editlib/parsers/perl.cpp) | Tokenizes Perl lines for the built-in syntax highlighter. |
| [parsers/php.cpp](engine/Externals/crystaledit/editlib/parsers/php.cpp) | Tokenizes PHP lines for the built-in syntax highlighter. |
| [parsers/plain.cpp](engine/Externals/crystaledit/editlib/parsers/plain.cpp) | Tokenizes plain text lines for the built-in syntax highlighter. |
| [parsers/po.cpp](engine/Externals/crystaledit/editlib/parsers/po.cpp) | Tokenizes gettext PO lines for the built-in syntax highlighter. |
| [parsers/powershell.cpp](engine/Externals/crystaledit/editlib/parsers/powershell.cpp) | Tokenizes PowerShell lines for the built-in syntax highlighter. |
| [parsers/python.cpp](engine/Externals/crystaledit/editlib/parsers/python.cpp) | Tokenizes Python lines for the built-in syntax highlighter. |
| [parsers/rexx.cpp](engine/Externals/crystaledit/editlib/parsers/rexx.cpp) | Tokenizes Rexx lines for the built-in syntax highlighter. |
| [parsers/rsrc.cpp](engine/Externals/crystaledit/editlib/parsers/rsrc.cpp) | Tokenizes Windows resource script lines for the built-in syntax highlighter. |
| [parsers/ruby.cpp](engine/Externals/crystaledit/editlib/parsers/ruby.cpp) | Tokenizes Ruby lines for the built-in syntax highlighter. |
| [parsers/rust.cpp](engine/Externals/crystaledit/editlib/parsers/rust.cpp) | Tokenizes Rust lines for the built-in syntax highlighter. |
| [parsers/sgml.cpp](engine/Externals/crystaledit/editlib/parsers/sgml.cpp) | Tokenizes SGML lines for the built-in syntax highlighter. |
| [parsers/sh.cpp](engine/Externals/crystaledit/editlib/parsers/sh.cpp) | Tokenizes shell script lines for the built-in syntax highlighter. |
| [parsers/siod.cpp](engine/Externals/crystaledit/editlib/parsers/siod.cpp) | Tokenizes SIOD Scheme lines for the built-in syntax highlighter. |
| [parsers/smarty.cpp](engine/Externals/crystaledit/editlib/parsers/smarty.cpp) | Tokenizes Smarty lines for the built-in syntax highlighter. |
| [parsers/sql.cpp](engine/Externals/crystaledit/editlib/parsers/sql.cpp) | Tokenizes SQL lines for the built-in syntax highlighter. |
| [parsers/tcl.cpp](engine/Externals/crystaledit/editlib/parsers/tcl.cpp) | Tokenizes Tcl lines for the built-in syntax highlighter. |
| [parsers/tex.cpp](engine/Externals/crystaledit/editlib/parsers/tex.cpp) | Tokenizes TeX lines for the built-in syntax highlighter. |
| [parsers/verilog.cpp](engine/Externals/crystaledit/editlib/parsers/verilog.cpp) | Tokenizes Verilog lines for the built-in syntax highlighter. |
| [parsers/vhdl.cpp](engine/Externals/crystaledit/editlib/parsers/vhdl.cpp) | Tokenizes VHDL lines for the built-in syntax highlighter. |
| [parsers/xml.cpp](engine/Externals/crystaledit/editlib/parsers/xml.cpp) | Tokenizes XML lines for the built-in syntax highlighter. |
| [SyntaxColors.h](engine/Externals/crystaledit/editlib/SyntaxColors.h), [SyntaxColors.cpp](engine/Externals/crystaledit/editlib/SyntaxColors.cpp) | Defines syntax color indices and their default colors. |
| [SyntaxParserRegistry.h](engine/Externals/crystaledit/editlib/SyntaxParserRegistry.h), [SyntaxParserRegistry.cpp](engine/Externals/crystaledit/editlib/SyntaxParserRegistry.cpp) | Registers parser factories and selects a parser for a language. |
| [TextDefinition.h](engine/Externals/crystaledit/editlib/TextDefinition.h), [TextDefinition.cpp](engine/Externals/crystaledit/editlib/TextDefinition.cpp) | Maps file extensions to built-in languages, comment delimiters, and editing options. |
| [utils/ctchar.h](engine/Externals/crystaledit/editlib/utils/ctchar.h) | Defines portable text character types and string operations. |
| [utils/fpattern.h](engine/Externals/crystaledit/editlib/utils/fpattern.h), [utils/fpattern.cpp](engine/Externals/crystaledit/editlib/utils/fpattern.cpp) | Matches filename patterns for the built-in syntax definitions. |
| [utils/icu.hpp](engine/Externals/crystaledit/editlib/utils/icu.hpp), [utils/icu.cpp](engine/Externals/crystaledit/editlib/utils/icu.cpp) | Wraps ICU character classification and text-break iterators for the editor. |
| [utils/icucharbrkbinrules.h](engine/Externals/crystaledit/editlib/utils/icucharbrkbinrules.h) | Contains compiled ICU character-break rules. |
| [utils/icurules.h](engine/Externals/crystaledit/editlib/utils/icurules.h) | Contains the source text of the editor’s custom ICU break rules. |
| [utils/icuwordbrkbinrules.h](engine/Externals/crystaledit/editlib/utils/icuwordbrkbinrules.h) | Contains compiled ICU word-break rules. |
| [utils/string_util.h](engine/Externals/crystaledit/editlib/utils/string_util.h), [utils/string_util.cpp](engine/Externals/crystaledit/editlib/utils/string_util.cpp) | Provides string helpers used by Crystal Edit’s built-in parsers. |

### Tree-sitter and WinIMerge

The vendored Tree-sitter runtime loads grammars built from pinned sources. WinIMerge supplies the image diff and merge algorithms that the Qt-backed image wrappers call.

| Files in `engine/Externals/` | Purpose |
| --- | --- |
| [tree-sitter-grammars/custom_queries/c-highlights.scm](engine/Externals/tree-sitter-grammars/custom_queries/c-highlights.scm) | Overrides the C grammar’s default highlights with WinMerge’s query. |
| [tree-sitter-grammars/custom_queries/cpp-highlights.scm](engine/Externals/tree-sitter-grammars/custom_queries/cpp-highlights.scm) | Overrides the C++ grammar’s default highlights with WinMerge’s query. |
| [tree-sitter/lib/include/tree_sitter/api.h](engine/Externals/tree-sitter/lib/include/tree_sitter/api.h) | Declares Tree-sitter’s public C API. |
| [tree-sitter/lib/src/alloc.h](engine/Externals/tree-sitter/lib/src/alloc.h), [tree-sitter/lib/src/alloc.c](engine/Externals/tree-sitter/lib/src/alloc.c) | Supplies the runtime’s allocation functions and allocator hooks. |
| [tree-sitter/lib/src/array.h](engine/Externals/tree-sitter/lib/src/array.h) | Defines the runtime’s dynamic-array operations. |
| [tree-sitter/lib/src/atomic.h](engine/Externals/tree-sitter/lib/src/atomic.h) | Implements atomic operations for the supported host compilers. |
| [tree-sitter/lib/src/clock.h](engine/Externals/tree-sitter/lib/src/clock.h) | Defines the timing primitives used by the parser. |
| [tree-sitter/lib/src/error_costs.h](engine/Externals/tree-sitter/lib/src/error_costs.h) | Defines the costs used to compare error-recovery choices. |
| [tree-sitter/lib/src/get_changed_ranges.h](engine/Externals/tree-sitter/lib/src/get_changed_ranges.h), [tree-sitter/lib/src/get_changed_ranges.c](engine/Externals/tree-sitter/lib/src/get_changed_ranges.c) | Finds source ranges that changed between two syntax trees. |
| [tree-sitter/lib/src/host.h](engine/Externals/tree-sitter/lib/src/host.h) | Determines host byte order and pointer size for the runtime. |
| [tree-sitter/lib/src/language.h](engine/Externals/tree-sitter/lib/src/language.h), [tree-sitter/lib/src/language.c](engine/Externals/tree-sitter/lib/src/language.c) | Implements access to language symbols, metadata, and parse tables. |
| [tree-sitter/lib/src/length.h](engine/Externals/tree-sitter/lib/src/length.h) | Represents source spans in bytes and row/column extents. |
| [tree-sitter/lib/src/lexer.h](engine/Externals/tree-sitter/lib/src/lexer.h), [tree-sitter/lib/src/lexer.c](engine/Externals/tree-sitter/lib/src/lexer.c) | Reads source input and advances the lexer position. |
| [tree-sitter/lib/src/lib.c](engine/Externals/tree-sitter/lib/src/lib.c) | Builds the runtime from one C translation unit by including its implementation modules. |
| [tree-sitter/lib/src/node.c](engine/Externals/tree-sitter/lib/src/node.c) | Implements queries and navigation on individual syntax tree nodes. |
| [tree-sitter/lib/src/parser.c](engine/Externals/tree-sitter/lib/src/parser.c) | Drives parsing, incremental reuse, and error recovery. |
| [tree-sitter/lib/src/parser.h](engine/Externals/tree-sitter/lib/src/parser.h) | Defines the language tables, lexer interfaces, and macros used by generated parsers. |
| [tree-sitter/lib/src/point.h](engine/Externals/tree-sitter/lib/src/point.h) | Provides row and column arithmetic for source positions. |
| [tree-sitter/lib/src/portable/endian.h](engine/Externals/tree-sitter/lib/src/portable/endian.h) | Supplies portable byte-order helpers. |
| [tree-sitter/lib/src/query.c](engine/Externals/tree-sitter/lib/src/query.c) | Compiles and executes structural queries over syntax trees. |
| [tree-sitter/lib/src/reduce_action.h](engine/Externals/tree-sitter/lib/src/reduce_action.h) | Holds the data for parser reduction actions. |
| [tree-sitter/lib/src/reusable_node.h](engine/Externals/tree-sitter/lib/src/reusable_node.h) | Tracks previously parsed nodes available for incremental reuse. |
| [tree-sitter/lib/src/stack.h](engine/Externals/tree-sitter/lib/src/stack.h), [tree-sitter/lib/src/stack.c](engine/Externals/tree-sitter/lib/src/stack.c) | Maintains branching parse stacks and their versions. |
| [tree-sitter/lib/src/subtree.h](engine/Externals/tree-sitter/lib/src/subtree.h), [tree-sitter/lib/src/subtree.c](engine/Externals/tree-sitter/lib/src/subtree.c) | Stores and manages the internal syntax subtree representation. |
| [tree-sitter/lib/src/tree.h](engine/Externals/tree-sitter/lib/src/tree.h), [tree-sitter/lib/src/tree.c](engine/Externals/tree-sitter/lib/src/tree.c) | Manages complete syntax trees, their roots, edits, and lifetimes. |
| [tree-sitter/lib/src/tree_cursor.h](engine/Externals/tree-sitter/lib/src/tree_cursor.h), [tree-sitter/lib/src/tree_cursor.c](engine/Externals/tree-sitter/lib/src/tree_cursor.c) | Traverses syntax trees with a stateful cursor. |
| [tree-sitter/lib/src/ts_assert.h](engine/Externals/tree-sitter/lib/src/ts_assert.h) | Defines the runtime’s assertion macro. |
| [tree-sitter/lib/src/unicode.h](engine/Externals/tree-sitter/lib/src/unicode.h) | Decodes Unicode input for the runtime’s lexer. |
| [tree-sitter/lib/src/unicode/ICU_SHA](engine/Externals/tree-sitter/lib/src/unicode/ICU_SHA) | Identifies the ICU Git revision used for these headers. |
| [tree-sitter/lib/src/unicode/LICENSE](engine/Externals/tree-sitter/lib/src/unicode/LICENSE) | Contains the license for the vendored ICU subset. |
| [tree-sitter/lib/src/unicode/ptypes.h](engine/Externals/tree-sitter/lib/src/unicode/ptypes.h), [tree-sitter/lib/src/unicode/urename.h](engine/Externals/tree-sitter/lib/src/unicode/urename.h), [tree-sitter/lib/src/unicode/utf.h](engine/Externals/tree-sitter/lib/src/unicode/utf.h) | Empty compatibility include required by the selected ICU headers. |
| [tree-sitter/lib/src/unicode/README.md](engine/Externals/tree-sitter/lib/src/unicode/README.md) | Lists the copied and placeholder headers and explains how to update them. |
| [tree-sitter/lib/src/unicode/umachine.h](engine/Externals/tree-sitter/lib/src/unicode/umachine.h) | Defines foundational ICU machine types and configuration macros. |
| [tree-sitter/lib/src/unicode/utf16.h](engine/Externals/tree-sitter/lib/src/unicode/utf16.h) | Provides ICU macros for handling UTF-16 code units and surrogate pairs. |
| [tree-sitter/lib/src/unicode/utf8.h](engine/Externals/tree-sitter/lib/src/unicode/utf8.h) | Provides ICU macros for handling UTF-8 sequences. |
| [tree-sitter/lib/src/wasm_store.h](engine/Externals/tree-sitter/lib/src/wasm_store.h), [tree-sitter/lib/src/wasm_store.c](engine/Externals/tree-sitter/lib/src/wasm_store.c) | Provides runtime support for loading and invoking WebAssembly grammars. |
| [tree-sitter/LICENSE](engine/Externals/tree-sitter/LICENSE) | Contains the license for the vendored Tree-sitter runtime. |
| [tree-sitter/README.md](engine/Externals/tree-sitter/README.md) | Introduces Tree-sitter and points to upstream runtime documentation. |
| [winimerge/src/WinIMergeLib/Diff.hpp](engine/Externals/winimerge/src/WinIMergeLib/Diff.hpp) | Adapts xdiff for aligning image insertions and deletions. |
| [winimerge/src/WinIMergeLib/ImgDiffBuffer.hpp](engine/Externals/winimerge/src/WinIMergeLib/ImgDiffBuffer.hpp) | Computes image differences and supplies overlay, blink, and wipe operations. |
| [winimerge/src/WinIMergeLib/ImgMergeBuffer.hpp](engine/Externals/winimerge/src/WinIMergeLib/ImgMergeBuffer.hpp) | Copies image differences and manages undo and save operations. |

### Test programs and harness

The test CMake file specifies which source files are compiled on each platform. The repository also retains upstream test sources outside that list.

| Files in `tests/` | Purpose |
| --- | --- |
| [BinaryCompare/BinaryCompare_test.cpp](tests/BinaryCompare/BinaryCompare_test.cpp) | Checks binary comparison results for equal-sized files, different sizes, and errors. |
| [ByteCompare/ByteCompare_test.cpp](tests/ByteCompare/ByteCompare_test.cpp) | Exercises byte-by-byte quick comparisons and their ignore options. |
| [CMakeLists.txt](tests/CMakeLists.txt) | Selects GoogleTest sources per platform, copies fixtures, and registers engine, image, and BSD shell tests with CTest. |
| [DiffCode/DiffCode_test.cpp](tests/DiffCode/DiffCode_test.cpp) | Checks comparison status flags and the results they represent. |
| [DIffItemList/DiffItemList_test.cpp](tests/DIffItemList/DiffItemList_test.cpp) | Checks the folder comparison item list and traversal of its entries. |
| [diffutils/mystat_test.cpp](tests/diffutils/mystat_test.cpp) | Upstream regression for Windows file status, outside the current CMake source list. |
| [diffutils/util_test.cpp](tests/diffutils/util_test.cpp) | Checks utility behavior in the bundled GNU diff code. |
| [DiffWrapper/DiffWrapper_test.cpp](tests/DiffWrapper/DiffWrapper_test.cpp) | Checks file difference ranges, three-way alignment, filtering, and line-ending options. |
| [Encoding/charsets_test.cpp](tests/Encoding/charsets_test.cpp) | Checks character set identifiers, names, and code-page lookup. |
| [Encoding/codepage_detect_test.cpp](tests/Encoding/codepage_detect_test.cpp) | Exercises code-page detection on sample file data. |
| [Encoding/codepage_test.cpp](tests/Encoding/codepage_test.cpp) | Upstream check for installed Windows code pages, outside the current CMake source list. |
| [ExistenceCompare/ExistenceCompare_test.cpp](tests/ExistenceCompare/ExistenceCompare_test.cpp) | Checks results when files exist on different combinations of sides. |
| [Externals](tests/Externals) | Symbolic link to ../engine/Externals. Preserves the relative layout expected by upstream tests. |
| [FileFilter/FileFilterHelper_test.cpp](tests/FileFilter/FileFilterHelper_test.cpp) | Exercises masks, expressions, and rules loaded from filter files. |
| [FilterEngine/FilterExpression_test.cpp](tests/FilterEngine/FilterExpression_test.cpp) | Tests parsing and evaluation, including date expressions and BSD time-zone regressions. |
| [FiltersList/FiltersList_test.cpp](tests/FiltersList/FiltersList_test.cpp) | Tests invalid rules, disabled entries, path separators, and reloading filter lists. |
| [FullQuickCompare/FullQuickCompare_test.cpp](tests/FullQuickCompare/FullQuickCompare_test.cpp) | Checks full-contents comparison results across text and binary inputs. |
| [gtest/run/.gitkeep](tests/gtest/run/.gitkeep) | Keeps the otherwise empty working directory used for engine test discovery in Git. |
| [gtest/TestData](tests/gtest/TestData) | Symbolic link to ../TestData. Makes upstream-relative project and watcher fixtures accessible from the test run directory. |
| [ImgMerge/ImgMergeBuffer_test.cpp](tests/ImgMerge/ImgMergeBuffer_test.cpp) | Tests image differences, three-way classification, copying, undo, and saved-image round trips. |
| [LineFilterHelper/LineFilterHelper_test.cpp](tests/LineFilterHelper/LineFilterHelper_test.cpp) | Tests the line-filter helper and its transformations. |
| [MoveDetection/RenameMoveDetection_test.cpp](tests/MoveDetection/RenameMoveDetection_test.cpp) | Checks detection of moved and renamed filesystem items. |
| [OptionsMgr/RegOptionsMgr_test.cpp](tests/OptionsMgr/RegOptionsMgr_test.cpp) | Upstream registry-backed settings tests, outside the current CMake source list. |
| [OptionsMgr/VariantValue_test.cpp](tests/OptionsMgr/VariantValue_test.cpp) | Checks the typed variant values used by the options manager. |
| [Paths/paths.cpp](tests/Paths/paths.cpp) | Standalone upstream Windows path fixture for trailing-slash behavior, outside the current CMake source list. |
| [Paths/paths_posix_test.cpp](tests/Paths/paths_posix_test.cpp) | Tests POSIX paths and discovery of the running executable, including the BSD case. |
| [Paths/paths_test.cpp](tests/Paths/paths_test.cpp) | Tests Windows drive, separator, and relative-path semantics. CMake selects it on Windows. |
| [Plugins/FileTransformPosix_test.cpp](tests/Plugins/FileTransformPosix_test.cpp) | Exercises pipeline parsing, built-in line transformations, and rejection of unsupported plugins. |
| [Parsers/fsharp_test.cpp](tests/Parsers/fsharp_test.cpp) | Checks F# syntax highlighting, including deeply nested comments. |
| [selftest-languages.sh](tests/selftest-languages.sh) | Checks that the self-test runner passes the requested locale to each catalog test under the native BSD shell. |
| [Src](tests/Src) | Symbolic link to ../engine/Src. Preserves upstream-relative access to engine sources in tests. |
| [StringDiffs/stringdiffs_test.cpp](tests/StringDiffs/stringdiffs_test.cpp) | Checks the engine’s inline string-difference ranges. |
| [StringDiffs/stringdiffs_test_adds.cpp](tests/StringDiffs/stringdiffs_test_adds.cpp) | Covers additional string comparison cases, including inserted text. |
| [StringDiffs/stringdiffs_test_bugs.cpp](tests/StringDiffs/stringdiffs_test_bugs.cpp) | Preserves regressions for previously reported inline comparison errors. |
| [StringDiffs/stringdiffs_test_bytelevel.cpp](tests/StringDiffs/stringdiffs_test_bytelevel.cpp) | Checks inline difference ranges with byte-level comparison enabled. |
| [SubstitutionList/SubstitutionList_test.cpp](tests/SubstitutionList/SubstitutionList_test.cpp) | Checks substitutions applied to input text before comparison. |
| [support/test_main.cpp](tests/support/test_main.cpp) | Starts GoogleTest and supplies an in-memory options manager to the engine. |
| [SyntaxParsers/CobolParser_test.cpp](tests/SyntaxParsers/CobolParser_test.cpp) | Checks COBOL token colors, comments, and parser state. |
| [SyntaxParsers/SqlParser_test.cpp](tests/SyntaxParsers/SqlParser_test.cpp) | Checks how LibreMerge highlights SQL, PostgreSQL and MySQL keywords and data types. |
| [TimeSizeCompare/TimeSizeCompare_test.cpp](tests/TimeSizeCompare/TimeSizeCompare_test.cpp) | Checks classification by modification time and file size. |
| [TreeSitter/TreeSitterParser_test.cpp](tests/TreeSitter/TreeSitterParser_test.cpp) | Tests grammar loading, UTF-8 positions, highlights, predicates, incremental edits, and comment detection. |
| [unicoder/unicoder_test.cpp](tests/unicoder/unicoder_test.cpp) | Checks Unicode encoding conversion and byte handling. |
| [UnicodeString/UnicodeString_test.cpp](tests/UnicodeString/UnicodeString_test.cpp) | Exercises Unicode string helpers used by the engine. |
| [xdiff/xutils_test.cpp](tests/xdiff/xutils_test.cpp) | Checks blank-line recognition, record matching, and line hashing. |

### Project and encoding fixtures

| Files in `tests/` | Purpose |
| --- | --- |
| [Data/Unicode/UCS-2BE/DiffItem.h](tests/Data/Unicode/UCS-2BE/DiffItem.h) | Contains the DiffItem header in UTF-16 big-endian with BOM for code-page detection tests. |
| [Data/Unicode/UCS-2LE/DiffItem.h](tests/Data/Unicode/UCS-2LE/DiffItem.h) | Contains the DiffItem header in UTF-16 little-endian with BOM for code-page detection tests. |
| [Data/Unicode/UTF-8-NOBOM/DiffItem.h](tests/Data/Unicode/UTF-8-NOBOM/DiffItem.h) | Contains the DiffItem header in UTF-8 without BOM for code-page detection tests. |
| [Data/Unicode/UTF-8/DiffItem.h](tests/Data/Unicode/UTF-8/DiffItem.h) | Contains the DiffItem header in UTF-8 with BOM for code-page detection tests. |
| [FileFilter/Filters/error_include.flt](tests/FileFilter/Filters/error_include.flt) | Deliberately malformed patterns and expressions for filter error reporting. |
| [FileFilter/Filters/simple_include_both.flt](tests/FileFilter/Filters/simple_include_both.flt) | Supplies inclusion and exclusion expressions that apply to files and directories. |
| [FileFilter/Filters/simple_include_dir.flt](tests/FileFilter/Filters/simple_include_dir.flt) | Supplies directory-specific patterns, expressions, and exceptions. |
| [FileFilter/Filters/simple_include_file.flt](tests/FileFilter/Filters/simple_include_file.flt) | Supplies file-specific patterns, expressions, and exceptions. |
| [TestData/DirWatcher/Subdir1/test.txt](tests/TestData/DirWatcher/Subdir1/test.txt) | Provides an empty file at this depth in the directory-watcher sample tree. |
| [TestData/DirWatcher/Subdir2/test.txt](tests/TestData/DirWatcher/Subdir2/test.txt) | Provides an empty file at this depth in the directory-watcher sample tree. |
| [TestData/DirWatcher/test.txt](tests/TestData/DirWatcher/test.txt), [TestData/DirWatcher/test2.txt](tests/TestData/DirWatcher/test2.txt) | Provides an empty file at this depth in the directory-watcher sample tree. |
| [TestData/LeftAndRight.WinMerge](tests/TestData/LeftAndRight.WinMerge) | Project fixture with both comparison paths and no explicit recursion option. |
| [TestData/LeftAndRightNonRecursive.WinMerge](tests/TestData/LeftAndRightNonRecursive.WinMerge) | Project fixture that explicitly disables subfolder comparison. |
| [TestData/LeftAndRightRecursive.WinMerge](tests/TestData/LeftAndRightRecursive.WinMerge) | Project fixture that explicitly enables subfolder comparison. |
| [TestData/PathsAndFilter.WinMerge](tests/TestData/PathsAndFilter.WinMerge) | Project with paths, filters, descriptions, table options, and preprocessing fields. |
| [TestData/SimpleLeft.WinMerge](tests/TestData/SimpleLeft.WinMerge) | Project fixture containing only a left-hand path. |
| [TestData/SimpleRight.WinMerge](tests/TestData/SimpleRight.WinMerge) | Project fixture containing only a right-hand path. |

### Directory comparison fixtures

The 527 tracked inputs under `tests/Data/Compare/` form three parallel directory trees. Each row names a relative path. The links open the individual files on each side, and their labels give the exact file sizes in bytes. A dash means that path is absent on that side. Letter case is significant.

#### Names and nested directories

| Relative path | Dir1 | Dir2 | Dir3 | Purpose |
| --- | --- | --- | --- | --- |
| `.svn/test` | [0 B](tests/Data/Compare/Dir1/.svn/test) | [0 B](tests/Data/Compare/Dir2/.svn/test) | [0 B](tests/Data/Compare/Dir3/.svn/test) | Version-control directory for exclusion and traversal cases. |
| `_svn/empty.txt` | — | [0 B](tests/Data/Compare/Dir2/_svn/empty.txt) | — | Version-control directory for exclusion and traversal cases. |
| `Case1.txt` | [0 B](tests/Data/Compare/Dir1/Case1.txt) | — | — | Filename with side-specific capitalization. |
| `Case1/Case1/Empty.txt` | [0 B](tests/Data/Compare/Dir1/Case1/Case1/Empty.txt) | — | — | Nested directory name with side-specific capitalization. |
| `CAse12.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse12.txt) | — | Filename with side-specific capitalization. |
| `Case12.txt` | [0 B](tests/Data/Compare/Dir1/Case12.txt) | — | — | Filename with side-specific capitalization. |
| `CAse12/CAse12/EMpty.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse12/CAse12/EMpty.txt) | — | Nested directory name with side-specific capitalization. |
| `Case12/Case12/Empty.txt` | [0 B](tests/Data/Compare/Dir1/Case12/Case12/Empty.txt) | — | — | Nested directory name with side-specific capitalization. |
| `CASe123.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe123.txt) | Filename with side-specific capitalization. |
| `CAse123.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse123.txt) | — | Filename with side-specific capitalization. |
| `Case123.txt` | [0 B](tests/Data/Compare/Dir1/Case123.txt) | — | — | Filename with side-specific capitalization. |
| `CASe123/CASe123/EMPty.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe123/CASe123/EMPty.txt) | Nested directory name with side-specific capitalization. |
| `CAse123/CAse123/EMpty.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse123/CAse123/EMpty.txt) | — | Nested directory name with side-specific capitalization. |
| `Case123/Case123/Empty.txt` | [0 B](tests/Data/Compare/Dir1/Case123/Case123/Empty.txt) | — | — | Nested directory name with side-specific capitalization. |
| `CASe13.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe13.txt) | Filename with side-specific capitalization. |
| `Case13.txt` | [0 B](tests/Data/Compare/Dir1/Case13.txt) | — | — | Filename with side-specific capitalization. |
| `CASe13/CASe13/EMPty.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe13/CASe13/EMPty.txt) | Nested directory name with side-specific capitalization. |
| `Case13/Case13/Empty.txt` | [0 B](tests/Data/Compare/Dir1/Case13/Case13/Empty.txt) | — | — | Nested directory name with side-specific capitalization. |
| `CAse2.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse2.txt) | — | Filename with side-specific capitalization. |
| `CAse2/CAse2/EMpty.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse2/CAse2/EMpty.txt) | — | Nested directory name with side-specific capitalization. |
| `CASe23.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe23.txt) | Filename with side-specific capitalization. |
| `CAse23.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse23.txt) | — | Filename with side-specific capitalization. |
| `CASe23/CASe23/EMPty.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe23/CASe23/EMPty.txt) | Nested directory name with side-specific capitalization. |
| `CAse23/CAse23/EMpty.txt` | — | [0 B](tests/Data/Compare/Dir2/CAse23/CAse23/EMpty.txt) | — | Nested directory name with side-specific capitalization. |
| `CASe3.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe3.txt) | Filename with side-specific capitalization. |
| `CASe3/CASe3/EMPty.txt` | — | — | [0 B](tests/Data/Compare/Dir3/CASe3/CASe3/EMPty.txt) | Nested directory name with side-specific capitalization. |
| `CVS/empty.txt` | [0 B](tests/Data/Compare/Dir1/CVS/empty.txt) | — | — | Version-control directory for exclusion and traversal cases. |
| `dir1/empty.txt` | [0 B](tests/Data/Compare/Dir1/dir1/empty.txt) | — | — | Child of a directory found on one side only. |
| `dir123_diff/empty1.txt` | [0 B](tests/Data/Compare/Dir1/dir123_diff/empty1.txt) | — | — | Side-specific child filename under a shared directory. |
| `dir123_diff/empty2.txt` | — | [0 B](tests/Data/Compare/Dir2/dir123_diff/empty2.txt) | — | Side-specific child filename under a shared directory. |
| `dir123_diff/empty3.txt` | — | — | [0 B](tests/Data/Compare/Dir3/dir123_diff/empty3.txt) | Side-specific child filename under a shared directory. |
| `dir123_same/empty.txt` | [0 B](tests/Data/Compare/Dir1/dir123_same/empty.txt) | [0 B](tests/Data/Compare/Dir2/dir123_same/empty.txt) | [0 B](tests/Data/Compare/Dir3/dir123_same/empty.txt) | Matching child entry under the directory shared by the indicated sides. |
| `dir12_diff/empty1.txt` | [0 B](tests/Data/Compare/Dir1/dir12_diff/empty1.txt) | — | — | Side-specific child filename under a shared directory. |
| `dir12_diff/empty2.txt` | — | [0 B](tests/Data/Compare/Dir2/dir12_diff/empty2.txt) | — | Side-specific child filename under a shared directory. |
| `dir12_same/empty.txt` | [0 B](tests/Data/Compare/Dir1/dir12_same/empty.txt) | [0 B](tests/Data/Compare/Dir2/dir12_same/empty.txt) | — | Matching child entry under the directory shared by the indicated sides. |
| `dir13_diff/empty1.txt` | [0 B](tests/Data/Compare/Dir1/dir13_diff/empty1.txt) | — | — | Side-specific child filename under a shared directory. |
| `dir13_diff/empty3.txt` | — | — | [0 B](tests/Data/Compare/Dir3/dir13_diff/empty3.txt) | Side-specific child filename under a shared directory. |
| `dir13_same/empty.txt` | [0 B](tests/Data/Compare/Dir1/dir13_same/empty.txt) | — | [0 B](tests/Data/Compare/Dir3/dir13_same/empty.txt) | Matching child entry under the directory shared by the indicated sides. |
| `dir1only_diff/file1.txt` | [2 B](tests/Data/Compare/Dir1/dir1only_diff/file1.txt) | [1 B](tests/Data/Compare/Dir2/dir1only_diff/file1.txt) | [1 B](tests/Data/Compare/Dir3/dir1only_diff/file1.txt) | Directory-content comparison with the differing input on side 1. |
| `dir1only_diff/file2.txt` | [2 B](tests/Data/Compare/Dir1/dir1only_diff/file2.txt) | [1 B](tests/Data/Compare/Dir2/dir1only_diff/file2.txt) | [1 B](tests/Data/Compare/Dir3/dir1only_diff/file2.txt) | Directory-content comparison with the differing input on side 1. |
| `dir2/empty.txt` | — | [0 B](tests/Data/Compare/Dir2/dir2/empty.txt) | — | Child of a directory found on one side only. |
| `dir23_diff/empty2.txt` | — | [0 B](tests/Data/Compare/Dir2/dir23_diff/empty2.txt) | — | Side-specific child filename under a shared directory. |
| `dir23_diff/empty3.txt` | — | — | [0 B](tests/Data/Compare/Dir3/dir23_diff/empty3.txt) | Side-specific child filename under a shared directory. |
| `dir23_same/empty.txt` | — | [0 B](tests/Data/Compare/Dir2/dir23_same/empty.txt) | [0 B](tests/Data/Compare/Dir3/dir23_same/empty.txt) | Matching child entry under the directory shared by the indicated sides. |
| `dir2only_diff/file1.txt` | [1 B](tests/Data/Compare/Dir1/dir2only_diff/file1.txt) | [2 B](tests/Data/Compare/Dir2/dir2only_diff/file1.txt) | [1 B](tests/Data/Compare/Dir3/dir2only_diff/file1.txt) | Directory-content comparison with the differing input on side 2. |
| `dir2only_diff/file2.txt` | [1 B](tests/Data/Compare/Dir1/dir2only_diff/file2.txt) | [2 B](tests/Data/Compare/Dir2/dir2only_diff/file2.txt) | [1 B](tests/Data/Compare/Dir3/dir2only_diff/file2.txt) | Directory-content comparison with the differing input on side 2. |
| `dir3/empty.txt` | — | — | [0 B](tests/Data/Compare/Dir3/dir3/empty.txt) | Child of a directory found on one side only. |
| `dir3only_diff/file1.txt` | [1 B](tests/Data/Compare/Dir1/dir3only_diff/file1.txt) | [1 B](tests/Data/Compare/Dir2/dir3only_diff/file1.txt) | [2 B](tests/Data/Compare/Dir3/dir3only_diff/file1.txt) | Directory-content comparison with the differing input on side 3. |
| `dir3only_diff/file2.txt` | [1 B](tests/Data/Compare/Dir1/dir3only_diff/file2.txt) | [1 B](tests/Data/Compare/Dir2/dir3only_diff/file2.txt) | [2 B](tests/Data/Compare/Dir3/dir3only_diff/file2.txt) | Directory-content comparison with the differing input on side 3. |
| `file1_renamed.txt` | [13 B](tests/Data/Compare/Dir1/file1_renamed.txt) | — | — | Same file content under a different name on each side for rename detection. |
| `file2_renamed.txt` | — | [13 B](tests/Data/Compare/Dir2/file2_renamed.txt) | — | Same file content under a different name on each side for rename detection. |
| `file3_renamed.txt` | — | — | [13 B](tests/Data/Compare/Dir3/file3_renamed.txt) | Same file content under a different name on each side for rename detection. |

#### File presence, size, and content

| Relative path | Dir1 | Dir2 | Dir3 | Purpose |
| --- | --- | --- | --- | --- |
| `file123_0.txt` | [0 B](tests/Data/Compare/Dir1/file123_0.txt) | [0 B](tests/Data/Compare/Dir2/file123_0.txt) | [0 B](tests/Data/Compare/Dir3/file123_0.txt) | Empty files on all three sides. |
| `file123_0x00-0xff.txt` | [261 B](tests/Data/Compare/Dir1/file123_0x00-0xff.txt) | [261 B](tests/Data/Compare/Dir2/file123_0x00-0xff.txt) | [261 B](tests/Data/Compare/Dir3/file123_0x00-0xff.txt) | Files containing all byte values from 0x00 through 0xFF. |
| `file123_bin1text23.txt` | [3 B](tests/Data/Compare/Dir1/file123_bin1text23.txt) | [2 B](tests/Data/Compare/Dir2/file123_bin1text23.txt) | [2 B](tests/Data/Compare/Dir3/file123_bin1text23.txt) | Binary bytes on side 1 and text on the other sides. |
| `file123_bin2text13.txt` | [2 B](tests/Data/Compare/Dir1/file123_bin2text13.txt) | [3 B](tests/Data/Compare/Dir2/file123_bin2text13.txt) | [2 B](tests/Data/Compare/Dir3/file123_bin2text13.txt) | Binary bytes on side 2 and text on the other sides. |
| `file123_bin3text12.txt` | [2 B](tests/Data/Compare/Dir1/file123_bin3text12.txt) | [2 B](tests/Data/Compare/Dir2/file123_bin3text12.txt) | [3 B](tests/Data/Compare/Dir3/file123_bin3text12.txt) | Binary bytes on side 3 and text on the other sides. |
| `file123_diffsize.txt` | [1 B](tests/Data/Compare/Dir1/file123_diffsize.txt) | [2 B](tests/Data/Compare/Dir2/file123_diffsize.txt) | [3 B](tests/Data/Compare/Dir3/file123_diffsize.txt) | Different file sizes on all three sides. |
| `file123_diffsize1.txt` | [2 B](tests/Data/Compare/Dir1/file123_diffsize1.txt) | [1 B](tests/Data/Compare/Dir2/file123_diffsize1.txt) | [1 B](tests/Data/Compare/Dir3/file123_diffsize1.txt) | A different file size on side 1. |
| `file123_diffsize2.txt` | [1 B](tests/Data/Compare/Dir1/file123_diffsize2.txt) | [2 B](tests/Data/Compare/Dir2/file123_diffsize2.txt) | [1 B](tests/Data/Compare/Dir3/file123_diffsize2.txt) | A different file size on side 2. |
| `file123_diffsize3.txt` | [1 B](tests/Data/Compare/Dir1/file123_diffsize3.txt) | [1 B](tests/Data/Compare/Dir2/file123_diffsize3.txt) | [2 B](tests/Data/Compare/Dir3/file123_diffsize3.txt) | A different file size on side 3. |
| `file123_samesize_diffcontents.txt` | [1 B](tests/Data/Compare/Dir1/file123_samesize_diffcontents.txt) | [1 B](tests/Data/Compare/Dir2/file123_samesize_diffcontents.txt) | [1 B](tests/Data/Compare/Dir3/file123_samesize_diffcontents.txt) | Equal sizes with different content on each side. |
| `file123_samesize_diffcontents1.txt` | [1 B](tests/Data/Compare/Dir1/file123_samesize_diffcontents1.txt) | [1 B](tests/Data/Compare/Dir2/file123_samesize_diffcontents1.txt) | [1 B](tests/Data/Compare/Dir3/file123_samesize_diffcontents1.txt) | Equal sizes with different content on side 1. |
| `file123_samesize_diffcontents2.txt` | [1 B](tests/Data/Compare/Dir1/file123_samesize_diffcontents2.txt) | [1 B](tests/Data/Compare/Dir2/file123_samesize_diffcontents2.txt) | [1 B](tests/Data/Compare/Dir3/file123_samesize_diffcontents2.txt) | Equal sizes with different content on side 2. |
| `file123_samesize_diffcontents3.txt` | [1 B](tests/Data/Compare/Dir1/file123_samesize_diffcontents3.txt) | [1 B](tests/Data/Compare/Dir2/file123_samesize_diffcontents3.txt) | [1 B](tests/Data/Compare/Dir3/file123_samesize_diffcontents3.txt) | Equal sizes with different content on side 3. |
| `file123_samesize_samecontents.txt` | [1 B](tests/Data/Compare/Dir1/file123_samesize_samecontents.txt) | [1 B](tests/Data/Compare/Dir2/file123_samesize_samecontents.txt) | [1 B](tests/Data/Compare/Dir3/file123_samesize_samecontents.txt) | Equal sizes and identical contents on all sides. |
| `file12_1.txt` | [1 B](tests/Data/Compare/Dir1/file12_1.txt) | [1 B](tests/Data/Compare/Dir2/file12_1.txt) | — | One-byte input for comparisons by presence and content. |
| `file13_1.txt` | [1 B](tests/Data/Compare/Dir1/file13_1.txt) | — | [1 B](tests/Data/Compare/Dir3/file13_1.txt) | One-byte input for comparisons by presence and content. |
| `file1_1.txt` | [1 B](tests/Data/Compare/Dir1/file1_1.txt) | — | — | One-byte input for comparisons by presence and content. |
| `file23_1.txt` | — | [1 B](tests/Data/Compare/Dir2/file23_1.txt) | [1 B](tests/Data/Compare/Dir3/file23_1.txt) | One-byte input for comparisons by presence and content. |
| `file2_1.txt` | — | [1 B](tests/Data/Compare/Dir2/file2_1.txt) | — | One-byte input for comparisons by presence and content. |
| `file3_1.txt` | — | — | [1 B](tests/Data/Compare/Dir3/file3_1.txt) | One-byte input for comparisons by presence and content. |

#### Image inputs

| Relative path | Dir1 | Dir2 | Dir3 | Purpose |
| --- | --- | --- | --- | --- |
| `file1.png` | [129 B](tests/Data/Compare/Dir1/file1.png) | — | — | Image present on one side only. |
| `file123_diff.png` | [100 B](tests/Data/Compare/Dir1/file123_diff.png) | [100 B](tests/Data/Compare/Dir2/file123_diff.png) | [100 B](tests/Data/Compare/Dir3/file123_diff.png) | Different solid-color images on the sides shown. |
| `file123_diff1only.png` | [129 B](tests/Data/Compare/Dir1/file123_diff1only.png) | [127 B](tests/Data/Compare/Dir2/file123_diff1only.png) | [127 B](tests/Data/Compare/Dir3/file123_diff1only.png) | Image pixels differ on side 1 only. |
| `file123_diff2only.png` | [127 B](tests/Data/Compare/Dir1/file123_diff2only.png) | [129 B](tests/Data/Compare/Dir2/file123_diff2only.png) | [127 B](tests/Data/Compare/Dir3/file123_diff2only.png) | Image pixels differ on side 2 only. |
| `file123_diff3only.png` | [127 B](tests/Data/Compare/Dir1/file123_diff3only.png) | [127 B](tests/Data/Compare/Dir2/file123_diff3only.png) | [129 B](tests/Data/Compare/Dir3/file123_diff3only.png) | Image pixels differ on side 3 only. |
| `file123_diff_cd_r2.png` | [100 B](tests/Data/Compare/Dir1/file123_diff_cd_r2.png) | [100 B](tests/Data/Compare/Dir2/file123_diff_cd_r2.png) | [129 B](tests/Data/Compare/Dir3/file123_diff_cd_r2.png) | Nearly white pixels with small channel differences for color-distance comparisons. |
| `file123_same.png` | [100 B](tests/Data/Compare/Dir1/file123_same.png) | [100 B](tests/Data/Compare/Dir2/file123_same.png) | [100 B](tests/Data/Compare/Dir3/file123_same.png) | Matching image pixels on the sides shown. |
| `file12_diff.png` | [100 B](tests/Data/Compare/Dir1/file12_diff.png) | [127 B](tests/Data/Compare/Dir2/file12_diff.png) | — | Different solid-color images on the sides shown. |
| `file12_diff_cd_r2.png` | [129 B](tests/Data/Compare/Dir1/file12_diff_cd_r2.png) | [129 B](tests/Data/Compare/Dir2/file12_diff_cd_r2.png) | — | Nearly white pixels with small channel differences for color-distance comparisons. |
| `file12_same.png` | [127 B](tests/Data/Compare/Dir1/file12_same.png) | [127 B](tests/Data/Compare/Dir2/file12_same.png) | — | Matching image pixels on the sides shown. |
| `file13_diff.png` | [129 B](tests/Data/Compare/Dir1/file13_diff.png) | — | [100 B](tests/Data/Compare/Dir3/file13_diff.png) | Different solid-color images on the sides shown. |
| `file13_diff_cd_r2.png` | [100 B](tests/Data/Compare/Dir1/file13_diff_cd_r2.png) | — | [129 B](tests/Data/Compare/Dir3/file13_diff_cd_r2.png) | Nearly white pixels with small channel differences for color-distance comparisons. |
| `file13_same.png` | [100 B](tests/Data/Compare/Dir1/file13_same.png) | — | [100 B](tests/Data/Compare/Dir3/file13_same.png) | Matching image pixels on the sides shown. |
| `file2.png` | — | [127 B](tests/Data/Compare/Dir2/file2.png) | — | Image present on one side only. |
| `file23_diff.png` | — | [100 B](tests/Data/Compare/Dir2/file23_diff.png) | [100 B](tests/Data/Compare/Dir3/file23_diff.png) | Different solid-color images on the sides shown. |
| `file23_diff_cd_r2.png` | — | [100 B](tests/Data/Compare/Dir2/file23_diff_cd_r2.png) | [129 B](tests/Data/Compare/Dir3/file23_diff_cd_r2.png) | Nearly white pixels with small channel differences for color-distance comparisons. |
| `file23_same.png` | — | [100 B](tests/Data/Compare/Dir2/file23_same.png) | [127 B](tests/Data/Compare/Dir3/file23_same.png) | Matching image pixels on the sides shown. |
| `file3.png` | — | — | [129 B](tests/Data/Compare/Dir3/file3.png) | Image present on one side only. |

#### Three-way line alignment

In the first two sets, the three symbols in each name identify the sides whose lines differ, match, or have a gap. Each file supplies that side’s text for the named combination.

| Relative path | Dir1 | Dir2 | Dir3 | Purpose |
| --- | --- | --- | --- | --- |
| `file3way1_!!!.txt` | [14 B](tests/Data/Compare/Dir1/file3way1_!!!.txt) | [14 B](tests/Data/Compare/Dir2/file3way1_!!!.txt) | [14 B](tests/Data/Compare/Dir3/file3way1_!!!.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_!!G.txt` | [14 B](tests/Data/Compare/Dir1/file3way1_!!G.txt) | [14 B](tests/Data/Compare/Dir2/file3way1_!!G.txt) | [12 B](tests/Data/Compare/Dir3/file3way1_!!G.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_!==.txt` | [14 B](tests/Data/Compare/Dir1/file3way1_!%3D%3D.txt) | [15 B](tests/Data/Compare/Dir2/file3way1_!%3D%3D.txt) | [15 B](tests/Data/Compare/Dir3/file3way1_!%3D%3D.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_!G!.txt` | [14 B](tests/Data/Compare/Dir1/file3way1_!G!.txt) | [12 B](tests/Data/Compare/Dir2/file3way1_!G!.txt) | [14 B](tests/Data/Compare/Dir3/file3way1_!G!.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_!GG.txt` | [14 B](tests/Data/Compare/Dir1/file3way1_!GG.txt) | [12 B](tests/Data/Compare/Dir2/file3way1_!GG.txt) | [12 B](tests/Data/Compare/Dir3/file3way1_!GG.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_=!=.txt` | [15 B](tests/Data/Compare/Dir1/file3way1_%3D!%3D.txt) | [14 B](tests/Data/Compare/Dir2/file3way1_%3D!%3D.txt) | [15 B](tests/Data/Compare/Dir3/file3way1_%3D!%3D.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_==!.txt` | [15 B](tests/Data/Compare/Dir1/file3way1_%3D%3D!.txt) | [15 B](tests/Data/Compare/Dir2/file3way1_%3D%3D!.txt) | [14 B](tests/Data/Compare/Dir3/file3way1_%3D%3D!.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_==G.txt` | [15 B](tests/Data/Compare/Dir1/file3way1_%3D%3DG.txt) | [15 B](tests/Data/Compare/Dir2/file3way1_%3D%3DG.txt) | [12 B](tests/Data/Compare/Dir3/file3way1_%3D%3DG.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_=G=.txt` | [15 B](tests/Data/Compare/Dir1/file3way1_%3DG%3D.txt) | [12 B](tests/Data/Compare/Dir2/file3way1_%3DG%3D.txt) | [15 B](tests/Data/Compare/Dir3/file3way1_%3DG%3D.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_G!!.txt` | [12 B](tests/Data/Compare/Dir1/file3way1_G!!.txt) | [14 B](tests/Data/Compare/Dir2/file3way1_G!!.txt) | [14 B](tests/Data/Compare/Dir3/file3way1_G!!.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_G!G.txt` | [12 B](tests/Data/Compare/Dir1/file3way1_G!G.txt) | [14 B](tests/Data/Compare/Dir2/file3way1_G!G.txt) | [12 B](tests/Data/Compare/Dir3/file3way1_G!G.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_G==.txt` | [12 B](tests/Data/Compare/Dir1/file3way1_G%3D%3D.txt) | [15 B](tests/Data/Compare/Dir2/file3way1_G%3D%3D.txt) | [15 B](tests/Data/Compare/Dir3/file3way1_G%3D%3D.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way1_GG!.txt` | [12 B](tests/Data/Compare/Dir1/file3way1_GG!.txt) | [12 B](tests/Data/Compare/Dir2/file3way1_GG!.txt) | [14 B](tests/Data/Compare/Dir3/file3way1_GG!.txt) | Three-way alignment of a change, equal line, or gap between common surrounding lines. |
| `file3way2_!!!.txt` | [20 B](tests/Data/Compare/Dir1/file3way2_!!!.txt) | [20 B](tests/Data/Compare/Dir2/file3way2_!!!.txt) | [20 B](tests/Data/Compare/Dir3/file3way2_!!!.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_!!G.txt` | [20 B](tests/Data/Compare/Dir1/file3way2_!!G.txt) | [20 B](tests/Data/Compare/Dir2/file3way2_!!G.txt) | [18 B](tests/Data/Compare/Dir3/file3way2_!!G.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_!==.txt` | [20 B](tests/Data/Compare/Dir1/file3way2_!%3D%3D.txt) | [21 B](tests/Data/Compare/Dir2/file3way2_!%3D%3D.txt) | [21 B](tests/Data/Compare/Dir3/file3way2_!%3D%3D.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_!G!.txt` | [20 B](tests/Data/Compare/Dir1/file3way2_!G!.txt) | [18 B](tests/Data/Compare/Dir2/file3way2_!G!.txt) | [20 B](tests/Data/Compare/Dir3/file3way2_!G!.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_!GG.txt` | [20 B](tests/Data/Compare/Dir1/file3way2_!GG.txt) | [18 B](tests/Data/Compare/Dir2/file3way2_!GG.txt) | [18 B](tests/Data/Compare/Dir3/file3way2_!GG.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_=!=.txt` | [21 B](tests/Data/Compare/Dir1/file3way2_%3D!%3D.txt) | [20 B](tests/Data/Compare/Dir2/file3way2_%3D!%3D.txt) | [21 B](tests/Data/Compare/Dir3/file3way2_%3D!%3D.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_==!.txt` | [21 B](tests/Data/Compare/Dir1/file3way2_%3D%3D!.txt) | [21 B](tests/Data/Compare/Dir2/file3way2_%3D%3D!.txt) | [20 B](tests/Data/Compare/Dir3/file3way2_%3D%3D!.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_==G.txt` | [21 B](tests/Data/Compare/Dir1/file3way2_%3D%3DG.txt) | [21 B](tests/Data/Compare/Dir2/file3way2_%3D%3DG.txt) | [18 B](tests/Data/Compare/Dir3/file3way2_%3D%3DG.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_=G=.txt` | [21 B](tests/Data/Compare/Dir1/file3way2_%3DG%3D.txt) | [18 B](tests/Data/Compare/Dir2/file3way2_%3DG%3D.txt) | [21 B](tests/Data/Compare/Dir3/file3way2_%3DG%3D.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_G!!.txt` | [18 B](tests/Data/Compare/Dir1/file3way2_G!!.txt) | [20 B](tests/Data/Compare/Dir2/file3way2_G!!.txt) | [20 B](tests/Data/Compare/Dir3/file3way2_G!!.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_G!G.txt` | [18 B](tests/Data/Compare/Dir1/file3way2_G!G.txt) | [20 B](tests/Data/Compare/Dir2/file3way2_G!G.txt) | [18 B](tests/Data/Compare/Dir3/file3way2_G!G.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_G==.txt` | [18 B](tests/Data/Compare/Dir1/file3way2_G%3D%3D.txt) | [21 B](tests/Data/Compare/Dir2/file3way2_G%3D%3D.txt) | [21 B](tests/Data/Compare/Dir3/file3way2_G%3D%3D.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way2_GG!.txt` | [18 B](tests/Data/Compare/Dir1/file3way2_GG!.txt) | [18 B](tests/Data/Compare/Dir2/file3way2_GG!.txt) | [20 B](tests/Data/Compare/Dir3/file3way2_GG!.txt) | Three-way alignment with an additional differing line before the change or gap. |
| `file3way3_1.2.1-2.1.txt` | [26 B](tests/Data/Compare/Dir1/file3way3_1.2.1-2.1.txt) | [19 B](tests/Data/Compare/Dir2/file3way3_1.2.1-2.1.txt) | [33 B](tests/Data/Compare/Dir3/file3way3_1.2.1-2.1.txt) | Overlapping multiline changes with shared boundary lines. |
| `file3way3_1.2.1.1.txt` | [26 B](tests/Data/Compare/Dir1/file3way3_1.2.1.1.txt) | [19 B](tests/Data/Compare/Dir2/file3way3_1.2.1.1.txt) | [26 B](tests/Data/Compare/Dir3/file3way3_1.2.1.1.txt) | Overlapping multiline changes with shared boundary lines. |
| `file3way3_1.2.2-1.3.1.txt` | [40 B](tests/Data/Compare/Dir1/file3way3_1.2.2-1.3.1.txt) | [40 B](tests/Data/Compare/Dir2/file3way3_1.2.2-1.3.1.txt) | [40 B](tests/Data/Compare/Dir3/file3way3_1.2.2-1.3.1.txt) | Overlapping multiline changes with shared boundary lines. |
| `file3way3_1.2.2-1.3.2.txt` | [47 B](tests/Data/Compare/Dir1/file3way3_1.2.2-1.3.2.txt) | [40 B](tests/Data/Compare/Dir2/file3way3_1.2.2-1.3.2.txt) | [33 B](tests/Data/Compare/Dir3/file3way3_1.2.2-1.3.2.txt) | Overlapping multiline changes with shared boundary lines. |
| `file3way3_1.2.2-2.2.1.txt` | [33 B](tests/Data/Compare/Dir1/file3way3_1.2.2-2.2.1.txt) | [33 B](tests/Data/Compare/Dir2/file3way3_1.2.2-2.2.1.txt) | [33 B](tests/Data/Compare/Dir3/file3way3_1.2.2-2.2.1.txt) | Overlapping multiline changes with shared boundary lines. |
| `file3way3_1.2.2-2.2.2.txt` | [40 B](tests/Data/Compare/Dir1/file3way3_1.2.2-2.2.2.txt) | [33 B](tests/Data/Compare/Dir2/file3way3_1.2.2-2.2.2.txt) | [26 B](tests/Data/Compare/Dir3/file3way3_1.2.2-2.2.2.txt) | Overlapping multiline changes with shared boundary lines. |

#### Ignored text and line breaks

For the line-break fixtures, `s` in the filename means a space. The links give the separators actually present. For example, the Dir1 copy of `ignore_line_breaks_1crlf2lf3cr.txt` contains LF.

| Relative path | Dir1 | Dir2 | Dir3 | Purpose |
| --- | --- | --- | --- | --- |
| `file123_nolasteol.txt` | [3 B](tests/Data/Compare/Dir1/file123_nolasteol.txt) | [3 B](tests/Data/Compare/Dir2/file123_nolasteol.txt) | [3 B](tests/Data/Compare/Dir3/file123_nolasteol.txt) | Final newline absent on sides 1, 2, 3. |
| `file12_nolasteol.txt` | [3 B](tests/Data/Compare/Dir1/file12_nolasteol.txt) | [3 B](tests/Data/Compare/Dir2/file12_nolasteol.txt) | [4 B](tests/Data/Compare/Dir3/file12_nolasteol.txt) | Final newline absent on sides 1, 2. |
| `file13_nolasteol.txt` | [3 B](tests/Data/Compare/Dir1/file13_nolasteol.txt) | [4 B](tests/Data/Compare/Dir2/file13_nolasteol.txt) | [3 B](tests/Data/Compare/Dir3/file13_nolasteol.txt) | Final newline absent on sides 1, 3. |
| `file1_nolasteol.txt` | [3 B](tests/Data/Compare/Dir1/file1_nolasteol.txt) | [4 B](tests/Data/Compare/Dir2/file1_nolasteol.txt) | [4 B](tests/Data/Compare/Dir3/file1_nolasteol.txt) | Final newline absent on side 1. |
| `file23_nolasteol.txt` | [4 B](tests/Data/Compare/Dir1/file23_nolasteol.txt) | [3 B](tests/Data/Compare/Dir2/file23_nolasteol.txt) | [3 B](tests/Data/Compare/Dir3/file23_nolasteol.txt) | Final newline absent on sides 2, 3. |
| `file2_nolasteol.txt` | [4 B](tests/Data/Compare/Dir1/file2_nolasteol.txt) | [3 B](tests/Data/Compare/Dir2/file2_nolasteol.txt) | [4 B](tests/Data/Compare/Dir3/file2_nolasteol.txt) | Final newline absent on side 2. |
| `file3_nolasteol.txt` | [4 B](tests/Data/Compare/Dir1/file3_nolasteol.txt) | [4 B](tests/Data/Compare/Dir2/file3_nolasteol.txt) | [3 B](tests/Data/Compare/Dir3/file3_nolasteol.txt) | Final newline absent on side 3. |
| `ignore_blank_lines1.txt` | [24 B](tests/Data/Compare/Dir1/ignore_blank_lines1.txt) | [21 B](tests/Data/Compare/Dir2/ignore_blank_lines1.txt) | [21 B](tests/Data/Compare/Dir3/ignore_blank_lines1.txt) | Blank-line insertion and removal under the ignore-blank-lines option. |
| `ignore_blank_lines2.txt` | [21 B](tests/Data/Compare/Dir1/ignore_blank_lines2.txt) | [24 B](tests/Data/Compare/Dir2/ignore_blank_lines2.txt) | [21 B](tests/Data/Compare/Dir3/ignore_blank_lines2.txt) | Blank-line insertion and removal under the ignore-blank-lines option. |
| `ignore_blank_lines3.txt` | [21 B](tests/Data/Compare/Dir1/ignore_blank_lines3.txt) | [21 B](tests/Data/Compare/Dir2/ignore_blank_lines3.txt) | [24 B](tests/Data/Compare/Dir3/ignore_blank_lines3.txt) | Blank-line insertion and removal under the ignore-blank-lines option. |
| `ignore_comments.cpp` | [98 B](tests/Data/Compare/Dir1/ignore_comments.cpp) | [113 B](tests/Data/Compare/Dir2/ignore_comments.cpp) | [128 B](tests/Data/Compare/Dir3/ignore_comments.cpp) | C++ inputs with comments placed in different positions. |
| `ignore_line_breaks_1crlf2lf3cr.txt` | [LF · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1crlf2lf3cr.txt) | [LF · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1crlf2lf3cr.txt) | [CR · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1crlf2lf3cr.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1crlf2lf3s.txt` | [LF · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1crlf2lf3s.txt) | [LF · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1crlf2lf3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1crlf2lf3s.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1crlf2s3cr.txt` | [LF · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1crlf2s3cr.txt) | [spaces · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1crlf2s3cr.txt) | [CR · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1crlf2s3cr.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1crlf2s3s.txt` | [LF · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1crlf2s3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1crlf2s3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1crlf2s3s.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1s2lf3cr.txt` | [spaces · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1s2lf3cr.txt) | [LF · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1s2lf3cr.txt) | [CR · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1s2lf3cr.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1s2lf3s.txt` | [spaces · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1s2lf3s.txt) | [LF · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1s2lf3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1s2lf3s.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1s2s3cr.txt` | [spaces · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1s2s3cr.txt) | [spaces · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1s2s3cr.txt) | [CR · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1s2s3cr.txt) | Line-break versus space comparison. |
| `ignore_line_breaks_1s2s3s.txt` | [spaces · 12 B](tests/Data/Compare/Dir1/ignore_line_breaks_1s2s3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir2/ignore_line_breaks_1s2s3s.txt) | [spaces · 12 B](tests/Data/Compare/Dir3/ignore_line_breaks_1s2s3s.txt) | Line-break versus space comparison. |
| `ignore_regexp1.txt` | [33 B](tests/Data/Compare/Dir1/ignore_regexp1.txt) | [14 B](tests/Data/Compare/Dir2/ignore_regexp1.txt) | [14 B](tests/Data/Compare/Dir3/ignore_regexp1.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp12.txt` | [33 B](tests/Data/Compare/Dir1/ignore_regexp12.txt) | [33 B](tests/Data/Compare/Dir2/ignore_regexp12.txt) | [14 B](tests/Data/Compare/Dir3/ignore_regexp12.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp123.txt` | [33 B](tests/Data/Compare/Dir1/ignore_regexp123.txt) | [33 B](tests/Data/Compare/Dir2/ignore_regexp123.txt) | [33 B](tests/Data/Compare/Dir3/ignore_regexp123.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp13.txt` | [33 B](tests/Data/Compare/Dir1/ignore_regexp13.txt) | [14 B](tests/Data/Compare/Dir2/ignore_regexp13.txt) | [33 B](tests/Data/Compare/Dir3/ignore_regexp13.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp2.txt` | [14 B](tests/Data/Compare/Dir1/ignore_regexp2.txt) | [33 B](tests/Data/Compare/Dir2/ignore_regexp2.txt) | [14 B](tests/Data/Compare/Dir3/ignore_regexp2.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp23.txt` | [14 B](tests/Data/Compare/Dir1/ignore_regexp23.txt) | [33 B](tests/Data/Compare/Dir2/ignore_regexp23.txt) | [33 B](tests/Data/Compare/Dir3/ignore_regexp23.txt) | Timestamp lines on the named sides for regular-expression line filters. |
| `ignore_regexp3.txt` | [14 B](tests/Data/Compare/Dir1/ignore_regexp3.txt) | [14 B](tests/Data/Compare/Dir2/ignore_regexp3.txt) | [33 B](tests/Data/Compare/Dir3/ignore_regexp3.txt) | Timestamp lines on the named sides for regular-expression line filters. |

#### End-of-file combinations

These inputs exercise the option to ignore a missing final newline. The three numbered parts of a filename identify the intended conditions for Dir1, Dir2, and Dir3. The links report the actual line endings and final-newline conditions in the tracked files.

| Relative path | Dir1 | Dir2 | Dir3 |
| --- | --- | --- | --- |
| `ignore_eof_1crlf-noeol_2crlf-noeol_3crlf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2crlf-noeol_3crlf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf-noeol_3crlf.txt) |
| `ignore_eof_1crlf-noeol_2crlf-noeol_3lf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf-noeol_3lf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf-noeol_3lf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2crlf-noeol_3lf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf-noeol_3lf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf-noeol_3lf.txt) |
| `ignore_eof_1crlf-noeol_2crlf_3crlf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf_3crlf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf_3crlf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2crlf_3crlf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf_3crlf.txt) |
| `ignore_eof_1crlf-noeol_2crlf_3lf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf_3lf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf_3lf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2crlf_3lf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2crlf_3lf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2crlf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2crlf_3lf.txt) |
| `ignore_eof_1crlf-noeol_2lf-noeol_3crlf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf-noeol_3crlf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2lf-noeol_3crlf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf-noeol_3crlf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf-noeol_3crlf.txt) |
| `ignore_eof_1crlf-noeol_2lf-noeol_3lf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf-noeol_3lf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2lf-noeol_3lf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf-noeol_3lf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf-noeol_3lf.txt) |
| `ignore_eof_1crlf-noeol_2lf_3crlf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf_3crlf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf_3crlf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2lf_3crlf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf_3crlf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf_3crlf.txt) |
| `ignore_eof_1crlf-noeol_2lf_3lf-noeol.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf_3lf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf_3lf-noeol.txt) |
| `ignore_eof_1crlf-noeol_2lf_3lf.txt` | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir1/ignore_eof_1crlf-noeol_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf-noeol_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf-noeol_2lf_3lf.txt) |
| `ignore_eof_1crlf_2crlf-noeol_3crlf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1crlf_2crlf-noeol_3crlf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf-noeol_3crlf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf-noeol_3crlf.txt) |
| `ignore_eof_1crlf_2crlf-noeol_3lf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf-noeol_3lf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf-noeol_3lf-noeol.txt) |
| `ignore_eof_1crlf_2crlf-noeol_3lf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf-noeol_3lf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf-noeol_3lf.txt) |
| `ignore_eof_1crlf_2crlf_3crlf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf_3crlf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf_3crlf-noeol.txt) |
| `ignore_eof_1crlf_2crlf_3crlf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf_3crlf.txt) |
| `ignore_eof_1crlf_2crlf_3lf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf_3lf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf_3lf-noeol.txt) |
| `ignore_eof_1crlf_2crlf_3lf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2crlf_3lf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2crlf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2crlf_3lf.txt) |
| `ignore_eof_1crlf_2lf-noeol_3crlf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf-noeol_3crlf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1crlf_2lf-noeol_3crlf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf-noeol_3crlf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf-noeol_3crlf.txt) |
| `ignore_eof_1crlf_2lf-noeol_3lf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf-noeol_3lf-noeol.txt) |
| `ignore_eof_1crlf_2lf-noeol_3lf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf-noeol_3lf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf-noeol_3lf.txt) |
| `ignore_eof_1crlf_2lf_3crlf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf_3crlf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf_3crlf-noeol.txt) |
| `ignore_eof_1crlf_2lf_3crlf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf_3crlf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf_3crlf.txt) |
| `ignore_eof_1crlf_2lf_3lf-noeol.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf_3lf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf_3lf-noeol.txt) |
| `ignore_eof_1crlf_2lf_3lf.txt` | [CRLF · 6 B](tests/Data/Compare/Dir1/ignore_eof_1crlf_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1crlf_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1crlf_2lf_3lf.txt) |
| `ignore_eof_1lf-noeol_2crlf-noeol_3crlf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1lf-noeol_2crlf-noeol_3crlf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf-noeol_3crlf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf-noeol_3crlf.txt) |
| `ignore_eof_1lf-noeol_2crlf-noeol_3lf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf-noeol_3lf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf-noeol_3lf-noeol.txt) |
| `ignore_eof_1lf-noeol_2crlf-noeol_3lf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf-noeol_3lf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf-noeol_3lf.txt) |
| `ignore_eof_1lf-noeol_2crlf_3crlf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf_3crlf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf_3crlf-noeol.txt) |
| `ignore_eof_1lf-noeol_2crlf_3crlf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf_3crlf.txt) |
| `ignore_eof_1lf-noeol_2crlf_3lf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf_3lf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf_3lf-noeol.txt) |
| `ignore_eof_1lf-noeol_2crlf_3lf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2crlf_3lf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2crlf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2crlf_3lf.txt) |
| `ignore_eof_1lf-noeol_2lf-noeol_3crlf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf-noeol_3crlf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1lf-noeol_2lf-noeol_3crlf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf-noeol_3crlf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf-noeol_3crlf.txt) |
| `ignore_eof_1lf-noeol_2lf-noeol_3lf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf-noeol_3lf-noeol.txt) |
| `ignore_eof_1lf-noeol_2lf-noeol_3lf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf-noeol_3lf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf-noeol_3lf.txt) |
| `ignore_eof_1lf-noeol_2lf_3crlf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf_3crlf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf_3crlf-noeol.txt) |
| `ignore_eof_1lf-noeol_2lf_3crlf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf_3crlf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf_3crlf.txt) |
| `ignore_eof_1lf-noeol_2lf_3lf-noeol.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf_3lf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf_3lf-noeol.txt) |
| `ignore_eof_1lf-noeol_2lf_3lf.txt` | [LF, no final newline · 3 B](tests/Data/Compare/Dir1/ignore_eof_1lf-noeol_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf-noeol_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf-noeol_2lf_3lf.txt) |
| `ignore_eof_1lf_2crlf-noeol_3crlf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1lf_2crlf-noeol_3crlf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf-noeol_3crlf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf-noeol_3crlf.txt) |
| `ignore_eof_1lf_2crlf-noeol_3lf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf-noeol_3lf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf-noeol_3lf-noeol.txt) |
| `ignore_eof_1lf_2crlf-noeol_3lf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf-noeol_3lf.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf-noeol_3lf.txt) |
| `ignore_eof_1lf_2crlf_3crlf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf_3crlf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf_3crlf-noeol.txt) |
| `ignore_eof_1lf_2crlf_3crlf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf_3crlf.txt) |
| `ignore_eof_1lf_2crlf_3lf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf_3lf-noeol.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf_3lf-noeol.txt) |
| `ignore_eof_1lf_2crlf_3lf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2crlf_3lf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2crlf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2crlf_3lf.txt) |
| `ignore_eof_1lf_2lf-noeol_3crlf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf-noeol_3crlf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf-noeol_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf-noeol_3crlf-noeol.txt) |
| `ignore_eof_1lf_2lf-noeol_3crlf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf-noeol_3crlf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf-noeol_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf-noeol_3crlf.txt) |
| `ignore_eof_1lf_2lf-noeol_3lf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf-noeol_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf-noeol_3lf-noeol.txt) |
| `ignore_eof_1lf_2lf-noeol_3lf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf-noeol_3lf.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf-noeol_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf-noeol_3lf.txt) |
| `ignore_eof_1lf_2lf_3crlf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf_3crlf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf_3crlf-noeol.txt) | [CRLF, no final newline · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf_3crlf-noeol.txt) |
| `ignore_eof_1lf_2lf_3crlf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf_3crlf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf_3crlf.txt) | [CRLF · 6 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf_3crlf.txt) |
| `ignore_eof_1lf_2lf_3lf-noeol.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf_3lf-noeol.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf_3lf-noeol.txt) | [LF, no final newline · 3 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf_3lf-noeol.txt) |
| `ignore_eof_1lf_2lf_3lf.txt` | [LF · 4 B](tests/Data/Compare/Dir1/ignore_eof_1lf_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir2/ignore_eof_1lf_2lf_3lf.txt) | [LF · 4 B](tests/Data/Compare/Dir3/ignore_eof_1lf_2lf_3lf.txt) |
