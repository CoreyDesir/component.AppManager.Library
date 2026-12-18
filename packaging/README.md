# AppImage Downloader packaging

Build scripts and metadata for **deb**, **rpm**, **Flatpak**, **Snap**, and **AppImage**.

Version is taken from `meson.build` (currently **2026.12.18**).

## GitHub Actions

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) | PR into `main`, push to `CS.*`, called by release | Meson compile + headless `--version` smoke test |
| [`.github/workflows/release.yml`](../.github/workflows/release.yml) | Push/merge to `main`, tag `v*`, or **Run workflow** | Run CI, then build deb, rpm, Flatpak, Snap, AppImage; publish a GitHub Release on tags |

**Cut a release:**

```bash
git tag v2026.12.18
git push origin v2026.12.18
```

The release workflow uploads all five package types to the GitHub Release page.
Manual runs (`workflow_dispatch`) build artifacts without creating a release unless the ref is a `v*` tag.

---

## Quick start

From the repository root:

```bash
chmod +x scripts/build-packages.sh packaging/make-dist.sh packaging/appimage/build-appimage.sh scripts/install-appimage-tools.sh
./scripts/build-packages.sh deb
./scripts/build-packages.sh rpm
./scripts/build-packages.sh flatpak
./scripts/build-packages.sh snap
./scripts/build-packages.sh appimage
./scripts/build-packages.sh all
```

Artifacts are written under `dist/` unless noted otherwise.

See [docs/deployment/20261218.deployment.appimagedownloader.standalone-packaging.gemini-4-argon.md](../docs/deployment/20261218.deployment.appimagedownloader.standalone-packaging.gemini-4-argon.md) for per-format manifests, host dependencies, and install commands.
