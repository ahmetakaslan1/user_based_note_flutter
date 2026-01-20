# 📱 User-Based Notes - Flutter Mobile App

Kullanıcı bazlı not yönetim sistemi için geliştirilmiş modern Flutter mobil uygulaması. NestJS backend API ([user-based-note-api](https://github.com/ahmetakaslan1/user-based-note-api)) ile entegre çalışır.

## 🎯 Özellikler

### 🔐 Kimlik Doğrulama

- Kullanıcı kaydı ve girişi
- JWT token tabanlı güvenlik
- Otomatik token yönetimi
- Şifre görünürlük toggle'ı

### 📝 Not Yönetimi

- **CRUD İşlemleri**: Oluştur, Oku, Güncelle, Sil
- Kategori ve etiket ataması
- Not detay/düzenleme ekranı
- Arama ve filtreleme

### 📂 Kategori Yönetimi

- Kategori oluşturma (isim + renk)
- Kategori düzenleme
- Kategori silme
- Renkli kategori gösterimi

### 🏷️ Etiket Yönetimi

- Etiket oluşturma
- Etiket düzenleme
- Etiket silme
- Çoklu etiket seçimi

## 🛠️ Teknolojiler

- **Flutter** - UI Framework
- **Riverpod** - State Management
- **GoRouter** - Navigation
- **Dio** - HTTP Client
- **flutter_secure_storage** - Token Storage
- **Google Fonts** - Typography

## 📁 Proje Yapısı

```
lib/
├── core/                          # Temel yapılandırma
│   ├── constants/                 # Sabitler (API URLs)
│   └── init/                      # Başlangıç yapılandırmaları
│       ├── network/               # Dio & Interceptor
│       └── theme/                 # Tema ayarları
├── features/                      # Özellik modülleri
│   ├── auth/                      # Kimlik doğrulama
│   │   ├── data/                  # Repository
│   │   ├── provider/              # State management
│   │   └── presentation/          # UI (Login, Register)
│   ├── notes/                     # Not yönetimi
│   │   ├── data/                  # Repository
│   │   ├── provider/              # State management
│   │   └── presentation/          # UI (List, Create, Detail)
│   ├── categories/                # Kategori yönetimi
│   │   ├── data/                  # Repository
│   │   ├── provider/              # State management
│   │   └── presentation/          # UI (Manage)
│   └── tags/                      # Etiket yönetimi
│       ├── data/                  # Repository
│       ├── provider/              # State management
│       └── presentation/          # UI (Manage)
└── product/
    └── models/                    # Veri modelleri
```

## 🚀 Kurulum

### Gereksinimler

- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- Android Studio / VS Code
- **Backend API** çalışıyor olmalı ([user-based-note-api](../user-based-note-api))

### Adımlar

1. **Bağımlılıkları yükleyin:**

```bash
flutter pub get
```

2. **Backend URL'ini ayarlayın:**
   `lib/core/constants/app_urls.dart` dosyasında `baseUrl`'i güncelleyin:

```dart
static const String baseUrl = 'http://YOUR_IP:3000/api';
```

3. **Uygulamayı çalıştırın:**

```bash
flutter run
```

## 🔗 Backend Entegrasyonu

Bu uygulama **user-based-note-api** NestJS backend'i ile çalışır.

### Backend Kurulumu

1. Backend projesine gidin: `cd ../user-based-note-api`
2. Bağımlılıkları yükleyin: `npm install`
3. Veritabanını ayarlayın (PostgreSQL)
4. Backend'i başlatın: `npm run start:dev`
5. Swagger: `http://localhost:3000/doc`

### API Endpoints

- **Auth**: `/api/auth/login`, `/api/auth/register`
- **Notes**: `/api/notes` (GET, POST, PATCH, DELETE)
- **Categories**: `/api/categories` (GET, POST, PATCH, DELETE)
- **Tags**: `/api/tags` (GET, POST, PATCH, DELETE)

## 📱 Kullanım

### İlk Kullanım

1. Uygulamayı açın
2. "Kayıt Ol" ile hesap oluşturun
3. Giriş yapın

### Not Oluşturma

1. Ana sayfada **+** butonuna tıklayın
2. Başlık ve içerik girin
3. İsteğe bağlı kategori ve etiket seçin
4. ✅ butonuna tıklayın

### Kategori/Etiket Yönetimi

1. Ana sayfada **⋮** menüye tıklayın
2. "Kategorileri Yönet" veya "Etiketleri Yönet" seçin
3. Yeni oluşturun veya mevcut olanları düzenleyin/silin

## 🎨 Ekran Görüntüleri

- **Login/Register**: Kullanıcı girişi ve kaydı
- **Notes List**: Tüm notlar (kategori ve etiketlerle)
- **Note Detail**: Not görüntüleme ve düzenleme
- **Create Note**: Yeni not oluşturma (kategori/etiket seçimi)
- **Manage Categories**: Kategori CRUD
- **Manage Tags**: Etiket CRUD

## 🔧 Yapılandırma

### Network Interceptor

Otomatik token ekleme ve hata yönetimi için `NetworkManager` kullanılır:

- Her istekte otomatik `Authorization: Bearer <token>` header'ı
- 401 hatalarında otomatik logout

### State Management

Riverpod ile global state yönetimi:

- `authProvider`: Kimlik doğrulama durumu
- `notesProvider`: Notlar listesi
- `categoriesProvider`: Kategoriler
- `tagsProvider`: Etiketler

## 📄 Lisans

MIT License

## 👨‍💻 Geliştirici

Bu proje, user-based-note-api backend'i ile birlikte çalışan tam özellikli bir mobil uygulamadır.

## 🐛 Bilinen Sorunlar

- Android emulator için `baseUrl` olarak `10.0.2.2` kullanın
- Fiziksel cihaz için bilgisayarınızın IP adresini kullanın
- iOS için `localhost` çalışabilir

## 📞 Destek

Sorun bildirmek veya öneride bulunmak için issue açabilirsiniz.
