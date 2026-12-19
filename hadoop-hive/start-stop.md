# SWE 307 Project 5 - Ana Makine Altyapısı

Sorumlu: Kişi 2 - Faruk Turnalı

## Kullanılan Teknolojiler

- WSL2 Ubuntu 22.04.5 LTS
- OpenJDK 11.0.33.1
- Apache Hadoop 3.3.6
- Apache Hive 4.0.1
- MySQL Server 8.0.46
- MySQL Connector/J 8.4.0

## İzole Kurulum Dizinleri

- Hadoop: ~/opt/hadoop-3.3.6
- Hive: ~/opt/apache-hive-4.0.1-bin
- Runtime: ~/swe307-project5-runtime
- Repo: ~/projects/swe307-project5

Mevcut Hadoop 3.4.2 ve GraalVM Java 17 kurulumları korunmuştur.
Project 5 için ayrı veri, log, PID ve konfigürasyon dizinleri kullanılır.

## Servis Adresleri

| Servis | Adres |
|---|---|
| HDFS RPC | hdfs://127.0.0.1:19000 |
| HDFS Web UI | http://localhost:19870 |
| YARN Web UI | http://localhost:18088 |
| MySQL | 127.0.0.1:3306 |
| Hive Metastore | thrift://127.0.0.1:9083 |
| HiveServer2 JDBC | jdbc:hive2://127.0.0.1:10000/default |
| HiveServer2 Web UI | http://localhost:10002 |

## Başlatma

    cd ~/projects/swe307-project5
    ./hadoop-hive/scripts/services.sh start

Başlatma sırası: MySQL, HDFS, YARN, Hive Metastore, HiveServer2.
NiFi bunların ardından Kişi 3 tarafından başlatılmalıdır.

## Durum Kontrolü

    ./hadoop-hive/scripts/services.sh status

## HiveSQL Bağlantı Kontrolü

    source ~/swe307-project5-runtime/env.sh
    beeline -u jdbc:hive2://127.0.0.1:10000/default -n faruk -e "SHOW DATABASES; SELECT 1;"

## Güvenli Durdurma

Önce NiFi akışları ve servisi durdurulmalıdır.
Aktif YARN görevleri tamamlandıktan sonra:

    ./hadoop-hive/scripts/services.sh stop

Ortak kullanılan MySQL servisi durdurulmaz.

## HDFS Veri Dizinleri

- /data/big25/expense
- /data/big25/emp
- /data/big25/dept

NiFi, ana makinedeki faruk kullanıcısı altında çalıştırılacaktır.
HDFS bağlantısı Project 5 konfigürasyon dosyalarını kullanmalıdır.

## Metastore ve Güvenlik

Metastore veritabanı: metastore_db
Şema sürümü: 4.0.0
MySQL kullanıcısı: project5_hive
MySQL bağlantısında SSL zorunludur.

Gerçek Hive parolası yalnızca yerel runtime konfigürasyonunda tutulur.
Repodaki hive-site.example.xml parola içermeyen örnektir.

Config dosyaları ana demo makinesine göre hazırlanmıştır.
Farklı makinede kullanılacaksa kullanıcı ve dizin yolları uyarlanmalıdır.

HiveServer2 bildirim API'si için faruk kullanıcısına yalnızca
loopback adresleri üzerinden sınırlı proxy yetkisi tanımlanmıştır.
Bildirim API yetkilendirmesi devre dışı bırakılmamıştır.

Hive MapReduce ve kimlik doğrulama yapılandırması yalnızca
bu yerel ders demosunun ihtiyaçlarına yöneliktir.

NameNode formatlama ve Metastore initSchema işlemleri tamamlanmıştır.
Normal başlatma veya durdurma sırasında tekrarlanmamalıdır.

## Doğrulama Sonuçları

19 Aralık 2026 itibarıyla:

- HDFS dosya yazma ve okuma: PASS
- HDFS FSCK: HEALTHY
- YARN WordCount: SUCCEEDED
- Hive Metastore doğrulaması: PASS (5/5)
- Metastore tablo sayısı: 83
- Beeline bağlantısı ve SQL sorguları: PASS
- NDJSON external table okuma: PASS
- Üç tabloluk JOIN ve aggregation: PASS
- YARN toplam test uygulamaları: 4/4 SUCCEEDED

Sentetik entegrasyon testi beklenen sonuçlarla eşleşmiştir:
ACCOUNTING: 1 işlem, 40.00
RESEARCH: 2 işlem, 126.00

Gerçek bulut verilerinin NiFi üzerinden aktarılması sonraki ekip aşamasıdır.

## Yeniden Başlatma Testi

19 Aralık 2026 tarihinde servisler durdurulup yeniden başlatılmıştır.

- Tek komutla başlatma: PASS
- HDFS ve YARN servisleri: PASS
- HDFS veri kalıcılığı ve FSCK: PASS
- Hive Metastore metadata kalıcılığı: PASS
- Beeline bağlantısı: PASS
- Sentetik veri setinin tekrar okunması: PASS

NodeManager kapanma süresi 5 saniyeden 30 saniyeye yükseltilmiştir.
