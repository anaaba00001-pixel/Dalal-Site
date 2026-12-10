# نشر دلال على Vercel وFirebase

## Firebase

1. فعّل **Authentication → Sign-in method → Email/Password**.
2. أنشئ **Realtime Database**، ثم ضع رابطها وWeb API Key في متغيرات Vercel.
3. ثبّت Firebase CLI وشغّل `firebase deploy --only database` لنشر `database.rules.json`.
4. أضف نطاق `*.vercel.app` الفعلي في **Authentication → Settings → Authorized domains**.
5. أنشئ أول حساب من واجهة دلال. انسخ UID من Authentication ثم غيّر `users/<UID>/role` إلى `admin` مرة واحدة من Firebase Console. لا يوجد تسجيل عام كمدير.

> قاعدة `spots` مقروءة للعامة حتى يتمكن الزائر من الاستكشاف. لا تضع معلومات شخصية أو أسرارًا في سجلات الأماكن.

## Vercel

اربط المستودع بمشروع Vercel. يقرأ Vercel الإعدادات من `vercel.json` ويبني Flutter Web تلقائيًا. أضف المتغيرات التالية لكل من Preview وProduction:

| المتغير | النوع | القيمة |
|---|---|---|
| `FIREBASE_DB_URL` | عام للواجهة | رابط Realtime Database |
| `FIREBASE_API_KEY` | عام للواجهة والخادم | Firebase Web API key |
| `FIREBASE_PROJECT_ID` | خادم فقط | Project ID |
| `GEMINI_API_KEY` | سر خادمي | مفتاح Gemini |
| `GOOGLE_PLACES_API_KEY` | سر خادمي | مفتاح Places API (New) |
| `DALAL_WEB_ORIGINS` | خادم فقط | روابط Preview/Production المفصولة بفواصل عند استخدام نطاقات إضافية |
| `DALAL_GA_ID` | بناء اختياري | معرّف Google Analytics؛ لا يعمل إلا بعد موافقة المستخدم |

قيّد Firebase Web API key من Google Cloud على واجهات Firebase المطلوبة والنطاقات المصرح بها. لا تضف مفتاح Gemini أو Google Places إلى `.env` أو إلى Flutter.

## بيانات البداية

لا تستورد حسابات `firebase_seed.json` بوصفها حسابات دخول؛ Firebase Authentication هو مصدر الحسابات. يمكن استيراد الأماكن العامة فقط بعد مراجعتها، ومن حساب المدير أو عبر أداة موثوقة.

## تحقق ما قبل الإنتاج

شغّل محليًا عند توفر Flutter 3.41 أو أحدث:

```text
flutter pub get
dart analyze
flutter test
flutter build web --release
npm test
```

انشر Vercel Preview أولًا، واختبر التسجيل وتحديث الصفحة والرحلات الخاصة ولوحة المدير والبحث وتوليد الخطة، ثم رقِّ النشر إلى Production.

## المراقبة والنسخ الاحتياطي

Vercel enforces HTTPS and automatically provisions TLS certificates after DNS verification. The repository also sends HSTS, CSP, clickjacking, referrer and permissions headers. In **Vercel Firewall → Configure**, add a distributed rate-limit rule for `/api/*` that returns HTTP 429; the in-function limits are defense in depth, not a replacement for the platform WAF.

تُرسل أخطاء Flutter المنقحة إلى `/api/telemetry/error` وتظهر كسجلات JSON في Vercel Logs، مع حد طلبات يمنع الإغراق. اربط Vercel Log Drain أو تنبيهات المشروع بخدمة المراقبة التي تعتمدها للإشعارات الفورية.

يشغّل workflow باسم `firebase-backup.yml` نسخة يومية مشفرة من Realtime Database. قبل تفعيله أضف أسرار GitHub: `GCP_WORKLOAD_IDENTITY_PROVIDER` و`GCP_BACKUP_SERVICE_ACCOUNT` و`FIREBASE_DB_URL` و`BACKUP_ENCRYPTION_PASSWORD`. امنح حساب الخدمة صلاحية قراءة قاعدة البيانات فقط، واحتفظ بكلمة التشفير خارج GitHub أيضًا لاختبار الاستعادة دوريًا.
