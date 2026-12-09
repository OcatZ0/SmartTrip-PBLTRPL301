<?php

// Only the rules this app uses; anything missing falls back to the framework's English lines.
return [

    'array' => 'Kolom :attribute harus berupa array.',
    'between' => [
        'array' => 'Kolom :attribute harus berisi :min sampai :max item.',
        'file' => 'Ukuran berkas :attribute harus :min sampai :max kilobyte.',
        'numeric' => 'Kolom :attribute harus bernilai :min sampai :max.',
        'string' => 'Kolom :attribute harus berisi :min sampai :max karakter.',
    ],
    'boolean' => 'Kolom :attribute harus bernilai benar atau salah.',
    'confirmed' => 'Konfirmasi kolom :attribute tidak cocok.',
    'current_password' => 'Kata sandi salah.',
    'date' => 'Kolom :attribute harus berupa tanggal yang valid.',
    'date_format' => 'Kolom :attribute harus sesuai format :format.',
    'different' => 'Kolom :attribute dan :other harus berbeda.',
    'distinct' => 'Kolom :attribute berisi nilai yang sama lebih dari sekali.',
    'email' => 'Kolom :attribute harus berupa alamat email yang valid.',
    'exists' => ':Attribute yang dipilih tidak valid.',
    'image' => 'Kolom :attribute harus berupa gambar.',
    'in' => ':Attribute yang dipilih tidak valid.',
    'integer' => 'Kolom :attribute harus berupa bilangan bulat.',
    'max' => [
        'array' => 'Kolom :attribute tidak boleh berisi lebih dari :max item.',
        'file' => 'Ukuran berkas :attribute tidak boleh lebih dari :max kilobyte.',
        'numeric' => 'Kolom :attribute tidak boleh lebih dari :max.',
        'string' => 'Kolom :attribute tidak boleh lebih dari :max karakter.',
    ],
    'mimes' => 'Kolom :attribute harus berupa berkas berjenis: :values.',
    'min' => [
        'array' => 'Kolom :attribute harus berisi paling sedikit :min item.',
        'file' => 'Ukuran berkas :attribute paling sedikit :min kilobyte.',
        'numeric' => 'Kolom :attribute paling sedikit :min.',
        'string' => 'Kolom :attribute paling sedikit :min karakter.',
    ],
    'numeric' => 'Kolom :attribute harus berupa angka.',
    'required' => 'Kolom :attribute wajib diisi.',
    'required_if' => 'Kolom :attribute wajib diisi bila :other bernilai :value.',
    'required_without' => 'Kolom :attribute wajib diisi bila :values tidak diisi.',
    'string' => 'Kolom :attribute harus berupa teks.',
    'unique' => ':Attribute sudah digunakan.',
    'uploaded' => 'Berkas :attribute gagal diunggah.',
    'url' => 'Kolom :attribute harus berupa URL yang valid.',

    'attributes' => [
        'name' => 'nama',
        'password' => 'kata sandi',
        'current_password' => 'kata sandi saat ini',
        'title' => 'judul',
        'num_days' => 'jumlah hari',
        'budget_total' => 'total anggaran',
        'start_date' => 'tanggal mulai',
        'daily_start_time' => 'jam mulai',
        'daily_end_time' => 'jam selesai',
        'places_id' => 'tempat',
        'comment' => 'komentar',
        'category_ids' => 'kategori',
    ],

];
