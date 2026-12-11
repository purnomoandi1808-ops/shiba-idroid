# ROADMAP.md — SHIBA iDroid

Status per 2026-12-12. Legenda: ✅ selesai · 🔄 berjalan · ⛔ terblokir · ⏳ belum

## Phase 1 — Repository Audit
| Item | Status |
|---|---|
| Clone upstream `tiann/iDroid` @ v0.5 (`45d4d35`) | ✅ |
| Preserve upstream remote (origin + upstream) | ✅ |
| Branch `shiba-dev`, `shiba-mali`, `shiba-stable` | ✅ |
| License diperiksa (GPL-3.0 + pengecualian) | ✅ |
| Peta modul | ✅ `docs/shiba/ARCHITECTURE.md` |
| Laporan build | ✅ `docs/shiba/BUILD.md` |
| Analisis Pixel 8 | ✅ `docs/shiba/PIXEL8.md` |
| Analisis GPU Mali | ✅ `docs/shiba/GPU-MALI.md` |
| Roadmap | ✅ dokumen ini |
| **Tidak ada source upstream diubah** | ✅ |

## Phase 2 — Lingkungan Development
| Item | Status |
|---|---|
| Verifikasi dependency (terukur) | ✅ |
| Environment checker otomatis | 🔄 `tools/pixel8-check/env-check.sh` |
| Install: ninja, clang, go | ⏳ **butuh approval sudo** |
| Install NDK 29 | ⏳ butuh approval (sdkmanager) |
| Set ANDROID_HOME / ANDROID_NDK | ⏳ |
| rustup + nightly + target aarch64-linux-android | ⏳ (GPU) |

## Phase 3 — Build Linux Pertama
| Komponen | Status |
|---|---|
| `ikernel` | ⛔ menunggu NDK + ninja |
| `fwprep` (host + Android) | ⛔ menunggu Go |
| APK (`app/`) | ⛔ menunggu NDK (sebagian) |
| `guest/audio`, `guest/dns`, `guest/installer` | ⛔ **butuh macOS + Xcode — tidak bisa di Linux** |
| `gpu-host` | ⛔ menunggu Rust |

## Phase 4 — APK SHIBA
Branding, ikon, setup wizard, compatibility checker, diagnostik CPU/GPU/RAM/storage,
kontrol runtime, status boot, error reporting, debug log, recovery.
⏳ Menunggu Phase 3 (APK bisa dibangun) — desain bisa dimulai sekarang.

## Phase 5 — Integrasi Pixel 8
⛔ Menunggu perangkat tersambung (`adb devices` saat ini kosong).
Output wajib: `tools/pixel8-check/` → `pixel8-report.json`.

## Phase 6 — Boot iOS Pertama
⛔ Menunggu firmware (IPSW) — **butuh approval** (unduh properti/vendor).
Rencana: ikuti prosedur fwprep upstream; CPU rendering sebagai fallback.

## Phase 7 — Akselerasi GPU
⛔ Menunggu Phase 5 (data Vulkan).
Dilarang menyentuh vendor partition / blob driver tanpa rencana yang direview.

## Phase 8 — Rilis Stabil
⏳ Checksums, reproducible build, catatan rilis, dokumentasi instalasi.
Perhatikan **TRADEMARKS.md** — build modifikasi wajib ganti nama/paket/ikon.

## Blocker utama saat ini

| # | Blocker | Tipe |
|---|---|---|
| 1 | Ninja, Clang, Go belum terpasang | butuh **approval sudo** |
| 2 | NDK 29 belum ada | butuh approval (download) |
| 3 | Komponen guest (audio/dns/installer) butuh macOS+Xcode | **tidak bisa diatasi di Linux** |
| 4 | Pixel 8 belum tersambung | butuh Bos colok perangkat |
| 5 | IPSW firmware | butuh approval unduh |
