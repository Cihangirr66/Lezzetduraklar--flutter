# 🍽️ Lezzet Durakları

Lezzet Durakları, kullanıcıların çevresindeki restoranları, kafeleri ve yerel lezzet noktalarını keşfetmelerini sağlayan modern bir gastronomi keşif uygulamasıdır. Uygulama, konum tabanlı hizmetler ve kullanıcı dostu arayüzü sayesinde şehirdeki en iyi lezzet duraklarını kolayca bulmayı amaçlar.

---

## 📖 Proje Hakkında

Lezzet Durakları, gastronomi tutkunlarının yeni mekanlar keşfetmesini ve favori lezzet noktalarına daha hızlı ulaşmasını sağlayan bir platformdur.

Kullanıcılar:

* Yakındaki mekanları görüntüleyebilir
* Mekanları kategoriye göre filtreleyebilir
* Puanlara göre sıralama yapabilir
* Mekan detaylarını inceleyebilir
* Konuma göre en yakın işletmeleri keşfedebilir
* Favori mekanlarını görüntüleyebilir
* Modern ve kullanıcı dostu bir arayüz deneyimi yaşayabilir

---

## ✨ Özellikler

### 📍 Konum Tabanlı Keşif

* Kullanıcının mevcut konumunu alma
* Yakındaki mekanları listeleme
* Mesafeye göre sıralama

### 🍔 Mekan Yönetimi

* Mekan detay sayfası
* Kategori bazlı filtreleme
* Puan bazlı filtreleme
* Arama özelliği

### ⭐ Kullanıcı Deneyimi

* Modern Glassmorphism tasarım
* Light Mode ve Dark Mode desteği
* Responsive yapı
* Akıcı animasyonlar
* Kullanıcı dostu navigasyon

### 📊 Veri Yönetimi

* REST API entegrasyonu
* Dinamik veri çekme
* Güvenli veri yönetimi
* Hızlı listeleme ve filtreleme

### 🔐 Yönetim Paneli

* Admin paneli üzerinden mekan yönetimi
* Veri güncelleme işlemleri
* İçerik kontrolü
* Kullanıcı yönetimi

---

## 🛠️ Kullanılan Teknolojiler

### Mobil Uygulama

* Flutter
* Dart

### Backend

* Django
* Django REST Framework

### Veritabanı

* SQLite

### Diğer Teknolojiler

* REST API
* JSON
* Geolocator
* Google Maps Entegrasyonu
* Material Design 3

---

## 📂 Proje Mimarisi

```text
lib/
├── models/
├── services/
├── screens/
├── widgets/
├── providers/
├── utils/
├── theme/
└── main.dart
```

Backend tarafı:

```text
backend/
├── api/
├── mekanlar/
├── users/
├── media/
├── static/
└── manage.py
```

---

## 🚀 Kurulum

### Flutter

```bash
git clone https://github.com/Cihangirr66/Lezzetduraklar--flutter.git

cd Lezzetduraklar--flutter

flutter pub get

flutter run
```

### Django Backend

```bash
git clone [backend-repository]

cd backend

python -m venv venv

venv\Scripts\activate

pip install -r requirements.txt

python manage.py migrate

python manage.py runserver
```

---

## 📱 Ekranlar

* Ana Sayfa
* Yakınımdaki Mekanlar
* Mekan Detay Sayfası
* Filtreleme Ekranı
* Favoriler
* Profil
* Admin Yönetim Paneli

---

## 🎯 Projenin Amacı

Bu proje, kullanıcıların şehirlerindeki gastronomi noktalarını keşfetmesini kolaylaştırmak ve yerel işletmelerin daha görünür hale gelmesini sağlamak amacıyla geliştirilmiştir.

Lezzet Durakları; konum tabanlı teknolojiler, modern kullanıcı deneyimi ve güçlü yönetim panelini bir araya getirerek hem kullanıcılar hem de işletmeler için değer üretmeyi hedeflemektedir.

---

## 🔮 Gelecek Güncellemeler

* Kullanıcı yorum sistemi
* Favorilere ekleme geliştirmeleri
* Gerçek zamanlı bildirimler
* Harita üzerinde gelişmiş filtreleme
* Yapay zeka destekli mekan önerileri
* QR menü entegrasyonu
* Fotoğraf yükleme sistemi
* Puanlama ve değerlendirme sistemi

---

## 👨‍💻 Geliştirici

**Cihangir Efe Besni**

11. Sınıf Yazılım Geliştiricisi

Kahramanmaraş Ticaret ve Sanayi Odası Mesleki ve Teknik Anadolu Lisesi

Bu proje eğitim, yazılım geliştirme ve kullanıcı deneyimi alanlarında kendimi geliştirmek amacıyla hazırlanmıştır.

---

## 📄 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

Tüm hakları saklıdır © 2026
