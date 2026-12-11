# BUILD-RESULTS.md — Hasil Build Linux (Phase 3)

Dijalankan pada Linux Mint 22.3, 2026-12-12. Semua hasil di bawah adalah **bukti eksekusi**, bukan rencana.

## Environment setelah instalasi

| Tool | Versi terukur |
|---|---|
| ninja | 1.11.1 |
| clang | Ubuntu clang 18.1.3 |
| go | go1.27.5 linux/amd64 (SHA256 terverifikasi terhadap go.dev) |
| NDK | 29.0.14206865 |
| build-tools | 35.0.0 + 36.0.0 |
| platforms | android-35, android-36 |

## Hasil build

| Komponen | Perintah | Hasil | Artefak |
|---|---|---|---|
| ikernel | `scripts/build.sh` | ✅ **SUKSES** (34/34, 1 warning) | `build/android/ikernel` — ELF 64-bit ARM aarch64, statically linked, 9.5 MB |
| fwprep (host) | `scripts/build-fwprep.sh` | ✅ **SUKSES** | `build/host/fwprep` — 12.4 MB, CLI berfungsi |
| fwprep (android) | idem | ✅ **SUKSES** | `build/android/fwprep` — 7.9 MB |
| APK | `scripts/build-apk.sh` | ✅ **SUKSES** | `build/apk/idroid.apk` — 6.46 MB, `dev.idroid.panel`, versionCode 230 |

### Verifikasi APK

```
package: name='dev.idroid.panel' versionCode='230' versionName='0.5-1-g9253431'
minSdkVersion:'26' targetSdkVersion:'33' compileSdkVersion='36'
lib/arm64-v8a/libikernel.so   9534280 bytes
```

## Komponen yang TIDAK bisa dibangun di Linux

`build-apk.sh` sendiri melaporkan:

```
build-apk.sh: no build/gpu: the app will draw on the CPU
build-apk.sh: no build/camera/ISP.mediacapture: guest camera unavailable
build-apk.sh: no build/guest-audio: iOS will have no sound device
build-apk.sh: no build/guest-installer/idroid-installd
build-apk.sh: no build/guest-dns/idroid-dns
```

| Komponen | Sebab | Dampak |
|---|---|---|
| `gpu/` (reims-vgpu, metal2vulkan) | butuh Rust + toolchain; belum dipasang | Render via **CPU** |
| `guest/audio` | **iOS SDK (macOS + Xcode)** | iOS **tanpa suara** |
| `guest/installer` | **iOS SDK** | Tidak bisa pasang IPA |
| `guest/dns` | **iOS SDK** | DNS untuk Network.framework tidak ada |
| `camera` | butuh komponen guest | Kamera guest tidak tersedia |

**Catatan:** GPU sebenarnya **bisa** dibangun di Linux (Rust), hanya belum diinstal. Tidak seperti komponen guest yang benar-benar butuh macOS.

## Warning yang tercatat

- `kernel/loader.cpp:819` — `getrandom` return value diabaikan (`-Wunused-result`). Bukan error.
- `app/jni/display.c:190` — cast pointer JNI incompatible. Bukan error.

## Kesimpulan

- **Jalur Linux tervalidasi**: ikernel + fwprep + APK semuanya dapat dibangun dan dipaketkan.
- **Batas keras**: audio/DNS/installer iOS hanya dari macOS.
- Langkah berikutnya: deploy APK ke Pixel 8 via adb, jalankan probe.
