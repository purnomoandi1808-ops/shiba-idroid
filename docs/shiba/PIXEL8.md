# PIXEL8.md — Analisis Kompatibilitas Google Pixel 8

> Audit Phase 1. Setiap klaim dikutip dari dokumen upstream; yang belum terukur ditandai jelas.

## Ringkasan

| Aspek | Status | Dasar |
|---|---|---|
| Arsitektur | ✅ arm64 (Tensor G3 = 4× Cortex-A510 + 4× Cortex-X3, ARMv9) | spesifikasi publik |
| LSE atomics | ✅ **ada** — ARMv9 mewajibkan LSE; Cortex-X3/A510 (ARMv9) mendukungnya | upstream: "Older cores such as Cortex-A73/A53 lack them" → G3 jauh di atas itu |
| PAC/PAuth | ✅ ada (ARMv9 + Android 17) | |
| RAM | ⚠️ **8 GB** — tepat di **batas minimum** upstream | upstream: "8 GB of memory" |
| Storage | ⚠️ perlu **50 GB bebas** — harus diverifikasi di perangkat | upstream: "50 GB of free storage" |
| Kernel | ✅ Pixel 8 = Android 17, kernel 6.x (≥5.13) | upstream: "Linux 5.13 or later" |
| GPU | ✅ **Mali-G715** — **persis sama** dengan yang sudah diuji upstream di Pixel 9a & Pixel 9 Pro XL | upstream: "tested on Mali-G715 / Pixel 9a and Pixel 9 Pro XL" |
| Vulkan | ⚠️ perlu **1.4** di driver; harus diukur di perangkat | upstream: "(… Vulkan 1.4)" |

## Poin krusial

### 1. GPU — kabar terbaik
Upstream menyatakan Mali **didukung** bila driver memenuhi *runtime floor*:

> "Mali | Supported where the driver clears the runtime's floor (**tested on Mali-G715** / Pixel 9a
> and Pixel 9 Pro XL, and Mali-G2 Ultra NX / Dimensity 9600 Pro, Vulkan 1.4)"

Pixel 8 memakai **Mali-G715 MC10** — generasi yang **sama** dengan Pixel 9a/9 Pro XL.
Artinya jalur GPU bisa sangat mungkin berjalan, **tetapi wajib diverifikasi**:
- `VK_EXT_robustness2` dengan `nullDescriptor`
- `logicOp`
- `dualSrcBlend`
- Versi Vulkan driver (butuh 1.4)

> Upstream mencatat Mali **G720/G925** gagal karena tanpa `nullDescriptor`. **G715 bukan G720** —
> jadi tidak otomatis kena masalah itu. Harus diukur, bukan diasumsikan.

### 2. RAM 8 GB = batas minimum
Ini **tidak memberi kelonggaran**. iOS + Android host + ikernel harus muat. Konsekuensi:
- Jangan jalankan aplikasi berat lain saat boot iOS.
- Shared memory arena ikernel kemungkinan perlu diukur.
- Ini **risiko nyata**, bukan teori.

### 3. Belum diverifikasi terhadap perangkat fisik
Perangkat Pixel 8 **belum terhubung** ke workstation ini (`adb devices` kosong). Semua item
di bawah **belum** terukur:

- [ ] Kernel versi tepat
- [ ] Vulkan API version & driver version
- [ ] Daftar Vulkan extension (`robustness2`, `logicOp`, `dualSrcBlend`)
- [ ] Sisa storage (butuh ≥50 GB)
- [ ] ABI arm64 features (LSE, PAuth)
- [ ] Android security restrictions (SELinux, app data limits)

## Perbedaan dengan "Tensor device lain"

Upstream **tidak** menyatakan Pixel 8 didukung. Yang didukung (GPU) adalah **Mali-G715 di Pixel 9a /
9 Pro XL**. Kesamaan GPU **bukan** jaminan kesamaan:
- Kernel/ABI bisa berbeda antar generasi Tensor.
- Driver GPU berbeda versi walau GPU sama.
- Partisi & kebijakan SELinux berbeda.

**Karena itu, Phase 5 (integrasi Pixel 8) wajib menghasilkan laporan diagnostik nyata sebelum
ada klaim apa pun.**

## Rencana verifikasi (Phase 5)

1. `adb devices` → pastikan terdeteksi.
2. `adb shell getprop` → build, versi Android.
3. `adb shell uname -a` → versi kernel.
4. `adb shell cat /proc/cpuinfo` → fitur ABI.
5. `adb shell dumpsys SurfaceFlinger | grep -i vulkan` dan/atau probe Vulkan via helper.
6. `adb shell df -h /data` → storage bebas.
7. Kumpulkan ke **laporan JSON** (`tools/pixel8-check/`).
