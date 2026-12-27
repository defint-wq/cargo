# Clothy Cargo
 
Flutter + Firebase дээр хийсэн ачаа хянах апп. ShopLite апп-тай нэг Firebase төсөл ашиглаж, захиалгыг ачаа болгон автоматаар бүртгэнэ.
 
- **Хэрэглэгч:** бүртгүүлэх, нэвтрэх, өөрийн ачааг хайх, төлөв болон явцыг харах
- **Админ:** бүх ачааг харах, жин оруулах, үнэ бодох, төлөв ахиулах
 
## 1. Ажиллуулах заавар
 
### Шаардлага
- Flutter SDK, Android Studio эсвэл Xcode
- Android эсвэл iOS төхөөрөмж / эмулятор (web, desktop тохируулаагүй)
- Firebase төсөл: `shoplite-d9bcc`
 
### Алхам
```bash
flutter pub get
flutter run
```
 
### Firebase тохиргоо
1. **Authentication** → Sign-in method → **Email/Password** идэвхжүүлнэ.
2. **Firestore Database** үүсгэнэ.
3. **Firestore → Rules** дээр `firestore.rules` файлыг хуулж **Publish** хийнэ.
 
### Тест
```bash
flutter analyze
flutter test
```
 
## 2. Админы туршилтын бүртгэл
 
| Талбар | Утга |
|---|---|
| И-мэйл | `<админы и-мэйл>` |
| Нууц үг | `<туршилтын нууц үг>` |
 
Админ эрхийг Firebase Auth-ийн custom claim (`admin: true` эсвэл `role: "admin"`)-аар тодорхойлно. Console дээрээс тохируулах боломжгүй тул Admin SDK ашиглана:
 
```js
// set-admin.js  (npm install firebase-admin)
const admin = require('firebase-admin');
admin.initializeApp({
  credential: admin.credential.cert(require('./serviceAccountKey.json')),
});
 
admin.auth().getUserByEmail('<админы и-мэйл>')
  .then((u) => admin.auth().setCustomUserClaims(u.uid, { admin: true }))
  .then(() => console.log('OK'));
```
 
`serviceAccountKey.json` файлыг git-д **оруулахгүй**. Эрх өгсний дараа апп-аас гараад дахин нэвтэрнэ.
 
## 3. Оюутны код ба тариф
 
- **Оюутны код:** `<таны оюутны код>`
- **Сүүлийн цифр:** `<N>`
- **Миний тариф:** `2500 + 100 × <N> = <дүн>` ₮/кг
 
| Дүрэм | Утга |
|---|---|
| 1 кг-ийн тариф | 2500 + 100 × (ачааны эзний оюутны кодын сүүлийн цифр) ₮ |
| Тээврийн үнэ | жин × тариф, бүхэл төгрөгт дугуйлна, хамгийн багадаа 3000₮ |
| Нийт үнэ | захиалгын үндсэн үнэ + тээврийн үнэ |
| Жин | 0-ээс их, 1000 кг хүртэл, зөвхөн «Агуулахад ирсэн» төлөвт |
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
│   ├── auth/                 # нэвтрэх, бүртгүүлэх, профайл бүрдүүлэх
│   ├── home/, home_shell/    # нүүр хуудас, доод цэс
│   ├── parcels/              # ачааны жагсаалт
│   ├── add/                  # бүртгэл, тооцоолуур (цэснээс нуусан)
│   └── profile/              # профайл
└── widgets/                  # доод цэс, ачааны дэлгэрэнгүй
test/                         # unit ба widget тестүүд
```
 
Нэг файлд нэг class байхаар `part` / `part of` ашиглан хуваасан.
 
### Firestore бүтэц
| Зам | Агуулга |
|---|---|
| `users/{uid}` | нэр, утас, оюутны код |
| `users/{uid}/orders/{orderId}` | ShopLite захиалга |
| `cargos/{cargoId}` | ачаа, төлөв, жин, үнэ, түүх |
| `phoneIndexes/{phone}` | утасны давхардал шалгах |
 
## 5. Ашиглах заавар
 
Зургуудаа `docs/screenshots/` хавтсанд доорх нэрээр хийнэ.
 
| Нэвтрэх | Нүүр | Ачааны жагсаалт |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01_login.png" width="220"> | <img src="docs/screenshots/02_home.png" width="220"> | <img src="docs/screenshots/03_parcels.png" width="220"> |
 
| Ачааны дэлгэрэнгүй | Админ: жин, төлөв | Профайл |
|:---:|:---:|:---:|
| <img src="docs/screenshots/04_detail.png" width="220"> | <img src="docs/screenshots/05_admin.png" width="220"> | <img src="docs/screenshots/06_profile.png" width="220"> |
 
## 6. Хийж амжаагүй зүйлс
 
- Ачаа гараар бүртгэх болон үнэ тооцоолуурын дэлгэц цэснээс нуугдсан.
- «Хүргэлт захиалах» товч зөвхөн «удахгүй нээгдэнэ» гэсэн мэдэгдэл харуулна.
- Нүүр хуудасны мэдэгдлийн (хонх) товч ажиллахгүй.
- ShopLite захиалгад `basePriceMnt` байхгүй бол үндсэн үнэ 0 гарна.
- И-мэйл баталгаажуулалт, нууц үг сэргээх боломж байхгүй.
 