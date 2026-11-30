# SQL VEYAT Android — v1.600.0

![SQL VEYAT](../screenshot.jpg)

> **Eğitim amaçlıdır** — SQL VEYAT Android, öğrenme ve pratik yapmak için geliştirilmiştir.
> Kullanım büyük ölçüde **kullanıcının sorumluluğundadır**.

## Özellikler

- 🖥️ **3D Glassmorphism UI** — Modern, estetik arayüz
- 💻 **Dahili Terminal** — Termux:Boot entegrasyonu, arka planda çalışır
- 🛠️ **Araçlar** — Network, Web, OSINT, Dosya analiz
- 📁 **Projeler** — Çalışma alanı yönetimi
- 📊 **Raporlar** — Sonuç merkezi
- ⚙️ **Ayarlar** — Tema, terminal, depolama

## Kurulum (Kullanıcı)

1. APK'yı indirin ve kurun
2. **Termux** ve **Termux:Boot** uygulamalarını kurun
3. SQL_VEYAT Python reposunu Termux'a klonlayın:
   ```bash
   git clone https://github.com/ammar517/SQL_VEYAT.git
   cd SQL_VEYAT
   pip install -r requirements.txt
   cp .env.example .env && nano .env
   ```
4. Uygulamayı açın → Terminal → `start` yazın

## Build (Geliştirici)

```bash
flutter pub get
flutter build apk --release
# APK: build/app/outputs/flutter-apk/app-release.apk
```

## GitHub Actions

Her `main` push'unda otomatik APK build edilir.
APK: **Actions → Artifacts → sql-veyat-apk**

## Destek

- **Telegram:** [t.me/+CCJ6lpyYEgkxYmRk](https://t.me/+CCJ6lpyYEgkxYmRk)
- **E-posta:** [sql.veyat@gmail.com](mailto:sql.veyat@gmail.com)
- **Geliştirici:** @BY_SADRAZAM
