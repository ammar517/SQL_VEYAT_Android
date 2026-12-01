# SQL VEYAT Android — v1.600.0

> **Eğitim ve yetkili test amaçlıdır.** Hedef sistemlerde yapılan tüm işlemler
> kullanıcının sorumluluğundadır. Yalnızca yetkiniz olan sistemlerde kullanın.

SQL VEYAT Python çekirdeğini Android'de çalıştıran terminal arayüzü.
Uygulama gömülü Python taşımaz; **Termux** üzerinden çalışır ve çıktıyı canlı akıtır.

---

## Nasıl çalışır

```
Flutter arayüzü
      ↓ MethodChannel
MainActivity (RUN_COMMAND intent)
      ↓
Termux içinde bash betiği → stdout dosyaya yazılır
      ↓ dosya poll + EventChannel
Flutter terminal ekranı (canlı akış)
```

- Süreçler **arka planda** çalışır; panelde durum ve süre görünür.
- Çıktı 250 ms'de bir okunur, 120 KB'de kırpılır.
- Komutlar `~/SQL_VEYAT` dizininde çalışır.

---

## Kurulum

### 1. Ön koşullar

1. [Termux](https://f-droid.org/packages/com.termux/) (F-Droid sürümü) kurun
2. [Termux:Boot](https://f-droid.org/packages/com.termux.boot/) kurun
3. Termux'u bir kez açıp kapatın (bootstrap tamamlansın)

### 2. Termux izni

Uygulama, Termux'ta komut çalıştırmak için `RUN_COMMAND` izni ister.

- Uygulamayı açın → panelde **"RUN_COMMAND izni yok"** bandı çıkarsa **İZİN VER**'e dokunun
- Termux ayarlarında **"Allow external apps"** seçeneğini açın
- Uygulamaya dönün → **YENİDEN KONTROL**

### 3. Çekirdeği hazırla

Panelde **Kur** düğmesine dokunun. Bu işlem:

```bash
git clone https://github.com/ammar517/SQL_VEYAT.git ~/SQL_VEYAT
cd ~/SQL_VEYAT && pip install -r requirements.txt
cp .env.example .env
```

`.env` içindeki `ADMIN_SIFRE` değerini değiştirmek için:

```bash
nano ~/SQL_VEYAT/.env
```

### 4. Başlat

Terminal sekmesinde:

```
sql
```

veya paneldeki **SQL_VEYAT** düğmesi.

---

## Ekranlar

| Sekme | İşlev |
|-------|-------|
| **Panel** | Termux durumu, arka plan süreçleri, hızlı işlemler |
| **Araçlar** | 23 gerçek komut: ping, dig, whois, curl, openssl, hash… |
| **Terminal** | Canlı çıktı, komut geçmişi, durdurma |
| **Projeler** | Oturum kayıtları, çıkış kodları, süreler |
| **Ayarlar** | Yazı boyutu, bağlantı, bakım |

---

## Terminal komutları

| Komut | İşlev |
|-------|-------|
| `yardim` | Komut listesi |
| `temizle` | Ekranı temizle |
| `sql` | SQL_VEYAT ana menüsü |
| `kur` | Depoyu klonla + bağımlılıkları kur |
| `git pull` | Güncelleme çek |

Diğer her şey doğrudan bash'e gider.

---

## Araçlar için ek paketler

Bazı araçlar Termux'ta ek paket ister:

```bash
pkg install dnsutils whois traceroute openssl-tool binutils
```

---

## Sorun giderme

**"Termux kurulu değil"**
Play Store sürümü değil, F-Droid sürümünü kullanın.

**"RUN_COMMAND izni yok"**
Termux → Ayarlar → *Allow external apps* açık olmalı. İzin verdikten sonra
uygulamayı tamamen kapatıp açın.

**Komut çalışıyor ama çıktı gelmiyor**
Termux'ta `bash` mevcut mu kontrol edin: `pkg install bash`.

**"Depo hazırlığı" başarısız**
Termux'ta `git` ve `python` kurulu olmalı:
`pkg install git python`.

**Uzun işlem kesiliyor**
Android pil optimizasyonunda Termux'u hariç tutun.

---

## Geliştirici

```bash
flutter pub get
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

APK, `main` dalına her push'ta GitHub Actions ile üretilir
(**Actions → Artifacts → sql-veyat-apk**).

---

## Destek

- **Telegram:** [t.me/+CCJ6lpyYEgkxYmRk](https://t.me/+CCJ6lpyYEgkxYmRk)
- **E-posta:** [sql.veyat@gmail.com](mailto:sql.veyat@gmail.com)
- **Geliştirici:** @BY_SADRAZAM
- **Çekirdek:** [github.com/ammar517/SQL_VEYAT](https://github.com/ammar517/SQL_VEYAT)
