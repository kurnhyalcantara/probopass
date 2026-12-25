# probopass

Kontrak gRPC terpusat untuk service backend cash management, beserta stub Go
hasil generate. Repo ini tidak memuat logika bisnis maupun kontrak REST.

## Struktur

```
proto/probopass/<modul>/v1/   # kontrak
gen/go/                       # stub Go, di-commit, jangan diubah manual
```

## Aturan

- gRPC hanya untuk RPC antar service backend dan streaming. Kapabilitas untuk
  BFF diekspos lewat REST di service, tanpa anotasi `google.api.http`.
- RPC unary antar service ditempatkan di `Internal<Modul>Service`, terpisah dari
  service streaming.
- Perubahan yang tidak kompatibel dirilis di package versi baru, mis.
  `probopass.<modul>.v2`.

## Mengubah kontrak

1. Ubah atau tambah file di `proto/probopass/<modul>/v1/`.
2. Jalankan `make format lint breaking generate build`.
3. Commit `proto/` dan `gen/` bersamaan.

`make breaking` membandingkan dengan branch `main`, jadi baru bisa dipakai
setelah ada commit pertama.

Butuh Go 1.26+ dan [Buf CLI](https://buf.build/docs/installation). Plugin
generator dikunci di `go.mod` dan dijalankan secara lokal.

## Pemakaian lokal

Module ini belum dipublikasikan. Service memakainya dari folder sebelah:

```
replace github.com/kurnhyalcantara/probopass => ../probopass
```
