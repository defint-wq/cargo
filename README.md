# Clothy Cargo
 
Flutter + Firebase дээр хийсэн ачаа хянах апп. ShopLite апп-тай нэг Firebase төсөл ашиглаж, захиалгыг ачаа болгон автоматаар бүртгэнэ.
 
- **Хэрэглэгч:** бүртгүүлэх, нэвтрэх, өөрийн ачааг хайх, төлөв болон явцыг харах
- **Админ:** бүх ачааг харах, жин оруулах, төлөв ахиулах
 
## 1. Ажиллуулах заавар

### Шаардлага
- Flutter SDK, Android Studio
 
### Алхам
```bash
flutter pub get
flutter run
```
 
### Тест
```bash
flutter analyze
flutter test
```
 
## 2. Админ эрхээр нэвтрэх
 
| Талбар | Утга |
|---|---|
| И-мэйл | `defint.exe@gmail.com` |
| Нууц үг | `Battamir@1` |
 
 
## 3. Оюутны код ба тариф
 
- **Оюутны код:** `24B1NUM0616`
- **Сүүлийн цифр:** `6`
- **Миний тариф:** `2500 + 100 × 6 = 3100` ₮/кг
 
| Дүрэм | Утга |
|---|---|
| 1 кг-ийн тариф | 2500 + 100 × (ачааны эзний оюутны кодын сүүлийн цифр) ₮ |
| Тээврийн үнэ | жин × тариф, бүхэл төгрөгт дугуйлна, хамгийн багадаа 3000₮ |
| Нийт үнэ | захиалгын үндсэн үнэ + тээврийн үнэ |
| Жин | 0-ээс их, 1000 кг хүртэл |
| Трак код | 8–20 латин үсэг, тоо, том үсгээр, давхардахгүй |
| Утас | 8 оронтой, 6–9-өөр эхэлнэ, давхардахгүй |
| Нууц үг | хамгийн багадаа 6 тэмдэгт |
 
Жишээ: код 7-оор төгссөн, жин 2 кг → 2 × 3200 = **6,400₮**
 
**Төлөвийн дараалал** (нэг алхмаар урагш, буцахгүй):
Бүртгүүлсэн → Агуулахад ирсэн → Тээвэрлэж байна → УБ-д ирсэн → Олгосон
 
## 4. Хавтасны бүтэц
 
```
lib/
├── main.dart                 # Firebase эхлүүлэх
├── app.dart, app/            # Root widget, provider-ууд
├── firebase_options.dart
├── core/                     # router, theme, тарифын тооцоо
├── models/                   # Parcel, ParcelStatus
├── data/                     # Firebase ба туршилтын repository, ShopLite mapper
├── providers/                # AuthProvider, ParcelProvider
├── screens/
│   ├── auth/                 # нэвтрэх, бүртгүүлэх
│   ├── home/, home_shell/    # нүүр хуудас, доод цэс
│   ├── parcels/              # ачааны жагсаалт
│   ├── add/                  # бүртгэл
│   └── profile/              # профайл
└── widgets/                  # доод цэс ба ачааны дэлгэрэнгүй
test/                         # unit ба widget тестүүд
```
 
### Firestore бүтэц
| Зам | Агуулга |
|---|---|
| `users/{uid}` | нэр, утас, оюутны код |
| `users/{uid}/orders/{orderId}` | ShopLite захиалга |
| `cargos/{cargoId}` | ачаа, төлөв, жин, үнэ, түүх |
| `phoneIndexes/{phone}` | утасны давхардал шалгах |
 
## 5. Төлөв солих заавар
 
 
| Нүүр | Ачааны дэлгэрэнгүй | Жингийн мэдээлэл |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home_page.png" width="220"> | <img src="docs/screenshots/detail.png" width="220"> | <img src="docs/screenshots/weight.png" width="220"> |
 
| Төлөв солих | Олгосон төлөв | Түүх |
|:---:|:---:|:---:|
| <img src="docs/screenshots/ub_status.png" width="220"> | <img src="docs/screenshots/taken.png" width="220"> | <img src="docs/screenshots/history.png" width="220"> |
 

## 6. apk татах

``` build/app/outputs/flutter-apk/app-release.apk ```

## 7. Хийж амжаагүй зүйлс

- Нүүр хуудасны мэдэгдлийн (хонх) товч ажиллаагүй байгаа.
- И-мэйл баталгаажуулалт болон нууц үг сэргээх боломж байхгүй.
 