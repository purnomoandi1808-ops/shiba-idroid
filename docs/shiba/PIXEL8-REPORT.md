# PIXEL8-REPORT.md — Hasil Probe Perangkat Nyata

Dijalankan lewat adb pada **2026-12-12 19:54 JST**. Semua nilai di bawah **dibaca dari perangkat**,
bukan diasumsikan.

## Identitas

| Field | Nilai |
|---|---|
| Serial | `43151FDJH003G9` |
| Model | **Pixel 8** |
| Codename | `shiba` |
| Android | **17** (SDK 37) |
| Build | `google/shiba/shiba:17/CP4A.261105.040.A1/16581829:user/release-keys` |
| ABI | `arm64-v8a` |

## Kernel & CPU

```
Linux localhost 6.1.172-android14-11-g8d0115b07367-ab16385437 #1 SMP PREEMPT aarch64
```

Kernel **6.1.172** > floor upstream 5.13 ✅

Fitur CPU terdeteksi:
`fp asimd evtstrm aes pmull sha1 sha2 crc32 atomics fphp asimdhp cpuid asimdrdm jscvt fcma lrcpc dcpop sha3 sm3 sm4 asimddp sha512 sve asimdfhm dit uscat ilrcpc flagm sb paca pacg dcpodp sve2 ... bti`

| Syarat | Status |
|---|---|
| **LSE atomics** (`atomics`) | ✅ **ADA** |
| **PAuth** (`paca`, `pacg`) | ✅ **ADA** |
| SVE2 | ✅ ada |
| BTI | ✅ ada |

## Memori & storage

| Item | Nilai | Syarat upstream | Verdict |
|---|---|---|---|
| RAM total | **7.754.764 kB ≈ 7,4 GiB** | 8 GB | ⚠️ **di bawah** (7,4 GiB efektif) |
| RAM tersedia | 1.478.020 kB ≈ **1,4 GiB** | — | ⚠️ ketat |
| Storage bebas `/data` | **32 GB** | **50 GB** | ❌ **TIDAK CUKUP** |

## GPU — Vulkan (dari `cmd gpu vkjson`)

| Field | Nilai |
|---|---|
| deviceName | **Mali-G715** |
| API version | **1.4** |
| driverVersion | 226504704 |
| Extension terdeteksi | **120** |

### Fitur penentu (syarat upstream)

| Fitur | Nilai | Syarat | Verdict |
|---|---|---|---|
| `VK_EXT_robustness2` | PRESENT | wajib | ✅ |
| **`nullDescriptor`** | **1** | wajib | ✅ **LOLOS** |
| **`logicOp`** | **1** | wajib | ✅ **LOLOS** |
| **`dualSrcBlend`** | **1** | wajib | ✅ **LOLOS** |
| `VK_KHR_synchronization2` | PRESENT | umum | ✅ |
| `VK_EXT_descriptor_indexing` | PRESENT | umum | ✅ |
| `VK_EXT_extended_dynamic_state` | PRESENT | umum | ✅ |
| `VK_EXT_attachment_feedback_loop_layout` | tidak ada | → workaround upstream tersedia | ℹ️ |
| `VK_EXT_rasterization_order_attachment_access` | ada, semua nilai **0** | fitur tidak aktif | ℹ️ workaround tersedia |

**Kesimpulan GPU:** Pixel 8 **memenuhi seluruh floor render Mali** yang dinyatakan upstream.
Mali-G715 di perangkat ini adalah **GPU yang sama** dengan yang sudah diuji upstream di Pixel 9a
dan Pixel 9 Pro XL. Akselerasi hardware **layak dicoba**.

## Keamanan

`SELinux: Enforcing`

## Ringkasan verdict

| Aspek | Verdict |
|---|---|
| Arsitektur & ABI | ✅ lolos |
| Kernel | ✅ lolos (6.1.172) |
| LSE & PAuth | ✅ lolos |
| Vulkan floor | ✅ **lolos penuh** |
| GPU Mali-G715 | ✅ **layak akselerasi** |
| RAM 8 GB | ⚠️ **mepet — 7,4 GiB** |
| **Storage 50 GB** | ❌ **hanya 32 GB bebas** |

## Blocker yang harus diselesaikan Bos

1. **Storage**: perlu **≥50 GB bebas** di `/data`; saat ini 32 GB (77 GB terpakai dari 110 GB).
   → Hapus data/aplikasi, atau pindahkan media ke kartu/cloud.
2. **RAM**: 8 GB nominal = batas minimum upstream. Tidak bisa diubah; berarti jangan menjalankan
   aplikasi berat lain bersamaan.
