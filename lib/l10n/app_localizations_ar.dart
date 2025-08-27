// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مكتب المحامي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get profile => 'ملفي';

  @override
  String get nextAppointment => 'الموعد القادم';

  @override
  String get documents => 'الوثائق';

  @override
  String get recentDocuments => 'الوثائق الحديثة';

  @override
  String get recentNotifications => 'الإشعارات الحديثة';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'لغة التطبيق';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get noEvents => 'لا توجد أحداث قادمة';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get myDocuments => 'وثائقي';

  @override
  String get noCases => 'لا توجد قضايا';

  @override
  String get noDocs => '📂 لا توجد وثائق';

  @override
  String get openOrDownload => 'فتح / تنزيل';

  @override
  String get error => 'خطأ';

  @override
  String get documentUnavailable => 'الوثيقة غير متاحة (رابط فارغ)';

  @override
  String cannotOpenUrl(Object url) {
    return 'تعذر فتح الرابط: $url';
  }

  @override
  String caseTitle(Object number) {
    return 'قضية $number';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAffaires => 'قضاياي';

  @override
  String get navFactures => 'فواتيري';

  @override
  String get navCalendrier => 'التقويم';

  @override
  String get stats => 'إحصائيات';

  @override
  String get cases => 'قضايا';

  @override
  String get invoices => 'فواتير';

  @override
  String get upcomingEvents => 'الأحداث القادمة';

  @override
  String get noRecentDocs => 'لا توجد وثائق حديثة';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get hello => 'مرحباً';

  @override
  String get contract => 'عقد';

  @override
  String get close => 'إغلاق';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'الوصول إلى ملفاتك القضائية';

  @override
  String get loginUsernameHint => 'أدخل اسم المستخدم';

  @override
  String get loginPasswordHint => 'أدخل كلمة المرور';

  @override
  String get requiredField => 'حقل مطلوب';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get secureAppTagline => 'تطبيق آمن لمتابعة قضاياك';

  @override
  String get invalidCredentials => 'بيانات اعتماد غير صالحة أو خطأ في الاتصال';

  @override
  String connectionError(Object error) {
    return 'خطأ في الاتصال: $error';
  }

  @override
  String get loadingProfile => 'جارٍ تحميل الملف الشخصي...';

  @override
  String get noProfile => 'لا يوجد ملف شخصي';

  @override
  String get menu => 'القائمة';

  @override
  String get client => 'عميل';

  @override
  String get notProvided => 'غير مذكور';

  @override
  String get notDefined => 'غير محدد';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get contactInfo => 'معلومات الاتصال';

  @override
  String get addresses => 'العناوين';

  @override
  String get mainAddress => 'العنوان الرئيسي';

  @override
  String get secondaryAddress => 'العنوان الثانوي';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone1 => 'الهاتف 1';

  @override
  String get phone2 => 'الهاتف 2';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get firstName => 'الاسم';

  @override
  String get lastName => 'اللقب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get languageUpdated => 'تم تحديث اللغة';

  @override
  String get newBadge => 'جديد';

  @override
  String get markAsRead => 'وضع كمقروء';

  @override
  String get all => 'الكل';

  @override
  String get notificationsHint => 'ستظهر الإشعارات الجديدة هنا';

  @override
  String get notificationRenderError => 'خطأ في عرض الإشعار';

  @override
  String get justNow => 'الآن';

  @override
  String agoDays(Object count) {
    return 'قبل $count يوم';
  }

  @override
  String agoHours(Object count) {
    return 'قبل $count ساعة';
  }

  @override
  String agoMinutes(Object count) {
    return 'قبل $count دقيقة';
  }

  @override
  String get documentSingle => 'وثيقة';

  @override
  String get rdvAudience => 'جلسة محكمة';

  @override
  String get rdvConsultation => 'استشارة';

  @override
  String get rdvReunion => 'اجتماع تحضيري';

  @override
  String get rdvSignature => 'توقيع وثائق';

  @override
  String get rdvGeneric => 'موعد';

  @override
  String get quickAudiences => 'جلسات';

  @override
  String get quickJudicialSteps => 'المراحل القضائية';
}
