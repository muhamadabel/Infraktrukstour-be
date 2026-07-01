-- Data awal InfrastruktOur (kategori + contoh rencana pembangunan)

insert into public.categories (id,name,slug,color,icon,sort) values
('drainase','Drainase & Banjir','drainase','#0ea5e9','Waves',1),
('sampah','Pengelolaan Sampah','sampah','#16a34a','Recycle',2),
('rth','Ruang Terbuka Hijau','rth','#15803d','Trees',3),
('air','Air & Sanitasi','air','#06b6d4','Droplets',4),
('energi','Energi Terbarukan','energi','#f59e0b','Sun',5),
('jalan','Jalan & Transportasi','jalan','#64748b','Route',6)
on conflict (id) do nothing;

insert into public.projects (title,description,budget,category_id,region,status,origin,lat,lng) values
('Normalisasi Drainase Jl. Melati untuk Cegah Banjir Tahunan','Pengerukan dan pelebaran saluran drainase sepanjang 1,2 km yang selama ini meluap setiap musim hujan dan merendam 3 RT. Termasuk pembangunan biopori dan sumur resapan.',850000000,'drainase','Kel. Sukamaju','dikerjakan','pengusul',-7.782,110.367),
('Pembangunan Bank Sampah Induk & Pengolahan Kompos','Fasilitas pemilahan dan pengolahan sampah organik menjadi kompos untuk mengurangi beban TPA sekaligus membuka lapangan kerja bagi warga sekitar.',1200000000,'sampah','Kec. Cibinong','disetujui','pengusul',-7.79,110.39),
('Revitalisasi Taman Kota & Ruang Terbuka Hijau Alun-alun','Mengubah lahan terbengkalai menjadi taman publik ramah anak dan lansia, dengan jalur pejalan kaki, pohon peneduh, dan area olahraga.',2500000000,'rth','Kel. Merdeka','usulan','warga',-7.801,110.364),
('Instalasi Penerangan Jalan Umum Tenaga Surya (50 Titik)','Pemasangan PJU bertenaga surya di titik rawan gelap untuk meningkatkan keamanan sekaligus menekan tagihan listrik dan emisi karbon daerah.',600000000,'energi','Kel. Sukamaju','disetujui','pengusul',-7.775,110.375),
('Perbaikan Jaringan Air Bersih & Sanitasi RW 04-07','Perluasan jaringan air bersih untuk 320 KK yang masih mengandalkan sumur dangkal tercemar, dilengkapi sanitasi komunal layak.',980000000,'air','Kel. Tirta Mulya','dikerjakan','warga',-7.81,110.35),
('Pelebaran & Pengaspalan Jalan Penghubung Antar Dusun','Jalan penghubung 3 km yang rusak parah diperlebar dan diaspal, memangkas waktu tempuh dan biaya distribusi hasil tani warga.',1800000000,'jalan','Kel. Bukit Asri','selesai','pengusul',-7.76,110.40);
