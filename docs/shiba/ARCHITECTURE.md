# ARCHITECTURE.md — SHIBA iDroid

> Audit Phase 1. Dihasilkan dari inspeksi langsung `tiann/iDroid` @ `45d4d35` (v0.5).

## Ringkasan

iDroid menjalankan **user space iOS asli** (`iOS 27.2.1 / 24B156`, device `iPhone14,7`) secara
native di atas **arm64 Android**, di dalam aplikasi biasa, **tanpa root** dan **tanpa emulasi CPU**.

Itu berarti: **tidak ada kernel Linux yang dijalankan di dalam**. Yang berjalan adalah proses-proses
iOS asli (binary arm64e dari firmware Apple), diterjemahkan syscall-nya oleh `ikernel`.

## Empat pilar teknis

| Pilar | Path | Peran |
|---|---|---|
| `ikernel` | `kernel/` (C++20, static arm64) | Pengganti XNU. Menangkap `svc #0x80` lewat seccomp, menjawab syscall BSD, Mach trap, Mach IPC/MIG, kqueue/kevent, pthread workqueue, IOKit |
| Proses & state | — | Tiap proses iOS = proses Linux (`fork`). State kernel bersama (port, pesan, process table, surface) disimpan di satu **shared memory arena** |
| `fwprep` | `tools/fwprep/` (Go + cgo LZFSE) | Menyiapkan IPSW: buka image AEA/APFS, siapkan dyld shared cache, bangun registry IOKit dari device tree, inisialisasi Data volume |
| Rendering | `gpu/` | Metal berjalan di atas Android Vulkan via `reims-vgpu` + `metal2vulkan`; **fallback ke CPU rendering** kalau tidak tersedia |

## Peta modul

| Path | Isi |
|---|---|
| `kernel/` | ikernel: traphandler, BSD syscall, Mach, VM, IOKit, IOSurface, host link. `kernel/gen/` = tabel generated |
| `app/` | Android app `dev.idroid.panel` — **Java murni, TANPA Gradle**, build via `scripts/build-apk.sh`. Berisi setup guide, boot, display relay, touch, audio, IPA installer |
| `guest/` | Kode yang jalan DI DALAM iOS (arm64e, butuh iOS SDK): `audio/` (speaker+haptics), `dns/` (IPv4 bridge), `installer/` (daemon IPA) |
| `gpu/` | `gpu-host`, patch `reims-vgpu`/`metal2vulkan`, stub kompat bundle Metal, test & perf script |
| `tools/fwprep/` | Tool persiapan firmware, dibangun untuk Android dan host |
| `fw/` | Analisis firmware (`isa_census.py`) |
| `scripts/` | Build, deploy, boot, test, symbolication |
| `tests/` | `guest/` (test arm64e), `abi/` (bandingkan jawaban ikernel vs XNU), `host/` (unit test ikernel) |
| `docs/` | `architecture.md`, `building.md`, `development.md`, `gpu/` |

## Alur build

```
scripts/build.sh            -> build/android/ikernel        (NDK + CMake + Ninja)
scripts/build-fwprep.sh     -> build/{android,host}/fwprep  (Go)
scripts/build-audio.sh      -> build/guest-audio            (iOS SDK — macOS!)
scripts/build-dns.sh        -> build/guest-dns              (iOS SDK — macOS!)
scripts/build-installer.sh  -> build/guest-installer        (iOS SDK — macOS!)
scripts/build-apk.sh        -> build/apk/idroid.apk         (Java + SDK)
```

## Model eksekusi aplikasi (penting)

- App `dev.idroid.panel` hanya bisa mengeksekusi binary yang dikemas jadi native library (`lib/arm64/lib*.so`).
- Namun `adb shell run-as dev.idroid.panel` bisa mengeksekusi binary di `files/dev/` — jalur iterasi cepat tanpa rebuild APK.

## Aturan tidak bisa dilanggar (dari AGENTS.md upstream)

1. **Tidak boleh commit** firmware Apple, library, shared cache, plist, image, device tree, kunci/sertifikat, bypass proteksi.
2. Setiap file sumber baru **wajib** header `SPDX-License-Identifier:` baris 1 (default `GPL-3.0-or-later`).
3. Setiap commit **wajib** `Signed-off-by:` (`git commit -s`).
4. `tools/fwprep` = satu-satunya sumber kebenaran persiapan firmware.
5. Patch GPU **hanya** di `gpu/patches/`; `work/` dan `build/` tidak pernah di-commit.
