# 🌐 مترجم ذكي — Flutter Translation App

تطبيق ترجمة بـ Flutter بيستخدم **LibreTranslate API** مجاناً مع **Hive** للكاش المحلي.

---

## ✨ Features

| Feature | التفاصيل |
|---|---|
| 🌍 **ترجمة متعددة اللغات** | 15+ لغة عبر LibreTranslate |
| 💾 **Hive Caching** | لو الكلمة اترجمت قبل كده مش هتروح للـ API |
| 🔍 **بحث عن مشابهات** | بتكتب كلمة وبيجيب اللي زيها من الكاش |
| ⚡ **Real-time search** | السيرش بيشتغل وأنت بتكتب |
| 🔄 **Swap Languages** | تبديل لغة المصدر والهدف بزر واحد |
| 📋 **History Screen** | سجل كل الترجمات المحفوظة |
| ❌ **Error Handling** | رسائل خطأ واضحة لكل حالة |
| 🌙 **Dark Mode** | دعم الوضع الليلي |

---

## 🏗️ Project Structure

```
lib/
├── models/
│   ├── translation_model.dart      # Hive model
│   ├── translation_model.g.dart    # Hive generated adapter
│   └── language_model.dart         # Language list
├── services/
│   ├── hive_cache_service.dart     # كل عمليات الكاش
│   ├── translation_api_service.dart# HTTP + LibreTranslate
│   └── translation_provider.dart   # Provider (state management)
├── screens/
│   ├── home_screen.dart            # الشاشة الرئيسية
│   └── history_screen.dart         # شاشة السجل
├── widgets/
│   ├── language_picker_sheet.dart  # Bottom sheet اختيار اللغة
│   ├── similar_words_widget.dart   # شريط الكلمات المشابهة
│   └── error_banner.dart           # رسائل الخطأ
├── utils/
│   └── exceptions.dart             # Custom exceptions
└── main.dart
```

---

## ⚠️ Error Handling

الـ exceptions المُعرَّفة في `utils/exceptions.dart`:

| Exception | متى تُرمى |
|---|---|
| `NoInternetException` | مفيش اتصال بالإنترنت |
| `ApiException` | الـ API رجع error (400, 429, 500...) |
| `TimeoutException` | الطلب خد وقت أكتر من 15 ثانية |
| `InvalidInputException` | النص فاضي أو أكبر من 5000 حرف |
| `SameLanguageException` | المصدر والهدف نفس اللغة |
| `CacheException` | خطأ في Hive |

---

## 🚀 Setup

### 1. إضافة الـ dependencies
```bash
flutter pub get
```

### 2. LibreTranslate API
البرنامج بيستخدم `https://libretranslate.com` — تقدر:
- **تشغله مجاناً** بدون API key (rate-limited)
- تاخد **API key مدفوع** من [libretranslate.com](https://libretranslate.com)
- **تعمل Self-host** باستخدام Docker:
  ```bash
  docker run -ti --rm -p 5000:5000 libretranslate/libretranslate
  ```
  وتغير الـ `_baseUrl` في `translation_api_service.dart` لـ `http://localhost:5000`

### 3. تشغيل التطبيق
```bash
flutter run
```

---

## 🔧 How Caching Works

```
User types text
     ↓
searchSimilar() → بيجيب من Hive كلمات قريبة (Levenshtein + substring)
     ↓
User presses "ترجم"
     ↓
getTranslation() → هل موجود في Hive؟
     ↓ YES                    ↓ NO
يعرض من الكاش          يروح للـ API
(icon: storage)         ↓
                   يحفظ في Hive
                        ↓
                   يعرض النتيجة
                   (icon: cloud_done)
```

---

## 📦 Dependencies

```yaml
hive: ^2.2.3             # Local key-value DB
hive_flutter: ^1.1.0     # Flutter integration
http: ^1.1.0             # HTTP requests
provider: ^6.1.1         # State management
connectivity_plus: ^5.0.2 # Check internet
```
