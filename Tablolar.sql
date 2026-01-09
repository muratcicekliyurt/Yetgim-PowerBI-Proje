-- 1. KATEGORİLER TABLOSU
CREATE TABLE kategoriler (
    kategori_id SERIAL PRIMARY KEY,
    kategori_adi VARCHAR(100) NOT NULL
);

-- 2. MÜŞTERİLER TABLOSU
CREATE TABLE musteriler (
    musteri_id SERIAL PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    sehir VARCHAR(50),
    ulke VARCHAR(50) DEFAULT 'Türkiye',
    cinsiyet VARCHAR(10), -- 'Kadın', 'Erkek'
    dogum_tarihi DATE,    -- Yaş analizi için
    kayit_tarihi DATE DEFAULT CURRENT_DATE
);

-- 3. ÜRÜNLER TABLOSU
CREATE TABLE urunler (
    urun_id SERIAL PRIMARY KEY,
    urun_adi VARCHAR(150) NOT NULL,
    marka VARCHAR(50), 
    kategori_id INT REFERENCES kategoriler(kategori_id),
    alis_fiyati NUMERIC(10, 2) NOT NULL,
    satis_fiyati NUMERIC(10, 2) NOT NULL,
    stok INT DEFAULT 0,
    -- Basit bir veri kalite kuralı: Satış fiyatı alıştan düşük girilemesin
    CHECK (satis_fiyati >= alis_fiyati) 
);

-- 4. SİPARİŞLER TABLOSU
CREATE TABLE siparisler (
    siparis_id SERIAL PRIMARY KEY,
    musteri_id INT REFERENCES musteriler(musteri_id),
    siparis_tarihi TIMESTAMP NOT NULL,
    kargo_firmasi VARCHAR(50), 
    durum VARCHAR(20) CHECK (durum IN ('Hazırlanıyor', 'Kargoda', 'Teslim Edildi', 'İptal Edildi', 'İade Edildi'))
);

-- 5. SİPARİŞ DETAY TABLOSU
CREATE TABLE siparis_detay (
    detay_id SERIAL PRIMARY KEY,
    siparis_id INT REFERENCES siparisler(siparis_id),
    urun_id INT REFERENCES urunler(urun_id),
    miktar INT NOT NULL CHECK (miktar > 0),
    birim_fiyat NUMERIC(10, 2) NOT NULL, 
    indirim NUMERIC(4, 2) DEFAULT 0.00 
);