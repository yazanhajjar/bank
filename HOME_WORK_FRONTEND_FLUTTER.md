# Home Work Front-End (Flutter) — UI/UX Requirements

هذا الملف يترجم متطلبات واجهات Android XML إلى Flutter بشكل تطبيقي وجاهز للتنفيذ.

## 1) الألوان (بديل `colors.xml`)

أنشئ ملف: `lib/core/theme/app_colors.dart`

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1565C0);     // Primary
  static const Color primaryDark = Color(0xFF003C8F); // PrimaryDark
  static const Color accent = Color(0xFFFFA000);      // Accent

  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Colors.white;
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFC62828);
}
```

---

## 2) النصوص العربية (بديل `strings.xml` بدون Hardcoded)

فعّل `flutter_localizations` واستخدم ARB.

أنشئ ملف: `lib/l10n/app_ar.arb`

```json
{
  "appName": "Home Work",
  "loginTitle": "تسجيل الدخول",
  "email": "البريد الإلكتروني",
  "password": "كلمة المرور",
  "signIn": "دخول",
  "forgotPassword": "نسيت كلمة المرور؟",
  "dashboard": "لوحة التحكم",
  "quickActions": "إجراءات سريعة",
  "transactions": "المعاملات",
  "addTransaction": "إضافة معاملة",
  "exchangeRates": "أسعار الصرف",
  "reports": "التقارير",
  "settings": "الإعدادات",
  "logout": "تسجيل الخروج",
  "deleteConfirmTitle": "تأكيد الحذف",
  "deleteConfirmMessage": "هل تريد حذف هذه المعاملة؟",
  "cancel": "إلغاء",
  "delete": "حذف",
  "successSaved": "تمت العملية بنجاح",
  "successDeleted": "تم حذف المعاملة بنجاح",
  "failedAction": "فشلت العملية، حاول مرة أخرى"
}
```

ثم استخدم النصوص عبر `AppLocalizations.of(context)!` فقط.

---

## 3) `activity_login.xml` -> `LoginScreen` (Flutter)

- تصميم أنيق: شعار + عنوان + حقول إدخال + زر أساسي.
- بدون نصوص مباشرة داخل الواجهة.
- استخدم `Form` و `TextFormField` و `FilledButton`.

**ملاحظات UI:**
- خلفية فاتحة (`AppColors.background`)
- الحقول داخل `Card` أو `Container` بحواف خفيفة.
- زر الدخول بعرض كامل.

---

## 4) `activity_main.xml` -> `MainScreen` مع `Drawer` + Dashboard

- `Scaffold` يحتوي:
  - `drawer: Drawer(...)`
  - `appBar` بعنوان `dashboard`
  - `body` = Dashboard فيه أزرار سريعة (Grid).

**العناصر المقترحة في الـ Drawer:**
- المعاملات
- أسعار الصرف
- التقارير
- الإعدادات
- تسجيل الخروج

**الأزرار السريعة في Dashboard:**
- إضافة معاملة
- عرض المعاملات
- أسعار الصرف
- التقارير

---

## 5) `fragment_transactions.xml` -> `TransactionsScreen`

- استخدم `ListView.builder` كبديل `RecyclerView`.
- استخدم `FloatingActionButton` لإضافة معاملة.

مثال الهيكل:

```dart
Scaffold(
  appBar: AppBar(title: Text(l10n.transactions)),
  body: ListView.builder(
    itemCount: transactions.length,
    itemBuilder: (_, i) => ListTile(
      title: Text(transactions[i].title),
      subtitle: Text(transactions[i].amountText),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _confirmDelete(context, transactions[i].id),
      ),
    ),
  ),
  floatingActionButton: FloatingActionButton(
    onPressed: _onAddTransaction,
    child: const Icon(Icons.add),
  ),
);
```

---

## 6) AlertDialog لتأكيد الحذف + Snackbar لرسائل النجاح/الفشل

```dart
Future<void> _confirmDelete(BuildContext context, String id) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(l10n.deleteConfirmTitle),
      content: Text(l10n.deleteConfirmMessage),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
      ],
    ),
  );

  if (ok == true) {
    final success = await deleteTransaction(id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? l10n.successDeleted : l10n.failedAction),
        backgroundColor: success ? AppColors.success : AppColors.error,
      ),
    );
  }
}
```

---

## 7) قفل التطبيق على Portrait فقط

في `main.dart`:

```dart
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const MyApp());
}
```

---

## 8) التحقق النهائي (Checklist)

- [ ] تعريف ألوان `Primary / PrimaryDark / Accent`.
- [ ] جميع النصوص داخل `ARB` عربي فقط (بدون Hardcoded).
- [ ] شاشة Login جاهزة.
- [ ] شاشة Main تحتوي `Drawer + Dashboard`.
- [ ] شاشة Transactions تحتوي `ListView + FAB`.
- [ ] `AlertDialog` لتأكيد الحذف.
- [ ] `Snackbar` لرسائل النجاح والفشل.
- [ ] التطبيق يعمل في الوضع العمودي فقط.
