# zLife (Milestone 1 — belum diuji)

Game open-world life simulation Android 3D. Developer: FADHIL LUQMAN ZEIN.
Engine: **Godot 4.3** (renderer Mobile/Vulkan, GDScript). Seluruh aset prosedural/original.

## Status jujur
Kode ini ditulis tanpa Godot/Android SDK dan **belum pernah dikompilasi, dijalankan, atau diuji**.
Kemungkinan ada error sintaks/konfigurasi yang harus diperbaiki di run pertama.

## Build lokal
1. Pasang Godot 4.3 + Export Templates 4.3, JDK 17, Android SDK (Editor Settings > Export > Android).
2. Buka folder ini di Godot, jalankan (F5) untuk tes di desktop (WASD/Space/Shift sebagai fallback).
3. Project > Export > Android > Export Project (debug) → `build/zLife-Android.apk`.

## Build via GitHub Actions
Push ke GitHub; workflow `Build zLife Android` menghasilkan artifact `zLife-Android` (`zLife-Android.apk`).
Jika workflow gagal, APK tidak ada — baca log, lalu perbaiki.

## Ada di Milestone 1 (ditulis, belum teruji)
Splash black hole (shader) · Menu + Settings (disimpan) · Continue · Kota 3D prosedural ·
Pemain third-person (kapsul placeholder) · Kontrol sentuh multi-touch · Siang/malam · Autosave.

## Belum ada
Animasi karakter · NPC · Kendaraan · Misi · Chess Challenge (Zeein466) · Audio · Terjemahan bahasa ·
Occlusion culling/LOD/pooling · Profiling di OPPO A98 5G.
