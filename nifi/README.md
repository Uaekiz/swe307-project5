# Apache NiFi ETL Akışları (`Project5_ETL`)

Bu klasör, EC2-1 (MongoDB) ve EC2-2 (MySQL) üzerindeki kaynak verileri NDJSON (satır başına tek JSON nesnesi) formatında ana makinedeki HDFS dizinlerine aktaran Apache NiFi akış tanımını içerir.

## Çalışma Ortamı
- **Apache NiFi:** `2.13.0` (`~/opt/nifi-2.13.0`, izole Java 21 / Temurin ile)
- **Eklenen NAR Paketleri:** `nifi-hadoop-nar`, `nifi-hadoop-libraries-nar` (`2.13.0`)
- **Arayüz Adresi:** `https://localhost:8443/nifi` (`nifi.web.https.host=0.0.0.0`)

## Akış Mimarisi (`flow.json`)
`Project5_ETL` Process Group altında 3 paralel ETL hattı ve ortak bir hata hunisi (`Funnel`) bulunur:

| Kaynak | İşlemci Zinciri | Hedef HDFS Yolu | Çıktı Dosyası | Doğrulanan Kayıt |
| :--- | :--- | :--- | :--- | ---: |
| MySQL (`big25.dept`) | `Extract_MySQL_dept` (`ExecuteSQLRecord`) → `Set_Filename_dept` (`UpdateAttribute`) → `Load_HDFS_dept` (`PutHDFS`) | `/data/big25/dept` | `dept.json` | 4 |
| MySQL (`big25.emp`) | `Extract_MySQL_emp` (`ExecuteSQLRecord`) → `Set_Filename_emp` (`UpdateAttribute`) → `Load_HDFS_emp` (`PutHDFS`) | `/data/big25/emp` | `emp.json` | 14 |
| MongoDB (`big25.expense`) | `Extract_Mongo_expense` (`GetMongoRecord`, `Projection: {"_id": 0}`) → `Set_Filename_expense` (`UpdateAttribute`) → `Load_HDFS_expense` (`PutHDFS`) | `/data/big25/expense` | `expense.json` | 176 |

### Controller Services
- **`DBCPConnectionPool`:** MySQL JDBC bağlantısı (`Validation Query: SELECT 1`).
- **`MongoDBControllerService`:** MongoDB bağlantısı (`authSource=big25`).
- **`JsonRecordSetWriter`:** MySQL akışları (`dept`, `emp`) için `One Line Per Object` (NDJSON) ve `Inherit Record Schema`.
- **`JsonRecordSetWriter_expense`:** Şemasız MongoDB kayıtları (`expense`) için açık Avro şeması (`empno`, `date_time`, `description`, `type`, `count`, `payment`) ile NDJSON çıktısı.

> Tüm `PutHDFS` işlemcileri `Conflict Resolution Strategy = replace` ve sabit dosya adıyla çalışır; tekrar çalıştırmalarda kayıt çoğalması (duplication) oluşmaz. Kaynak işlemcilerin zamanlaması güvenlik amaçlı `1 day` olarak ayarlıdır ve canlı demoda **Run Once** ile tetiklenir.

## Hive Uyumluluk Doğrulaması
HDFS'deki 3 dosya Apache Hive 4.0.1 üzerinde `STORED AS JSONFILE` harici tablolarla test edilmiştir:
- `dept`: **4** satır
- `emp`: **14** satır (`sal` ve `comm` alanları `DECIMAL(10,2)` olarak sorunsuz okundu)
- `expense`: **176** satır, `SUM(payment) = 154976.50`

## `flow.json` Yeniden İçe Aktarma Notu
Güvenlik gereği `flow.json` içindeki gerçek IP, kullanıcı adı ve parolalar yer tutucularla (`<MYSQL_HOST>`, `<MONGO_PASSWORD>` vb.) değiştirilmiştir. Akış başka bir NiFi örneğine aktarılırsa:
1. `Project5_ETL` → **Configure → Controller Services** ekranından `DBCPConnectionPool` ve `MongoDBControllerService` bağlantı bilgilerini yerel olarak doldurun.
2. 4 Controller Service'i **Enable** (`Service only`) yapın.
3. `Set_Filename_*` ve `Load_HDFS_*` işlemcilerini başlatıp (`Start`), 3 `Extract_*` işlemcisini **Run Once** ile çalıştırın.
