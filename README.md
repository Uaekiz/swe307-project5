# SWE 307 Big Data — Project 5 (ETL with Apache NiFi & Hive)

**Teslim:** 24 Aralık 2026 Perşembe (derste)  
**Mimari:** EC2-1 (MongoDB) + EC2-2 (MySQL) → Ana Makine (NiFi → HDFS → HiveQL)

## Ekip ve Sorumluluklar
| Kişi | Rol | Klasör |
| :--- | :--- | :--- |
| Kişi 1 | Bulut Kaynakları (EC2-1 MongoDB, EC2-2 MySQL) | `cloud/` |
| Kişi 2 | Ana Makine — Hadoop HDFS, YARN, MySQL Metastore, Hive | `hadoop-hive/` |
| Kişi 3 | Ana Makine — Apache NiFi ETL Akışları | `nifi/` |
| Kişi 4 | HiveQL Şemaları, 3 Analitik Sorgu, Doğrulama ve Rapor | `hadoop-hive/`, `docs/` |

## Klasör Yapısı
- `data/`: `emp.csv`, `dept.csv`, `expense.csv`
- `cloud/`: Veritabanı şema ve import scriptleri (şifresiz)
- `hadoop-hive/`: Config özetleri, `schema.hql`, `analytics.hql`
- `nifi/`: `flow.json` export ve kurulum/akış notları
- `docs/`: Yol haritası PDF'i

## Kural
- Parola, `.pem` anahtarı ve gerçek bağlantı URI'ları repoya **yüklenmez**.
- Tüm kurulum ve canlı demo tek bir ana makinede yürütülür.

## İlerleme Kontrolü
- [ ] CSV dosyaları `data/` içine eklendi ve kolonlar doğrulandı
- [ ] EC2-1 MongoDB (`expense`) hazır ve bağlantı bilgileri özelden paylaşıldı
- [ ] EC2-2 MySQL/MariaDB (`emp`, `dept`) hazır ve bağlantı bilgileri özelden paylaşıldı
- [ ] Ana makinede HDFS + Hive + Metastore hazır
- [ ] NiFi 3 kaynaktan veriyi JSON olarak HDFS'ye yazdı
- [ ] HiveQL tabloları ve 3 analitik sorgu bağımsız olarak doğrulandı
- [ ] Demo provası tamamlandı