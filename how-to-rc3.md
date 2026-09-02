# How to install Docker Sandboxes RC3 (`v0.42.0-rc3`)

`v0.42.0-rc3` is a **release candidate**: a signed prerelease published to
[`docker/sbx-releases`](https://github.com/docker/sbx-releases/releases/tag/v0.42.0-rc3)
on 2026-08-31. It has passed staged validation (installation, update and E2E tests),
but it is not the stable channel — the latest stable release is `0.39.0`.

Distribution differs per platform, and this is the single most important thing to know
before you start:

| Platform | RC3 channel | Notes |
|---|---|---|
| macOS (Apple silicon) | Homebrew cask `docker/tap/sbx@rc` | RCs *are* published to the tap |
| Windows (x64) | `DockerSandboxes.msi` from the GitHub release | RCs are **not** published to WinGet — `winget install Docker.sbx` still gives you `0.39.0` |

You do **not** need Docker Desktop or Docker Engine to run `sbx`.

---

## 1. Prerequisites

### macOS

- macOS Sonoma (14) or later
- Apple silicon (the cask declares `depends_on arch: :arm64` — there is no Intel build)

### Windows

- Windows 11
- A 64-bit Intel or AMD processor
- **Windows Hypervisor Platform** turned on. In an elevated PowerShell prompt:

  ```powershell
  Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All
  ```

  Reboot when prompted. If Windows is itself a VM or a VDI desktop, the host must expose
  virtualization extensions (nested virtualization) — otherwise sandboxes fail to start with
  *"the Windows Hypervisor Platform is unavailable"*, and no amount of re-enabling the feature
  helps.

---

## 2. Install on macOS

The `sbx@rc` cask tracks the newest RC and currently points at `0.42.0-rc3`.

```bash
# Homebrew requires third-party taps to be trusted explicitly
brew trust docker/tap

# sbx@rc conflicts with the stable and nightly casks — remove whichever you have
brew uninstall --cask sbx 2>/dev/null || true
brew uninstall --cask sbx@nightly 2>/dev/null || true

brew install --cask docker/tap/sbx@rc
```

Verify:

```bash
sbx version
```

The cask stops a running daemon on uninstall/upgrade for you, so no manual `sbx daemon stop`
is needed on this path.

> **The cask is a moving target.** When `v0.42.0-rc4` is published, `brew upgrade` moves
> `sbx@rc` forward. If you must stay pinned to RC3 specifically, use the manual install below —
> pinned `sbx@<version>` casks exist only for stable releases.

### macOS: manual install (pin to RC3 exactly, or skip Homebrew)

Two artifacts carry the same payload — a `bin/`, `libexec/` and `completions/` tree:

- `DockerSandboxes-darwin.dmg` — signed and notarized disk image
- `DockerSandboxes-darwin.tar.gz` — plain archive

```bash
VERSION=v0.42.0-rc3
curl -fL -o sbx-rc3.tar.gz \
  "https://github.com/docker/sbx-releases/releases/download/$VERSION/DockerSandboxes-darwin.tar.gz"

mkdir -p ~/.docker/sbx-rc3
tar -xzf sbx-rc3.tar.gz -C ~/.docker/sbx-rc3

# sbx resolves its companion binaries relative to its own location, so bin/ and
# libexec/ must stay siblings. Symlink the binary rather than copying it out.
ln -sf ~/.docker/sbx-rc3/bin/sbx /usr/local/bin/sbx

sbx version
```

To verify what you downloaded before installing it:

```bash
shasum -a 256 sbx-rc3.tar.gz   # compare against the release page
```

The published SHA-256 for the DMG is:

```
a6711dfcc0259a5dc1aa979e81357d79668114c9f4723e3b19271ad70d9b0ded  DockerSandboxes-darwin.dmg
```

If Gatekeeper blocks a manually downloaded archive, clear the quarantine attribute:
`xattr -dr com.apple.quarantine ~/.docker/sbx-rc3`.

---

## 3. Install on Windows

WinGet only carries stable releases, so install the MSI from the release directly. Pick one:

| Installer | Scope | Installs to | PATH | Admin |
|---|---|---|---|---|
| `DockerSandboxes.msi` | current user | `%LOCALAPPDATA%\DockerSandboxes` | user PATH | no |
| `DockerSandboxesMachine.msi` | all users | `%ProgramFiles%\DockerSandboxes` | system PATH | **yes** |

Use the per-user MSI unless you are managing the install for a whole machine — it is the same
package WinGet ships.

### Download

Either click the asset on the
[release page](https://github.com/docker/sbx-releases/releases/tag/v0.42.0-rc3), or:

```powershell
$version = 'v0.42.0-rc3'
$msi = "$env:TEMP\DockerSandboxes.msi"
Invoke-WebRequest -UseBasicParsing `
  -Uri "https://github.com/docker/sbx-releases/releases/download/$version/DockerSandboxes.msi" `
  -OutFile $msi
```

### Verify the download

```powershell
(Get-FileHash -Path $msi -Algorithm SHA256).Hash
```

Expected values for RC3:

```
6606A5A331225FDAAD16795B424D624343B2215C98711E5085914A64A410D9C4  DockerSandboxes.msi
ECC90D6B2D841B1C773B6517F5D662C4755FDB8721D3A9A3D497FA46476CD7A6  DockerSandboxesMachine.msi
```

### Install

Double-click the MSI, or install from the command line:

```powershell
# per-user
msiexec /i $msi /quiet

# machine-wide — run from an elevated prompt
msiexec /i "$env:TEMP\DockerSandboxesMachine.msi" /quiet
```

`msiexec` returns before the install finishes. If you are scripting this, wait for it:

```powershell
$proc = Start-Process msiexec.exe -ArgumentList '/i', $msi, '/quiet' -Wait -PassThru
if ($proc.ExitCode -ne 0) { throw "msiexec failed with exit code $($proc.ExitCode)" }
```

Then **open a new terminal** so the updated PATH is picked up, and verify:

```powershell
sbx version
```

### If you already have `sbx` from WinGet

The MSI shares its upgrade code with the WinGet package, so it upgrades your `0.39.0`
installation in place. Stop the daemon first to avoid a locked-file prompt:

```powershell
sbx daemon stop
```

If the installer refuses with *"A newer version of Docker Sandboxes is already installed"*
— or silently leaves the old version behind when moving between two RCs of the same
`0.42.0` line — uninstall first (Settings → Apps → Docker Sandboxes, or
`msiexec /x` with the product code), then install RC3.

---

## 4. Sign in and run

Signing in is required on every platform:

```bash
sbx login          # opens a browser for Docker OAuth
```

Then run your first sandbox:

```bash
cd ~/my-project
sbx run claude
```

If something does not come up, `sbx diagnose` checks virtualization support, the daemon,
the socket, permissions and disk space, and prints a hint per failing check.

---

## 5. Going back to stable

**macOS:**

```bash
brew uninstall --cask sbx@rc
brew install --cask docker/tap/sbx      # 0.39.0
```

**Windows:**

```powershell
sbx daemon stop
# uninstall RC3 via Settings → Apps → Docker Sandboxes, then:
winget install Docker.sbx --version 0.39.0
```

Note that RC3 is *newer* than stable `0.39.0`, and a newer build may migrate on-disk daemon
state. A downgrade is not a supported path: if sandboxes misbehave after going back, run
`sbx reset -f` to clear local sandboxes and state, and recreate them.

---

## 6. What is in RC3 (worth knowing before you test)

Two changes in this release will be visible immediately:

- **Breaking:** `sbx ports --publish` and kit-declared ports now default to `tcp4` instead of
  dual-stack `tcp`. A published port no longer listens on `::1` unless you name the protocol
  (`--publish 8080:3000/tcp`). This is what makes `http://localhost:<port>/` reach a sandbox
  service that only listens on IPv4.
- `sbx run <sandbox-kit-ref>` now accepts a kit reference as the agent positional. The old
  `sbx run <kit-name> --kit <ref>` form is deprecated; `--kit` is for mixins now.
- The built-in `droid`, `copilot` and `kiro` agents were removed — run them as community kits
  (`sbx run docker.io/sbx/droid-kit:latest`, and likewise for the other two).
- Windows gains a machine-wide MSI (the `DockerSandboxesMachine.msi` above) for
  administrator-managed installs.

The full notes are on the
[release page](https://github.com/docker/sbx-releases/releases/tag/v0.42.0-rc3).

---

## 7. Reporting problems

RC feedback is the point of an RC. File bugs against
[`docker/sbx-releases`](https://github.com/docker/sbx-releases/issues) and include:

- `sbx version` output (so the RC is identifiable)
- the platform and install method used
- `sbx diagnose` output where the failure is environmental

Docker employees can also use the internal Slack channel `#team-coding-agent-sandboxes`.

## References

- Install documentation: <https://docs.docker.com/ai/sandboxes/install/>
- Product documentation: <https://docs.docker.com/ai/sandboxes/>
- RC3 release: <https://github.com/docker/sbx-releases/releases/tag/v0.42.0-rc3>
