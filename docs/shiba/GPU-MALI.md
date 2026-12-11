# GPU-MALI.md — Investigasi Mali-G715 (Workstream 2)

> Audit Phase 1. **Belum ada pengukuran perangkat** — semua di bawah ini rencana + kutipan upstream.

## Fakta dari upstream

```
| Mali | Supported where the driver clears the runtime's floor
|        (tested on Mali-G715 / Pixel 9a and Pixel 9 Pro XL, and
|        Mali-G2 Ultra NX / Dimensity 9600 Pro, Vulkan 1.4);
|        Mali GPUs without VK_EXT_robustness2::nullDescriptor
|        (e.g. Mali-G720, Mali-G925) or logicOp/dualSrcBlend
|        still draw on the CPU and remain tracked in #28 (#103).
```

**Terjemahan operasional:**

| Fitur | Wajib? | Akibat bila tidak ada |
|---|---|---|
| `VK_EXT_robustness2` + `nullDescriptor` | **ya** | Render pindah ke CPU (bukan crash) |
| `logicOp` | **ya** | idem |
| `dualSrcBlend` | **ya** | idem |
| Vulkan 1.4 | ya (floor) | GPU dianggap di bawah batas |

**Penting:** ketiadaan fitur **tidak** menggagalkan boot — Metal/Metal2Vulkan jatuh ke
**CPU rendering**. Jadi boot iOS pertama tetap mungkin walau GPU belum lolos.

## Yang harus diukur di Pixel 8 (belum dilakukan)

- [ ] `VK_KHR_driver_properties` → driverName, driverInfo, apiVersion
- [ ] `VK_API_VERSION` yang dilaporkan
- [ ] Ada/tidaknya:
  - `VK_EXT_robustness2` + properti `nullDescriptor`
  - `VK_EXT_extended_dynamic_state` (dipakai Metal2Vulkan)
  - `logicOp` (fitur core, bukan extension)
  - `dualSrcBlend` (fitur core)
  - `VK_KHR_synchronization2`, `VK_EXT_descriptor_indexing` (umum dibutuhkan)
- [ ] Jumlah queue family, memory heap, `maxMemoryAllocationCount`

## Rencana tooling (`tools/pixel8-check/`)

Program kecil yang bisa dijalankan lewat:
1. **ADB + Vulkan helper** (bila tersedia), atau
2. **`vulkaninfo` di Android** (via Termux/NDK build), atau
3. **App kecil** yang ditambahkan ke APK SHIBA dan menulis JSON ke `files/dev/`.

Output: `gpu-report.json` → diparse jadi tabel lolos/tidak.

## Investigasi driver Mali (belum boleh dilakukan)

**Dilarang tanpa rencana terpisah yang direview:**
- Memodifikasi driver GPU proprietary (blob Mali di vendor partition)
- Menyentuh vendor partition
- Membongkar / menambal blob driver

Yang **boleh** dan akan dilakukan:
- Membaca **kapabilitas** yang dilaporkan driver (read-only).
- Membaca patch upstream `gpu/patches/` untuk memahami workaround resmi.
- Menguji jalur **CPU rendering** sebagai baseline.

## Urutan Workstream 2

1. Tool diagnostik Vulkan (tanpa menyentuh vendor).
2. Laporan kapabilitas GPU Pixel 8 (JSON).
3. Perbandingan CPU vs GPU rendering (FPS, waktu frame).
4. Analisis kesenjangan fitur vs kebutuhan Metal2Vulkan.
5. Laporan kelayakan akselerasi hardware.

## Risiko yang dinyatakan terus terang

1. **Belum ada bukti** Mali-G715 di Pixel 8 punya driver Vulkan 1.4 yang sama dengan Pixel 9a.
   GPU sama ≠ driver sama.
2. Bila fitur kurang, hasilnya **CPU rendering** — jalan tapi lambat (dan RAM 8 GB jadi tekanan).
3. Blob driver Mali **tidak boleh** disentuh tanpa rencana yang direview.
