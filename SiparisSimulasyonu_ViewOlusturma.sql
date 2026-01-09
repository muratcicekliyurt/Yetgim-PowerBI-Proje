
--SİPARİŞ SİMÜLASYONU 
DO $$
DECLARE
    -- Değişkenler
    v_musteri_id INT;
    v_siparis_id INT;
    v_urun_id INT;
    v_fiyat NUMERIC;
    v_siparis_tarihi TIMESTAMP;
    v_kargo_firmasi VARCHAR;
    v_durum VARCHAR;
    
    -- Döngü kontrolü
    start_date DATE := '2025-01-01';
    end_date DATE := '2025-12-31';
    curr_date DATE;
    current_month INT;
    
    daily_order_count INT;
    items_in_cart INT;
    
    i INT;
    j INT;
    
    arr_kargo TEXT[] := ARRAY['Kolay Gelsin', 'Hepsijet', 'DHL eCommerce', 'Yurtiçi Kargo', 'Aras Kargo', 'Sürat Kargo', 'PTT Kargo'];
    
    arr_durum TEXT[] := ARRAY[
        'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi',
        'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi',
        'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi',
        'Teslim Edildi', 'Teslim Edildi', 'Teslim Edildi', 'İade Edildi', 'İptal Edildi'
    ]; 

BEGIN
    -- TABLOLARI TEMİZLE
    TRUNCATE TABLE siparis_detay RESTART IDENTITY CASCADE;
    TRUNCATE TABLE siparisler RESTART IDENTITY CASCADE;

    -- Tarih Döngüsü
    curr_date := start_date;
    
    WHILE curr_date <= end_date LOOP
        
        current_month := EXTRACT(MONTH FROM curr_date);

        -- MEVSİMSELLİK
        IF current_month = 11 THEN daily_order_count := floor(random() * 30 + 20);
        ELSIF current_month = 12 THEN daily_order_count := floor(random() * 15 + 15);
        ELSIF current_month = 9 THEN daily_order_count := floor(random() * 15 + 10);
        ELSIF current_month IN (6, 7, 8) THEN daily_order_count := floor(random() * 7 + 5);
        ELSE daily_order_count := floor(random() * 10 + 8);
        END IF;

        -- Günlük Siparişler
        FOR i IN 1..daily_order_count LOOP
            
            -- Rastgele Müşteri
            SELECT musteri_id INTO v_musteri_id FROM musteriler ORDER BY random() LIMIT 1;

            -- Sipariş Detayları
            v_siparis_tarihi := curr_date + (floor(random() * 50000) || ' seconds')::interval;
            v_kargo_firmasi := arr_kargo[floor(random() * array_length(arr_kargo, 1) + 1)];
            
            IF curr_date > '2025-12-28' THEN
                v_durum := (ARRAY['Hazırlanıyor', 'Kargoda'])[floor(random() * 2 + 1)];
            ELSE
                v_durum := arr_durum[floor(random() * array_length(arr_durum, 1) + 1)];
            END IF;

            -- Sipariş Ekle
            INSERT INTO siparisler (musteri_id, siparis_tarihi, kargo_firmasi, durum)
            VALUES (v_musteri_id, v_siparis_tarihi, v_kargo_firmasi, v_durum)
            RETURNING siparis_id INTO v_siparis_id;

            -- Sepet
            items_in_cart := floor(random() * 4 + 1);
            
            FOR j IN 1..items_in_cart LOOP
                
                -- OPTİMİZE EDİLMİŞ ÜRÜN SEÇİMİ
                SELECT urun_id, satis_fiyati INTO v_urun_id, v_fiyat
                FROM urunler
                WHERE 
                    -- Tarih Kısıtlamaları
                    NOT (
                        (current_month < 2 AND urun_adi ILIKE '%S25%') OR
                        (current_month < 3 AND urun_adi ILIKE '%Xiaomi 15%') OR
                        (current_month < 7 AND urun_adi ILIKE '%Watch 8%') OR
                        (current_month < 9 AND (
                            urun_adi ILIKE '%iPhone 17%' OR 
                            urun_adi ILIKE '%Ultra 3%' OR
                            urun_adi ILIKE '%Series 11%' OR
                            urun_adi ILIKE '%AirPods Pro 3%' OR
                            urun_adi ILIKE '%iPad%M4%'
                        ))
                    )
                ORDER BY random() 
                LIMIT 1;
                
                -- Eğer ürün bulunduysa ekle
                IF v_urun_id IS NOT NULL THEN
                    INSERT INTO siparis_detay (siparis_id, urun_id, miktar, birim_fiyat, indirim)
                    VALUES (
                        v_siparis_id, 
                        v_urun_id, 
                        (CASE WHEN v_fiyat < 1000 THEN floor(random()*2+1) ELSE 1 END),
                        v_fiyat, 
                        (CASE WHEN current_month = 11 THEN 0.10 ELSE 0 END)
                    );
                END IF;

            END LOOP;

        END LOOP;
        
        curr_date := curr_date + 1;
    END LOOP;
END $$;



-- VIEW OLUŞTURMA

CREATE OR REPLACE VIEW view_satis_analizi AS
SELECT 
    s.siparis_id,
    s.siparis_tarihi,
    
    EXTRACT(YEAR FROM s.siparis_tarihi) as yil,
    EXTRACT(MONTH FROM s.siparis_tarihi) as ay,
    TO_CHAR(s.siparis_tarihi, 'TMDay') as gun_adi,
    
  
    m.ad || ' ' || m.soyad as musteri_ad_soyad,
    m.sehir,
    m.cinsiyet,
    EXTRACT(YEAR FROM AGE(current_date, m.dogum_tarihi)) as yas,
    
    
    k.kategori_adi,
    u.marka,
    u.urun_adi,
    u.urun_id,
    
  
    sd.miktar,
    sd.birim_fiyat,
    sd.indirim,
    (sd.miktar * sd.birim_fiyat) as brüt_tutar, 
    
   
    s.durum,
    s.kargo_firmasi

FROM siparisler s
JOIN siparis_detay sd ON s.siparis_id = sd.siparis_id
JOIN musteriler m ON s.musteri_id = m.musteri_id
JOIN urunler u ON sd.urun_id = u.urun_id
JOIN kategoriler k ON u.kategori_id = k.kategori_id;


CREATE OR REPLACE VIEW view_marka_performans AS
SELECT 
    k.kategori_adi,
    u.marka,
    COUNT(DISTINCT s.siparis_id) as siparis_sayisi,
    SUM(sd.miktar) as toplam_satis_ad,
    SUM(sd.miktar * sd.birim_fiyat) as toplam_ciro
FROM siparisler s
JOIN siparis_detay sd ON s.siparis_id = sd.siparis_id
JOIN urunler u ON sd.urun_id = u.urun_id
JOIN kategoriler k ON u.kategori_id = k.kategori_id
WHERE s.durum = 'Teslim Edildi' 
GROUP BY 1, 2
ORDER BY toplam_ciro DESC;