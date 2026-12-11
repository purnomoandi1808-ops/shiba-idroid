# BUILD.md — SHIBA iDroid

> Audit Phase 1. Status dependency **diukur langsung** di workstation ini, bukan diasumsikan.

## Workstation (terverifikasi)

| Item | Nilai terukur |
|---|---|
| OS | Linux Mint 22.3 (Zena), Ubuntu 24.04 base |
| Kernel | 7.0.0-34-generic (x86_64) |
| CPU | Intel Core i5-10210Y (8 thread, 1.00 GHz base) |
| RAM | 15 GiB total, ~9.3 GiB available |
| Disk | 238 GB, **163 GB bebas** |
| User | andiie |

## Toolchain — status aktual

| Tool | Dibutuhkan | Status | Catatan |
|---|---|---|---|
| git | ya | ✅ 2.43.0 | di `/usr/bin/git` (PATH OpenClaw menimpa dengan shim — pakai path absolut) |
| Node.js | tidak wajib | ✅ v24.23.0 | |
| Python 3 | ya | ✅ 3.12.3 | |
| Java JDK | ya | ✅ 21.0.13 | |
| CMake | ya | ✅ 3.28.3 | |
| **Ninja** | ya | ❌ **MISSING** | `sudo apt install ninja-build` |
| **Clang** | ya | ❌ **MISSING** | NDK membawa clang; untuk host perlu `clang` |
| **Rust / cargo** | GPU saja | ❌ **MISSING** | `rustup`, nightly, target `aarch64-linux-android` |
| **Go** | fwprep | ❌ **MISSING** | `sudo apt install golang` (cek versi di tools/fwprep/go.mod) |
| adb | ya | ✅ 1.0.41 | |
| fastboot | opsional | ✅ 34.0.4 | |
| Android SDK | ya | ⚠️ ADA di `~/Android/Sdk` | **env ANDROID_HOME belum diset** |
| Android platform | ya | ⚠️ android-35, android-36 | upstream minta **platform 36** ✅ |
| build-tools | ya | ⚠️ 35.0.0 | |
| **NDK** | ya | ❌ **MISSING** | butuh **NDK 29** |
| sdkmanager | ya | ⚠️ ada di cmdline-tools/latest | perlu PATH |
| gradle | tidak | — | **tidak dipakai** (app Java murni) |

## Blocker klasifikasi

### A. Bisa diperbaiki di Linux (aman, butuh approval sudo)
1. `ninja-build`, `clang`, `golang` via apt.
2. Android **NDK 29** via sdkmanager.
3. Env: `ANDROID_HOME=~/Android/Sdk`, `ANDROID_NDK=...`.
4. Rust + nightly + target android (hanya untuk GPU/Workstream 2).

### B. **WAJIB macOS + Xcode** — tidak bisa dibangun di Linux
| Komponen | Alasan |
|---|---|
| `guest/audio` | iOS SDK (arm64e, framework iOS) |
| `guest/dns` | iOS SDK |
| `guest/installer` | iOS SDK |
| `tests/guest` | iOS SDK |
| Metal bundle (`gpu/bundle`) | iOS SDK |

**Konsekuensi jujur:** APK hasil build Linux akan **kurang** komponen guest tersebut
(`build-apk.sh` akan mencetak apa yang hilang). Boot iOS **tetap bisa** secara teknis, tetapi
audio, DNS bridge, dan IPA installer **tidak akan berfungsi** sampai komponen itu dibangun
di Mac. Ini **bukan** bisa diakali di Linux.

### C. Yang **tetap bisa dibangun penuh di Linux** ✅
- `kernel/` → ikernel (CMake + NDK, C++20)
- `tools/fwprep/` → Go, untuk host (linux) dan Android
- `app/` → APK (Java + SDK, tanpa Gradle)
- `tests/host/`, `tests/abi/` (sebagian)
- `gpu-host` + `reims-vgpu`/`metal2vulkan` (Rust) — setelah rustup

## Perintah build (setelah dependency)

```sh
export ANDROID_HOME=$HOME/Android/Sdk
export ANDROID_NDK=$ANDROID_HOME/ndk/29.0.14206865
scripts/build.sh
scripts/build-fwprep.sh
scripts/build-apk.sh
```
