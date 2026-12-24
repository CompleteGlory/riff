// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(count) => "إضافة ${count}";

  static String m1(username) => "حظر @${username}؟";

  static String m2(text) => "أنت: ${text}";

  static String m3(name) => "أرسل إلى ${name} رسالة أو ملاحظة صوتية أو مقطوعة.";

  static String m4(count) =>
      "${Intl.plural(count, one: 'إعجاب واحد', two: 'إعجابان', few: '${count} إعجابات', other: '${count} إعجابًا')}";

  static String m5(username) =>
      "اكتب اسم المستخدم الخاص بك (${username}) للتأكيد";

  static String m6(duration) => "فيديو، ${duration}";

  static String m7(message) => "خطأ: ${message}";

  static String m8(count) =>
      "${Intl.plural(count, one: 'عضو واحد', two: 'عضوان', few: '${count} أعضاء', many: '${count} عضواً', other: '${count} عضو')}";

  static String m9(max) => "الحد الأقصى ${max} ملفات مسموح بها.";

  static String m10(filterLabel) => "لا توجد منشورات في \"${filterLabel}\" بعد";

  static String m11(query) => "لا توجد نتائج لـ \"${query}\"";

  static String m12(query) => "لا توجد نتائج لـ \"${query}\"";

  static String m13(time) => "غير متصل — محفوظ ${time}";

  static String m14(n, total) => "${n} من ${total}";

  static String m15(platform) => "تشغيل على ${platform}";

  static String m16(date) => "آخر ظهور ${date}";

  static String m17(n) => "آخر ظهور منذ ${n} دقيقة";

  static String m18(time) => "آخر ظهور اليوم الساعة ${time}";

  static String m19(time) => "آخر ظهور أمس الساعة ${time}";

  static String m20(time) => "جارٍ التسجيل، ${time}";

  static String m21(name) => "${name} يتابعك. هل تريد إزالته أيضًا؟";

  static String m22(name) => "رد على ${name}";

  static String m23(name) =>
      "${name} يريد إرسال رسالة إليك.\nلا يمكنه رؤية أنك اطلعت على هذا الطلب.";

  static String m24(seconds) => "يمكنك طلب رمز جديد خلال ${seconds} ثانية";

  static String m25(count) => "قبل ${count} ي";

  static String m26(count) => "قبل ${count} س";

  static String m27(count) => "قبل ${count} د";

  static String m28(platform) => "مشاركة من ${platform}";

  static String m29(reason) => "فشل تسجيل الدخول: ${reason}";

  static String m30(count) => "منذ ${count} ي";

  static String m31(count) => "منذ ${count} س";

  static String m32(count) => "منذ ${count} د";

  static String m33(count) =>
      "${Intl.plural(count, one: 'منذ شهر', two: 'منذ شهرين', few: 'منذ ${count} أشهر', other: 'منذ ${count} شهرًا')}";

  static String m34(count) =>
      "${Intl.plural(count, one: 'منذ أسبوع', two: 'منذ أسبوعين', few: 'منذ ${count} أسابيع', other: 'منذ ${count} أسبوعًا')}";

  static String m35(count) =>
      "${Intl.plural(count, one: 'منذ سنة', two: 'منذ سنتين', few: 'منذ ${count} سنوات', other: 'منذ ${count} سنة')}";

  static String m36(username) => "هل أنت متأكد من إلغاء حظر @${username}؟";

  static String m37(name) => "إلغاء متابعة ${name}؟";

  static String m38(username) => "تم حظر @${username}.";

  static String m39(minutes) => "فيديوهات حتى ${minutes} دقائق";

  static String m40(platform) => "مشاهدة على ${platform}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutUsContactEmail": MessageLookupByLibrary.simpleMessage(
      "magddevf@gmail.com",
    ),
    "aboutUsContactLabel": MessageLookupByLibrary.simpleMessage("تواصل معنا"),
    "aboutUsDescription": MessageLookupByLibrary.simpleMessage(
      "Riff منصة اجتماعية تُعلي الموسيقى فوق كل شيء، صُمِّمت للموسيقيين والمنتجين وعشاق الموسيقى. شارك ما تعزفه، اكتشف من يستمع لنفس المقطوعات، تواصل مع الفنانين، وانمِّ مجتمعك الموسيقي — كل ذلك في مكان واحد.",
    ),
    "aboutUsDeveloperBio": MessageLookupByLibrary.simpleMessage(
      "مجد مطوّر Flutter شغوف بنى Riff من الصفر — من هندسة الخادم حتى أدق تفاصيل الواجهة. وبوصفه محبّاً للموسيقى بنفسه، أنشأ Riff ليحلّ مشكلة حقيقية: لا توجد منصة اجتماعية مصمَّمة خصيصاً لمجتمع الموسيقى.",
    ),
    "aboutUsDeveloperName": MessageLookupByLibrary.simpleMessage("مجد"),
    "aboutUsDeveloperRole": MessageLookupByLibrary.simpleMessage(
      "مؤسس ومطوّر متكامل",
    ),
    "aboutUsDeveloperTitle": MessageLookupByLibrary.simpleMessage(
      "تعرّف على المطوّر",
    ),
    "aboutUsDrawer": MessageLookupByLibrary.simpleMessage("عن Riff"),
    "aboutUsDrawerSubtitle": MessageLookupByLibrary.simpleMessage(
      "قصتنا وفريقنا",
    ),
    "aboutUsMadeWith": MessageLookupByLibrary.simpleMessage(
      "صُنع بـ ❤️ لمجتمع الموسيقى",
    ),
    "aboutUsMission": MessageLookupByLibrary.simpleMessage("مهمتنا"),
    "aboutUsMissionBody": MessageLookupByLibrary.simpleMessage(
      "الموسيقى لغة عالمية، لكن إيجاد مجتمعك ليس سهلاً دائماً. Riff موجود لسدّ هذه الفجوة — ليمنح كل موسيقي ومحبّ للموسيقى مساحة للتعبير عن نفسه، ومشاركة صوته، والتواصل بشكل حقيقي.",
    ),
    "aboutUsTagline": MessageLookupByLibrary.simpleMessage("موسيقاك. مجتمعك."),
    "aboutUsTitle": MessageLookupByLibrary.simpleMessage("عن Riff"),
    "aboutUsVersion": MessageLookupByLibrary.simpleMessage("الإصدار"),
    "acceptBtn": MessageLookupByLibrary.simpleMessage("قبول"),
    "acceptedYourFollowRequest": MessageLookupByLibrary.simpleMessage(
      "قبل طلب متابعتك.",
    ),
    "accountIsPrivate": MessageLookupByLibrary.simpleMessage("هذا الحساب خاص"),
    "accountSettingsDrawer": MessageLookupByLibrary.simpleMessage(
      "إعدادات الحساب",
    ),
    "accountSettingsSub": MessageLookupByLibrary.simpleMessage(
      "الخصوصية، كلمة المرور والأمان",
    ),
    "accountSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "إعدادات الحساب",
    ),
    "accountsFollowed": MessageLookupByLibrary.simpleMessage(
      "الحسابات المتابَعة\nستظهر هنا.",
    ),
    "addAComment": MessageLookupByLibrary.simpleMessage("أضف تعليقاً…"),
    "addAProfilePhoto": MessageLookupByLibrary.simpleMessage(
      "أضف صورة ملف شخصي",
    ),
    "addCaptionToShare": MessageLookupByLibrary.simpleMessage(
      "أضف تعليقاً لمشاركتك…",
    ),
    "addGenresInstruments": MessageLookupByLibrary.simpleMessage(
      "أضف الأنواع والآلات لتتم اكتشافك من قِبل موسيقيين آخرين.",
    ),
    "addMore": MessageLookupByLibrary.simpleMessage("إضافة المزيد"),
    "addSelected": m0,
    "additionalDetails": MessageLookupByLibrary.simpleMessage(
      "تفاصيل إضافية (اختياري)",
    ),
    "allPhotos": MessageLookupByLibrary.simpleMessage("الكل"),
    "alreadyHaveAnAccount": MessageLookupByLibrary.simpleMessage(
      "لديك حساب بالفعل؟",
    ),
    "anyoneCanFollow": MessageLookupByLibrary.simpleMessage(
      "يمكن لأي شخص متابعتك ورؤية منشوراتك",
    ),
    "appLanguage": MessageLookupByLibrary.simpleMessage("لغة التطبيق"),
    "appSettingsTitle": MessageLookupByLibrary.simpleMessage("إعدادات التطبيق"),
    "appTitle": MessageLookupByLibrary.simpleMessage("ريف"),
    "appearanceSection": MessageLookupByLibrary.simpleMessage("المظهر"),
    "appleSignInFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تسجيل الدخول عبر Apple",
    ),
    "areYouSureDeleteComment": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد حذف هذا التعليق؟",
    ),
    "attachMedia": MessageLookupByLibrary.simpleMessage("إرفاق وسائط"),
    "beFirstToPostInCategory": MessageLookupByLibrary.simpleMessage(
      "كن أول من ينشر في هذه الفئة.",
    ),
    "beFirstToSaySomething": MessageLookupByLibrary.simpleMessage(
      "كن أول من يتحدث!",
    ),
    "blockFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر حظر هذا الحساب. حاول مرة أخرى.",
    ),
    "blockLabel": MessageLookupByLibrary.simpleMessage("حظر"),
    "blockUserBody": MessageLookupByLibrary.simpleMessage(
      "لن يتمكن من مراسلتك أو رؤية منشوراتك. يمكنك إلغاء الحظر من القائمة في أي وقت.",
    ),
    "blockUserTitle": m1,
    "blockedUsersDrawer": MessageLookupByLibrary.simpleMessage(
      "المستخدمون المحظورون",
    ),
    "bugReportSubmitted": MessageLookupByLibrary.simpleMessage(
      "تم إرسال تقرير الخطأ. شكراً لك!",
    ),
    "bugTitleLabel": MessageLookupByLibrary.simpleMessage("العنوان"),
    "bySigningUpAccepting": MessageLookupByLibrary.simpleMessage(
      "بالتسجيل، أنت توافق على",
    ),
    "cameraCaptureFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر التقاط ذلك. حاول مرة أخرى.",
    ),
    "cameraHint": MessageLookupByLibrary.simpleMessage(
      "اضغط لالتقاط صورة، واستمر بالضغط للتسجيل",
    ),
    "cameraOffTitle": MessageLookupByLibrary.simpleMessage("الكاميرا متوقفة"),
    "cameraPermissionNeeded": MessageLookupByLibrary.simpleMessage(
      "يحتاج Riff إلى إذن الكاميرا لالتقاط الصور والفيديو.",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "لا توجد كاميرا متاحة على هذا الجهاز.",
    ),
    "cancelBtn": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "cancelEditTooltip": MessageLookupByLibrary.simpleMessage("إلغاء التعديل"),
    "cancelReplyTooltip": MessageLookupByLibrary.simpleMessage("إلغاء الرد"),
    "changePasswordBtn": MessageLookupByLibrary.simpleMessage(
      "تغيير كلمة المرور",
    ),
    "changePasswordSub": MessageLookupByLibrary.simpleMessage(
      "تحديث كلمة مرور حسابك",
    ),
    "changePasswordTile": MessageLookupByLibrary.simpleMessage(
      "تغيير كلمة المرور",
    ),
    "changePasswordTitle": MessageLookupByLibrary.simpleMessage(
      "تغيير كلمة المرور",
    ),
    "changePhoto": MessageLookupByLibrary.simpleMessage("تغيير الصورة"),
    "changeSelection": MessageLookupByLibrary.simpleMessage("تغيير"),
    "chatDayToday": MessageLookupByLibrary.simpleMessage("اليوم"),
    "chatDayYesterday": MessageLookupByLibrary.simpleMessage("أمس"),
    "chatMessagesTitle": MessageLookupByLibrary.simpleMessage("الرسائل"),
    "chatPreviewYou": m2,
    "chatStartBody": m3,
    "chatStartTitle": MessageLookupByLibrary.simpleMessage("ابدأ بنغمة"),
    "chatTabChats": MessageLookupByLibrary.simpleMessage("المحادثات"),
    "chatTabRequests": MessageLookupByLibrary.simpleMessage("الطلبات"),
    "chatsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "ابحث عن شخص لبدء محادثة.",
    ),
    "chatsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "لا توجد محادثات بعد",
    ),
    "checkConnectionTryAgain": MessageLookupByLibrary.simpleMessage(
      "تحقق من الاتصال وحاول مرة أخرى.",
    ),
    "checkYourConnection": MessageLookupByLibrary.simpleMessage(
      "تحقق من الاتصال، ثم اسحب للأسفل للتحديث.",
    ),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "اختيار من المعرض",
    ),
    "chooseFromGalleryProfile": MessageLookupByLibrary.simpleMessage(
      "اختر من المعرض",
    ),
    "choosePhotos": MessageLookupByLibrary.simpleMessage("اختيار صور"),
    "chooseVideo": MessageLookupByLibrary.simpleMessage("اختيار فيديو"),
    "clearFilter": MessageLookupByLibrary.simpleMessage("مسح"),
    "commentCannotBeEmpty": MessageLookupByLibrary.simpleMessage(
      "لا يمكن أن يكون التعليق فارغاً",
    ),
    "commentDeleted": MessageLookupByLibrary.simpleMessage("تم حذف التعليق"),
    "commentLikes": m4,
    "commentOptionsLabel": MessageLookupByLibrary.simpleMessage(
      "خيارات التعليق",
    ),
    "commentUnavailable": MessageLookupByLibrary.simpleMessage(
      "التعليق محذوف أو غير متاح.",
    ),
    "commentUpdated": MessageLookupByLibrary.simpleMessage("تم تحديث التعليق"),
    "commentWasOnPost": MessageLookupByLibrary.simpleMessage(
      "المنشور الذي كان عليه التعليق",
    ),
    "commentedOnYourPost": MessageLookupByLibrary.simpleMessage(
      "علّق على منشورك.",
    ),
    "commentsLabel": MessageLookupByLibrary.simpleMessage("التعليقات"),
    "completeYourProfile": MessageLookupByLibrary.simpleMessage(
      "أكمل ملفك الشخصي لتتم اكتشافك!",
    ),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة مرورك الجديدة",
    ),
    "confirmNewPasswordHint": MessageLookupByLibrary.simpleMessage(
      "أعد إدخال كلمة مرورك الجديدة",
    ),
    "confirmNewPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور الجديدة",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور",
    ),
    "connectSpotifyBtn": MessageLookupByLibrary.simpleMessage("ربط Spotify"),
    "continueBtn": MessageLookupByLibrary.simpleMessage("متابعة"),
    "continueWithApple": MessageLookupByLibrary.simpleMessage(
      "المتابعة عبر Apple",
    ),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "المتابعة باستخدام Google",
    ),
    "conversationDeleted": MessageLookupByLibrary.simpleMessage(
      "تم حذف المحادثة",
    ),
    "conversationsSectionLabel": MessageLookupByLibrary.simpleMessage(
      "المحادثات",
    ),
    "couldNotDeleteConversation": MessageLookupByLibrary.simpleMessage(
      "تعذر حذف المحادثة.",
    ),
    "couldNotStartChat": MessageLookupByLibrary.simpleMessage(
      "تعذر بدء هذه المحادثة. حاول مرة أخرى.",
    ),
    "couldNotStartConversation": MessageLookupByLibrary.simpleMessage(
      "تعذّر بدء هذه المحادثة.",
    ),
    "createAnAccount": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "createAnAccountBtn": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "createGroupBtn": MessageLookupByLibrary.simpleMessage("إنشاء"),
    "criticalSeverity": MessageLookupByLibrary.simpleMessage("حرجة"),
    "currentLanguageName": MessageLookupByLibrary.simpleMessage("العربية"),
    "currentPasswordHint": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة مرورك الحالية",
    ),
    "currentPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور الحالية",
    ),
    "darkMode": MessageLookupByLibrary.simpleMessage("الوضع الداكن"),
    "darkModeOff": MessageLookupByLibrary.simpleMessage("معطّل"),
    "darkModeOn": MessageLookupByLibrary.simpleMessage("مفعّل"),
    "declineBtn": MessageLookupByLibrary.simpleMessage("رفض"),
    "declined": MessageLookupByLibrary.simpleMessage("مرفوض"),
    "defineYourself": MessageLookupByLibrary.simpleMessage(
      "عرّف نفسك\nبأسلوبك الفريد.",
    ),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage("احذف حسابي"),
    "deleteAccountCancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "سيتم حذف حسابك وجميع محتواك نهائيًا. لا يمكن التراجع عن هذا الإجراء.",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "حذف حسابك؟",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر حذف حسابك. يُرجى المحاولة مرة أخرى.",
    ),
    "deleteAccountHeadline": MessageLookupByLibrary.simpleMessage(
      "حذف حسابك في Riff نهائيًا",
    ),
    "deleteAccountMenuItem": MessageLookupByLibrary.simpleMessage("حذف الحساب"),
    "deleteAccountPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة المرور للتأكيد",
    ),
    "deleteAccountPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة المرور",
    ),
    "deleteAccountRemovedContent": MessageLookupByLibrary.simpleMessage(
      "منشوراتك ومقاطعك وتعليقاتك وإعجاباتك",
    ),
    "deleteAccountRemovedIntro": MessageLookupByLibrary.simpleMessage(
      "سيتم حذف:",
    ),
    "deleteAccountRemovedMessages": MessageLookupByLibrary.simpleMessage(
      "رسائلك ومحادثاتك",
    ),
    "deleteAccountRemovedProfile": MessageLookupByLibrary.simpleMessage(
      "ملفك الشخصي — الاسم واسم المستخدم والبريد الإلكتروني والنبذة والصورة والآلات والأنواع الموسيقية",
    ),
    "deleteAccountRemovedSocial": MessageLookupByLibrary.simpleMessage(
      "متابعوك ومن تتابعهم وقائمة المحظورين لديك",
    ),
    "deleteAccountSuccess": MessageLookupByLibrary.simpleMessage(
      "تم حذف حسابك.",
    ),
    "deleteAccountTitle": MessageLookupByLibrary.simpleMessage("حذف الحساب"),
    "deleteAccountUsernameLabel": m5,
    "deleteAccountUsernameMismatch": MessageLookupByLibrary.simpleMessage(
      "لا يطابق اسم المستخدم الخاص بك",
    ),
    "deleteAccountWarning": MessageLookupByLibrary.simpleMessage(
      "لا يمكن التراجع عن هذا الإجراء. سيتم حذف حسابك وكل ما فيه فورًا.",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور غير صحيحة",
    ),
    "deleteBtn": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteCommentTitle": MessageLookupByLibrary.simpleMessage("حذف التعليق"),
    "deleteConversationContent": MessageLookupByLibrary.simpleMessage(
      "سيؤدي هذا إلى حذف جميع الرسائل للجميع في هذه المحادثة نهائياً.",
    ),
    "deleteConversationTitle": MessageLookupByLibrary.simpleMessage(
      "حذف المحادثة؟",
    ),
    "deleteForEveryoneBtn": MessageLookupByLibrary.simpleMessage("حذف للجميع"),
    "deleteMessageOption": MessageLookupByLibrary.simpleMessage("حذف الرسالة"),
    "deletePostDialogContent": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد حذف هذا المنشور؟ لا يمكن التراجع عن هذا الإجراء.",
    ),
    "deletePostDialogTitle": MessageLookupByLibrary.simpleMessage(
      "حذف المنشور؟",
    ),
    "deletePostOption": MessageLookupByLibrary.simpleMessage("حذف المنشور"),
    "describeBugInDetail": MessageLookupByLibrary.simpleMessage(
      "صِف الخطأ بالتفصيل...",
    ),
    "describeTheFeature": MessageLookupByLibrary.simpleMessage("صِف الميزة"),
    "directMessagingBeingBuilt": MessageLookupByLibrary.simpleMessage(
      "جارٍ بناء الرسائل المباشرة.\nتحقق مجدداً في التحديث القادم.",
    ),
    "discardRecording": MessageLookupByLibrary.simpleMessage("تجاهل التسجيل"),
    "disconnectSpotify": MessageLookupByLibrary.simpleMessage(
      "إلغاء ربط Spotify",
    ),
    "doYouWantToExit": MessageLookupByLibrary.simpleMessage(
      "هل تريد الخروج من التطبيق؟",
    ),
    "dontHaveAnAccount": MessageLookupByLibrary.simpleMessage("ليس لديك حساب؟"),
    "editCommentTitle": MessageLookupByLibrary.simpleMessage("تعديل التعليق"),
    "editGroupTitle": MessageLookupByLibrary.simpleMessage("تعديل المجموعة"),
    "editLabel": MessageLookupByLibrary.simpleMessage("تعديل"),
    "editMessageOption": MessageLookupByLibrary.simpleMessage("تعديل الرسالة"),
    "editPostOption": MessageLookupByLibrary.simpleMessage("تعديل المنشور"),
    "editProfileBtn": MessageLookupByLibrary.simpleMessage(
      "تعديل الملف الشخصي",
    ),
    "editYourComment": MessageLookupByLibrary.simpleMessage("عدّل تعليقك..."),
    "editYourProfile": MessageLookupByLibrary.simpleMessage(
      "تعديل معلومات ملفك الشخصي",
    ),
    "editingMessageTitle": MessageLookupByLibrary.simpleMessage(
      "تعديل الرسالة",
    ),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "أدخل بريداً إلكترونياً صحيحاً",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("البريد الإلكتروني"),
    "emailNotReceived": MessageLookupByLibrary.simpleMessage("لم يصلك البريد؟"),
    "emailOrUsername": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني أو اسم المستخدم",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني مطلوب",
    ),
    "emailSettingsHint": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني",
    ),
    "emailSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني",
    ),
    "enterCodeSubtitle": MessageLookupByLibrary.simpleMessage(
      "أدخل الرمز المكون من 6 أرقام الذي استلمته على بريدك الإلكتروني.",
    ),
    "enterCodeTitle": MessageLookupByLibrary.simpleMessage("أدخل الرمز"),
    "enterConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "أعد إدخال كلمة المرور",
    ),
    "enterEmailOrUsername": MessageLookupByLibrary.simpleMessage(
      "أدخل البريد الإلكتروني أو اسم المستخدم",
    ),
    "enterNewPassword": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة مرورك الجديدة",
    ),
    "enterYourEmailAddress": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني",
    ),
    "enterYourFullName": MessageLookupByLibrary.simpleMessage(
      "أدخل اسمك الكامل",
    ),
    "enterYourPassword": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة المرور",
    ),
    "enterYourUserName": MessageLookupByLibrary.simpleMessage(
      "أدخل اسم المستخدم",
    ),
    "exitAppTitle": MessageLookupByLibrary.simpleMessage("الخروج من التطبيق"),
    "exitBtn": MessageLookupByLibrary.simpleMessage("خروج"),
    "failedToCreatePost": MessageLookupByLibrary.simpleMessage(
      "فشل إنشاء المنشور.",
    ),
    "failedToDeleteComment": MessageLookupByLibrary.simpleMessage(
      "فشل حذف التعليق",
    ),
    "failedToDeletePost": MessageLookupByLibrary.simpleMessage(
      "فشل حذف المنشور.",
    ),
    "failedToLikePost": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث إعجابك. حاول مرة أخرى.",
    ),
    "failedToLoad": MessageLookupByLibrary.simpleMessage("فشل التحميل"),
    "failedToLoadComments": MessageLookupByLibrary.simpleMessage(
      "فشل تحميل التعليقات",
    ),
    "failedToLoadMorePosts": MessageLookupByLibrary.simpleMessage(
      "فشل تحميل المزيد من المنشورات",
    ),
    "failedToSendComment": MessageLookupByLibrary.simpleMessage(
      "فشل إرسال التعليق",
    ),
    "failedToSharePost": MessageLookupByLibrary.simpleMessage(
      "تعذرت مشاركة المنشور. حاول مرة أخرى.",
    ),
    "failedToSubmit": MessageLookupByLibrary.simpleMessage(
      "فشل الإرسال. يرجى المحاولة مجدداً.",
    ),
    "failedToSubmitReport": MessageLookupByLibrary.simpleMessage(
      "فشل إرسال التقرير. حاول مجدداً.",
    ),
    "failedToUpdateComment": MessageLookupByLibrary.simpleMessage(
      "فشل تحديث التعليق",
    ),
    "failedToUpdateGroup": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث المجموعة.",
    ),
    "failedToUpdateLike": MessageLookupByLibrary.simpleMessage(
      "فشل تحديث الإعجاب",
    ),
    "failedToUpdatePost": MessageLookupByLibrary.simpleMessage(
      "فشل تحديث المنشور.",
    ),
    "failedToUpdatePrivacy": MessageLookupByLibrary.simpleMessage(
      "فشل تحديث إعداد الخصوصية",
    ),
    "falseInformation": MessageLookupByLibrary.simpleMessage("معلومات كاذبة"),
    "featureRequestSubmitted": MessageLookupByLibrary.simpleMessage(
      "تم إرسال طلب الميزة. شكراً لك!",
    ),
    "featureRequestTitle": MessageLookupByLibrary.simpleMessage("طلب ميزة"),
    "featureTitleHint": MessageLookupByLibrary.simpleMessage(
      "مثال: الوضع الداكن للتعليقات",
    ),
    "featureTitleLabel": MessageLookupByLibrary.simpleMessage("عنوان الميزة"),
    "feedStartsHere": MessageLookupByLibrary.simpleMessage("هنا يبدأ موجزك"),
    "feedTitle": MessageLookupByLibrary.simpleMessage("الخلاصة"),
    "fileLabel": MessageLookupByLibrary.simpleMessage("ملف"),
    "findYourPeople": MessageLookupByLibrary.simpleMessage("اعثر على مجتمعك"),
    "flaggedComment": MessageLookupByLibrary.simpleMessage("تعليق مُبلَّغ عنه"),
    "flaggedPost": MessageLookupByLibrary.simpleMessage("منشور مُبلَّغ عنه"),
    "flashAuto": MessageLookupByLibrary.simpleMessage("الفلاش تلقائي"),
    "flashOff": MessageLookupByLibrary.simpleMessage("الفلاش مغلق"),
    "flashOn": MessageLookupByLibrary.simpleMessage("الفلاش مفتوح"),
    "followArtistsToFillFeed": MessageLookupByLibrary.simpleMessage(
      "تابع الفنانين والموسيقيين لملء خلاصتك.",
    ),
    "followBtn": MessageLookupByLibrary.simpleMessage("متابعة"),
    "followFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث المتابعة. حاول مرة أخرى.",
    ),
    "followMorePeople": MessageLookupByLibrary.simpleMessage(
      "تابع المزيد من الأشخاص لتنمية\nخلاصة الاكتشاف الخاصة بك.",
    ),
    "followRequestFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر الرد على الطلب. حاول مرة أخرى.",
    ),
    "followersLabel": MessageLookupByLibrary.simpleMessage("المتابعون"),
    "followersTitle": MessageLookupByLibrary.simpleMessage("المتابعون"),
    "followingLabel": MessageLookupByLibrary.simpleMessage("المتابَعون"),
    "followingStatus": MessageLookupByLibrary.simpleMessage("متابَع"),
    "followingTitle": MessageLookupByLibrary.simpleMessage("المتابَعون"),
    "forgotPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني لعملية التحقق. سنرسل رمزًا من 6 أرقام إلى بريدك.",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "نسيت كلمة المرور",
    ),
    "forgotYourPassword": MessageLookupByLibrary.simpleMessage(
      "هل نسيت كلمة المرور؟",
    ),
    "fullName": MessageLookupByLibrary.simpleMessage("الاسم الكامل"),
    "fullNameExample": MessageLookupByLibrary.simpleMessage("مثال: محمد أحمد"),
    "fullNameRequired": MessageLookupByLibrary.simpleMessage(
      "الاسم الكامل مطلوب",
    ),
    "galleryItemUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذّر فتح هذا العنصر. جرّب غيره.",
    ),
    "galleryPermissionNeeded": MessageLookupByLibrary.simpleMessage(
      "اسمح بالوصول إلى الصور للاختيار من معرضك",
    ),
    "galleryPhotoItem": MessageLookupByLibrary.simpleMessage("صورة"),
    "galleryVideoItem": m6,
    "gateBody": MessageLookupByLibrary.simpleMessage(
      "يحتفظ Riff ببيانات حسابك ومنشوراتك ورسائلك ليعمل التطبيق. نحن لا نبيع بياناتك الشخصية.",
    ),
    "gateCloseApp": MessageLookupByLibrary.simpleMessage("إغلاق التطبيق"),
    "gateDecline": MessageLookupByLibrary.simpleMessage("رفض"),
    "gateDeclinedBody": MessageLookupByLibrary.simpleMessage(
      "يجب أن توافق على سياسة الخصوصية لاستخدام Riff.",
    ),
    "gateDeclinedTitle": MessageLookupByLibrary.simpleMessage(
      "لا يمكن المتابعة",
    ),
    "gateGoBack": MessageLookupByLibrary.simpleMessage("رجوع"),
    "gateRead": MessageLookupByLibrary.simpleMessage("اقرأ سياسة الخصوصية"),
    "gateTitle": MessageLookupByLibrary.simpleMessage("خصوصيتك تهمنا"),
    "genresFilter": MessageLookupByLibrary.simpleMessage("الأنواع"),
    "genresSection": MessageLookupByLibrary.simpleMessage("الأنواع الموسيقية"),
    "genresSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "الأنواع الموسيقية",
    ),
    "genresSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
      "اضغط لاختيار الأنواع التي تحبها",
    ),
    "getStarted": MessageLookupByLibrary.simpleMessage("ابدأ الآن"),
    "gmailAlreadyLinked": MessageLookupByLibrary.simpleMessage(
      "هذا البريد الإلكتروني مرتبط بحساب بالفعل. جارٍ تسجيل الدخول...",
    ),
    "gmailAlreadyLinkedTitle": MessageLookupByLibrary.simpleMessage(
      "تم العثور على الحساب",
    ),
    "googleAccountEmailNote": MessageLookupByLibrary.simpleMessage(
      "لا يمكن تغيير البريد الإلكتروني لحسابات Google",
    ),
    "googleSignInFailed": MessageLookupByLibrary.simpleMessage(
      "تم إلغاء تسجيل الدخول بـ Google أو فشل. يرجى المحاولة مجدداً.",
    ),
    "googleSignInNoToken": MessageLookupByLibrary.simpleMessage(
      "سجّلك Google للدخول لكنه لم يُعِد رمز تسجيل الدخول. هذه مشكلة إعداد لدينا وليست بسببك.",
    ),
    "gotItBtn": MessageLookupByLibrary.simpleMessage("حسناً"),
    "groupAdminBadge": MessageLookupByLibrary.simpleMessage("مشرف"),
    "groupCreateFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر إنشاء المجموعة.",
    ),
    "groupCreationError": m7,
    "groupDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "الوصف (اختياري)",
    ),
    "groupDescriptionLabel": MessageLookupByLibrary.simpleMessage("الوصف"),
    "groupDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "معلومات المجموعة",
    ),
    "groupMemberCount": m8,
    "groupMemberRequired": MessageLookupByLibrary.simpleMessage(
      "أضف عضواً واحداً على الأقل",
    ),
    "groupMembersSection": MessageLookupByLibrary.simpleMessage("الأعضاء"),
    "groupNameHint": MessageLookupByLibrary.simpleMessage("اسم المجموعة"),
    "groupNameRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال اسم المجموعة",
    ),
    "groupNoDescription": MessageLookupByLibrary.simpleMessage("لا يوجد وصف"),
    "groupPhotoFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث الصورة.",
    ),
    "groupStartBody": MessageLookupByLibrary.simpleMessage(
      "حدّدوا الموعد والمكان ومن سيحضر الكابلات.",
    ),
    "groupStartTitle": MessageLookupByLibrary.simpleMessage("الفرقة هنا"),
    "harassmentOrBullying": MessageLookupByLibrary.simpleMessage(
      "مضايقة أو تنمر",
    ),
    "hateSpeechOrDiscrimination": MessageLookupByLibrary.simpleMessage(
      "خطاب كراهية أو تمييز",
    ),
    "helpFriendsRecogniseYou": MessageLookupByLibrary.simpleMessage(
      "ساعد أصدقاءك على التعرف عليك.\nيمكنك تغيير هذا لاحقاً.",
    ),
    "helpUsFixIssues": MessageLookupByLibrary.simpleMessage(
      "ساعدنا في إصلاح المشكلات",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage("إخفاء كلمة المرور"),
    "highSeverity": MessageLookupByLibrary.simpleMessage("عالية"),
    "howWeHandleData": MessageLookupByLibrary.simpleMessage(
      "كيف نتعامل مع بياناتك",
    ),
    "impersonation": MessageLookupByLibrary.simpleMessage("انتحال شخصية"),
    "instrumentsFilter": MessageLookupByLibrary.simpleMessage("الآلات"),
    "instrumentsLabel": MessageLookupByLibrary.simpleMessage(
      "الآلات الموسيقية",
    ),
    "instrumentsSection": MessageLookupByLibrary.simpleMessage(
      "الآلات الموسيقية",
    ),
    "instrumentsSubtitle": MessageLookupByLibrary.simpleMessage(
      "اضغط لاختيار الآلات التي تعزف عليها",
    ),
    "intellectualPropertyViolation": MessageLookupByLibrary.simpleMessage(
      "انتهاك حقوق الملكية الفكرية",
    ),
    "itsGreatToSeeYouAgain": MessageLookupByLibrary.simpleMessage(
      "يسعدنا رؤيتك مجدداً!",
    ),
    "joinBtn": MessageLookupByLibrary.simpleMessage("انضم"),
    "keepBtn": MessageLookupByLibrary.simpleMessage("احتفظ"),
    "languageSection": MessageLookupByLibrary.simpleMessage("اللغة"),
    "lastPlayed": MessageLookupByLibrary.simpleMessage(
      "آخر ما تم تشغيله على Spotify",
    ),
    "letsCreateYourAccount": MessageLookupByLibrary.simpleMessage(
      "لنقم بإنشاء حسابك.",
    ),
    "likeBtn": MessageLookupByLibrary.simpleMessage("إعجاب"),
    "likedYourComment": MessageLookupByLibrary.simpleMessage("أعجب بتعليقك."),
    "likedYourPost": MessageLookupByLibrary.simpleMessage("أعجب بمنشورك."),
    "limitedPhotosNotice": MessageLookupByLibrary.simpleMessage(
      "يمكن لـ Riff رؤية الصور التي اخترتها فقط",
    ),
    "linkedToGoogleAccount": MessageLookupByLibrary.simpleMessage(
      "هذا الحساب مرتبط بـ Google. يرجى استخدام \'المتابعة بـ Google\' لتسجيل الدخول.",
    ),
    "listeningNow": MessageLookupByLibrary.simpleMessage(
      "يستمع الآن على Spotify",
    ),
    "loadingPost": MessageLookupByLibrary.simpleMessage("جارٍ تحميل المنشور…"),
    "logOut": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "logOutBody": MessageLookupByLibrary.simpleMessage(
      "ستحتاج إلى تسجيل الدخول مرة أخرى لرؤية رسائلك.",
    ),
    "logOutTitle": MessageLookupByLibrary.simpleMessage("تسجيل الخروج؟"),
    "loginBtn": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginLink": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginTitle": MessageLookupByLibrary.simpleMessage(
      "تسجيل الدخول إلى حسابك",
    ),
    "lowSeverity": MessageLookupByLibrary.simpleMessage("منخفضة"),
    "manageBlockedUsers": MessageLookupByLibrary.simpleMessage(
      "إدارة من قمت بحظره",
    ),
    "markAllRead": MessageLookupByLibrary.simpleMessage("تحديد الكل كمقروء"),
    "markAllReadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديد الإشعارات كمقروءة. حاول مرة أخرى.",
    ),
    "maximumFilesAllowed": m9,
    "mediaLabel": MessageLookupByLibrary.simpleMessage("الوسائط"),
    "mediumSeverity": MessageLookupByLibrary.simpleMessage("متوسطة"),
    "messageBtn": MessageLookupByLibrary.simpleMessage("رسالة"),
    "messageDeletedLabel": MessageLookupByLibrary.simpleMessage(
      "تم حذف الرسالة",
    ),
    "messageDiscard": MessageLookupByLibrary.simpleMessage("تجاهل"),
    "messageEditFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر حفظ التعديل",
    ),
    "messageEditedLabel": MessageLookupByLibrary.simpleMessage("تم التعديل"),
    "messageFailed": MessageLookupByLibrary.simpleMessage("لم تُرسل"),
    "messageFailedSheetTitle": MessageLookupByLibrary.simpleMessage(
      "لم يتم إرسال هذه الرسالة",
    ),
    "messageHint": MessageLookupByLibrary.simpleMessage("رسالة…"),
    "messageNotSent": MessageLookupByLibrary.simpleMessage(
      "لم يتم إرسال الرسالة — تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "messageNotSentTapRetry": MessageLookupByLibrary.simpleMessage(
      "لم تُرسل. اضغط لإعادة المحاولة",
    ),
    "messageRetrySend": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "messageSending": MessageLookupByLibrary.simpleMessage("جارٍ الإرسال…"),
    "messagesComingSoon": MessageLookupByLibrary.simpleMessage(
      "الرسائل قادمة قريباً",
    ),
    "microphoneNeeded": MessageLookupByLibrary.simpleMessage(
      "يحتاج Riff إلى إذن الميكروفون لتسجيل ملاحظة صوتية.",
    ),
    "moreOptions": MessageLookupByLibrary.simpleMessage("خيارات أخرى"),
    "newGroupTitle": MessageLookupByLibrary.simpleMessage("مجموعة جديدة"),
    "newPasswordHint": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة مرورك الجديدة",
    ),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور الجديدة",
    ),
    "newPostTitle": MessageLookupByLibrary.simpleMessage("منشور جديد"),
    "noBlockedUsers": MessageLookupByLibrary.simpleMessage(
      "لا يوجد مستخدمون محظورون",
    ),
    "noBlockedUsersBody": MessageLookupByLibrary.simpleMessage(
      "لن يظهر المستخدمون الذين تحظرهم في خلاصتك أو نتائج البحث.",
    ),
    "noCameraTitle": MessageLookupByLibrary.simpleMessage(
      "لم يتم العثور على كاميرا",
    ),
    "noCommentsYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد تعليقات بعد",
    ),
    "noConnection": MessageLookupByLibrary.simpleMessage("لا يوجد اتصال"),
    "noConversationsYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد محادثات بعد.\nابحث عن شخص للبدء في المحادثة.",
    ),
    "noFollowersYet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد متابعون بعد",
    ),
    "noGenresSelected": MessageLookupByLibrary.simpleMessage(
      "اختر نوعاً موسيقياً واحداً على الأقل",
    ),
    "noLikesYet": MessageLookupByLibrary.simpleMessage("لا توجد إعجابات بعد"),
    "noLikesYetSubtitle": MessageLookupByLibrary.simpleMessage(
      "عندما يعجب الآخرون بهذا المنشور، سيظهرون هنا.",
    ),
    "noMessageRequests": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات رسائل",
    ),
    "noNotificationsYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد إشعارات بعد",
    ),
    "noPostsInCategory": m10,
    "noPostsLoaded": MessageLookupByLibrary.simpleMessage(
      "لا توجد منشورات محملة",
    ),
    "noPostsYet": MessageLookupByLibrary.simpleMessage("لا توجد منشورات بعد"),
    "noReelsBody": MessageLookupByLibrary.simpleMessage("انشر فيديو للبدء!"),
    "noReelsTitle": MessageLookupByLibrary.simpleMessage("لا توجد مقاطع بعد"),
    "noReelsYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد مقاطع بعد.\nانشر مقطعاً لتبدأ!",
    ),
    "noResultsForQuery": m11,
    "noResultsForQueryShort": m12,
    "noSuggestionsYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد اقتراحات بعد",
    ),
    "noSuggestionsYetBody": MessageLookupByLibrary.simpleMessage(
      "يمكنك العثور على أشخاص من البحث في أي وقت.",
    ),
    "notFollowingAnyone": MessageLookupByLibrary.simpleMessage(
      "لا تتابع أحداً بعد",
    ),
    "noteFromRiff": MessageLookupByLibrary.simpleMessage("ملاحظة من Riff"),
    "nothingToDiscoverYet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد شيء للاكتشاف بعد",
    ),
    "notificationSetUpBtn": MessageLookupByLibrary.simpleMessage("إعداد"),
    "notificationsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "الإعجابات والتعليقات والمتابعات تظهر هنا.",
    ),
    "notificationsOffBody": MessageLookupByLibrary.simpleMessage(
      "فعّلها لتصلك الرسائل",
    ),
    "notificationsOffTitle": MessageLookupByLibrary.simpleMessage(
      "الإشعارات متوقفة",
    ),
    "notificationsTitle": MessageLookupByLibrary.simpleMessage("الإشعارات"),
    "nudityOrSexual": MessageLookupByLibrary.simpleMessage(
      "محتوى فاضح أو جنسي",
    ),
    "offlineActionUnavailable": MessageLookupByLibrary.simpleMessage(
      "أنت غير متصل — حاول مرة أخرى بعد عودة الاتصال",
    ),
    "offlineBackOnline": MessageLookupByLibrary.simpleMessage("عاد الاتصال"),
    "offlineBannerSubtitle": MessageLookupByLibrary.simpleMessage(
      "يتم عرض محتوى محفوظ",
    ),
    "offlineBannerTitle": MessageLookupByLibrary.simpleMessage("أنت غير متصل"),
    "offlineCachedNotice": MessageLookupByLibrary.simpleMessage(
      "غير متصل — يتم عرض محتوى محفوظ مسبقًا",
    ),
    "offlineCachedNoticeWithTime": m13,
    "offlineNothingSaved": MessageLookupByLibrary.simpleMessage(
      "أنت غير متصل ولا يوجد محتوى محفوظ لهذه الشاشة بعد.",
    ),
    "offlineNothingSavedTitle": MessageLookupByLibrary.simpleMessage(
      "لا شيء محفوظ هنا",
    ),
    "offlineRetryWhenBack": MessageLookupByLibrary.simpleMessage(
      "سيعمل هذا مرة أخرى بمجرد عودة الاتصال.",
    ),
    "offlineTryAgain": MessageLookupByLibrary.simpleMessage(
      "حاول مرة أخرى عند عودة الاتصال.",
    ),
    "onlyApprovedFollowers": MessageLookupByLibrary.simpleMessage(
      "فقط المتابعون المعتمدون يمكنهم رؤية منشوراتك",
    ),
    "onlyFollowersSeePosts": MessageLookupByLibrary.simpleMessage(
      "المتابعون الموافق عليهم فقط يمكنهم رؤية هذه المنشورات",
    ),
    "openCameraLabel": MessageLookupByLibrary.simpleMessage("فتح الكاميرا"),
    "openExternalLink": MessageLookupByLibrary.simpleMessage("فتح الرابط"),
    "openSettings": MessageLookupByLibrary.simpleMessage("فتح الإعدادات"),
    "orDivider": MessageLookupByLibrary.simpleMessage("أو"),
    "originalMessageUnavailable": MessageLookupByLibrary.simpleMessage(
      "الرسالة الأصلية غير متاحة",
    ),
    "otherReason": MessageLookupByLibrary.simpleMessage("أخرى"),
    "passwordChangedFailure": MessageLookupByLibrary.simpleMessage(
      "فشل تغيير كلمة المرور. يرجى المحاولة مجدداً.",
    ),
    "passwordChangedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تغيير كلمة المرور بنجاح!",
    ),
    "passwordIsRequired": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور مطلوبة",
    ),
    "passwordLabel": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "passwordMinLength": MessageLookupByLibrary.simpleMessage(
      "يجب أن تكون كلمة المرور 8 أحرف على الأقل",
    ),
    "passwordReqLength": MessageLookupByLibrary.simpleMessage(
      "8 أحرف على الأقل",
    ),
    "passwordReqLowercase": MessageLookupByLibrary.simpleMessage(
      "حرف صغير واحد",
    ),
    "passwordReqNumber": MessageLookupByLibrary.simpleMessage(
      "رقم واحد على الأقل",
    ),
    "passwordReqSpecial": MessageLookupByLibrary.simpleMessage("رمز خاص واحد"),
    "passwordReqUppercase": MessageLookupByLibrary.simpleMessage(
      "حرف كبير واحد",
    ),
    "passwordStrengthFair": MessageLookupByLibrary.simpleMessage("مقبولة"),
    "passwordStrengthGood": MessageLookupByLibrary.simpleMessage("جيدة"),
    "passwordStrengthStrong": MessageLookupByLibrary.simpleMessage("قوية"),
    "passwordStrengthWeak": MessageLookupByLibrary.simpleMessage("ضعيفة"),
    "passwordUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "تم تحديث كلمة المرور بنجاح.\nيرجى تسجيل الدخول للمتابعة.",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage(
      "كلمتا المرور غير متطابقتين",
    ),
    "pauseRecording": MessageLookupByLibrary.simpleMessage(
      "إيقاف التسجيل مؤقتاً",
    ),
    "peopleSection": MessageLookupByLibrary.simpleMessage("أشخاص"),
    "photoCounter": m14,
    "photoMode": MessageLookupByLibrary.simpleMessage("صورة"),
    "photoUploadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر رفع صورتك. حاول مرة أخرى.",
    ),
    "photoWontLoad": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل هذه الصورة",
    ),
    "playOnPlatform": m15,
    "playbackSpeedTitle": MessageLookupByLibrary.simpleMessage("سرعة التشغيل"),
    "pleaseAddTitle": MessageLookupByLibrary.simpleMessage("يرجى إضافة عنوان"),
    "pleaseConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "يرجى تأكيد كلمة المرور",
    ),
    "pleaseDescribeBug": MessageLookupByLibrary.simpleMessage("يرجى وصف الخطأ"),
    "pleaseDescribeFeature": MessageLookupByLibrary.simpleMessage(
      "يرجى وصف طلب الميزة",
    ),
    "pleaseDescribeFeatureHint": MessageLookupByLibrary.simpleMessage(
      "مثال: الوضع الداكن للتعليقات",
    ),
    "pleaseEnterContentBeforePosting": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال محتوى قبل النشر.",
    ),
    "pleaseEnterContentBeforeUpdating": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال محتوى قبل التحديث.",
    ),
    "pleaseEnterPassword": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال كلمة المرور",
    ),
    "pleaseEnterValidEmail": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال بريد إلكتروني صحيح",
    ),
    "pleaseSelectAReason": MessageLookupByLibrary.simpleMessage(
      "يرجى اختيار سبب",
    ),
    "popularPosts": MessageLookupByLibrary.simpleMessage("منشورات رائجة"),
    "postBtn": MessageLookupByLibrary.simpleMessage("نشر"),
    "postCreatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء المنشور بنجاح!",
    ),
    "postDeletedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "تم حذف المنشور بنجاح!",
    ),
    "postLabel": MessageLookupByLibrary.simpleMessage("منشور"),
    "postLikesTitle": MessageLookupByLibrary.simpleMessage("الإعجابات"),
    "postNotFoundDeleted": MessageLookupByLibrary.simpleMessage(
      "المنشور غير موجود أو تم حذفه.",
    ),
    "postOptionsLabel": MessageLookupByLibrary.simpleMessage("خيارات المنشور"),
    "postScreenTitle": MessageLookupByLibrary.simpleMessage("المنشور"),
    "postTextCopied": MessageLookupByLibrary.simpleMessage("تم نسخ نص المنشور"),
    "postUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "ربما حذف صاحب المنشور الأصلي، أو تمت إزالته بعد بلاغ أو لمخالفته معاييرنا.",
    ),
    "postUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "المنشور غير متاح",
    ),
    "postUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "تم تحديث المنشور بنجاح!",
    ),
    "postsLabel": MessageLookupByLibrary.simpleMessage("منشورات"),
    "postsSection": MessageLookupByLibrary.simpleMessage("منشورات"),
    "ppSection10Body": MessageLookupByLibrary.simpleMessage(
      "قد نُحدّث سياسة الخصوصية هذه من وقت لآخر. عند إجراء تغييرات جوهرية، سنُخطرك عبر إشعار داخل التطبيق أو البريد الإلكتروني. الاستمرار في استخدام Riff بعد نشر التغييرات يُعدّ قبولاً للسياسة المُحدَّثة.\n\nآخر تحديث: يونيو 2026.",
    ),
    "ppSection10Title": MessageLookupByLibrary.simpleMessage(
      "١٠. التغييرات على هذه السياسة",
    ),
    "ppSection11Body": MessageLookupByLibrary.simpleMessage(
      "إذا كانت لديك أسئلة أو مخاوف أو طلبات بشأن سياسة الخصوصية هذه أو بياناتك الشخصية، يُرجى التواصل معنا على:\n\nالبريد الإلكتروني: magddevf@gmail.com\n",
    ),
    "ppSection11Title": MessageLookupByLibrary.simpleMessage("١١. اتصل بنا"),
    "ppSection1Body": MessageLookupByLibrary.simpleMessage(
      "مرحباً بك في Riff («نحن» أو «لنا»). Riff هي منصة اجتماعية تُركّز على الموسيقى تتيح لك مشاركة شغفك بالموسيقى، والتواصل مع موسيقيين ومعجبين آخرين، والتواصل عبر الرسائل المباشرة والجماعية.\n\nتوضح سياسة الخصوصية هذه المعلومات التي نجمعها وكيف نستخدمها وحقوقك المتعلقة ببياناتك. بإنشاء حساب أو استخدام Riff، فإنك توافق على هذه السياسة.",
    ),
    "ppSection1Title": MessageLookupByLibrary.simpleMessage("١. مقدمة"),
    "ppSection2Body": MessageLookupByLibrary.simpleMessage(
      "معلومات الحساب — عند التسجيل، نجمع اسمك الكامل واسم المستخدم والبريد الإلكتروني وكلمة المرور (مخزّنة بصيغة مُشفَّرة).\n\nمعلومات الملف الشخصي — صورة الملف الشخصي والسيرة الذاتية وتفضيلاتك الموسيقية بما فيها الآلات التي تعزفها والأنواع التي تستمتع بها.\n\nالمحتوى الذي تنشئه — المنشورات والمقاطع والتعليقات والتفاعلات وأي وسائط ترفعها (صور ومقاطع فيديو وتسجيلات صوتية).\n\nالرسائل — تُخزَّن رسائل الدردشة المباشرة والجماعية على خوادمنا لتوصيلها إلى المستلمين ودعم سجل الرسائل.\n\nبيانات الجهاز والاستخدام — طراز الجهاز وإصدار نظام التشغيل وإصدار التطبيق وعنوان IP والنشاط داخل التطبيق لأغراض التشخيص والتحسين.",
    ),
    "ppSection2Title": MessageLookupByLibrary.simpleMessage(
      "٢. المعلومات التي نجمعها",
    ),
    "ppSection3Body": MessageLookupByLibrary.simpleMessage(
      "• تقديم خدمة Riff وتشغيلها، بما في ذلك إدارة الحساب والرسائل والميزات الاجتماعية.\n• تخصيص خلاصتك وتوصياتك الموسيقية بناءً على تفضيلاتك.\n• إرسال إشعارات فورية حول الرسائل الجديدة والتفاعلات وتحديثات المنصة.\n• اكتشاف الاحتيال والإساءة وانتهاكات السياسات والحدّ منها.\n• تحليل أنماط الاستخدام لتحسين أداء التطبيق وتطوير ميزات جديدة.\n• الرد على طلبات الدعم وتقارير الأخطاء.",
    ),
    "ppSection3Title": MessageLookupByLibrary.simpleMessage(
      "٣. كيف نستخدم معلوماتك",
    ),
    "ppSection4Body": MessageLookupByLibrary.simpleMessage(
      "لا نبيع بياناتك الشخصية لأطراف ثالثة.\n\nمزودو الخدمات — نشارك البيانات مع مزودي خدمات موثوقين لمساعدتنا في تشغيل Riff، من بينهم:\n• Firebase Cloud Messaging (FCM) — لتوصيل الإشعارات الفورية.\n• مزودو الاستضافة السحابية — لتخزين بيانات التطبيق وتقديمها بأمان.\n\nالمتطلبات القانونية — قد نُفصح عن المعلومات إذا طلب القانون ذلك أو لحماية حقوق مستخدمينا أو سلامة الجمهور.\n\nعمليات الأعمال — في حال الاندماج أو الاستحواذ أو بيع الأصول، قد تُنقل بيانات المستخدم كجزء من تلك العملية.",
    ),
    "ppSection4Title": MessageLookupByLibrary.simpleMessage(
      "٤. كيف نشارك معلوماتك",
    ),
    "ppSection5Body": MessageLookupByLibrary.simpleMessage(
      "نستخدم معايير أمان قياسية تشمل الاتصالات المشفَّرة (HTTPS/TLS) وكلمات المرور المُجزَّأة والمصادقة عبر JWT مع رموز التحديث وضوابط الوصول لحماية بياناتك.\n\nلا توجد طريقة نقل عبر الإنترنت آمنة بنسبة 100٪. نسعى جاهدين لحماية بياناتك، غير أننا لا نستطيع ضمان الأمان المطلق.",
    ),
    "ppSection5Title": MessageLookupByLibrary.simpleMessage("٥. أمان البيانات"),
    "ppSection6Body": MessageLookupByLibrary.simpleMessage(
      "تُخزَّن الرسائل المُرسَلة عبر Riff على خوادمنا لضمان التسليم الموثوق ودعم سجل المحادثات. لا نطّلع على محتوى رسائلك إلا عند الاقتضاء القانوني أو للتحقيق في تقارير الإساءة التي تُقدّمها.\n\nتُشارَك حالة التواجد (مثل «متصل» / «آخر ظهور») مع المستخدمين الذين تتحادث معهم. يمكنك تقييد ذلك من الإعدادات.",
    ),
    "ppSection6Title": MessageLookupByLibrary.simpleMessage(
      "٦. المراسلة والميزات الفورية",
    ),
    "ppSection7Body": MessageLookupByLibrary.simpleMessage(
      "لا يستهدف Riff المستخدمين دون سن الثالثة عشرة. لا نجمع عن سابق علم معلومات شخصية من أطفال دون 13 عاماً. إذا علمنا أن طفلاً دون 13 عاماً قدّم لنا معلومات شخصية، سنحذفها فوراً.",
    ),
    "ppSection7Title": MessageLookupByLibrary.simpleMessage(
      "٧. خصوصية الأطفال",
    ),
    "ppSection8Body": MessageLookupByLibrary.simpleMessage(
      "الوصول والتصحيح — يمكنك عرض معلومات ملفك الشخصي وتحديثها في أي وقت من خلال الإعدادات.\n\nحذف الحساب — يمكنك حذف حسابك من الإعدادات ← الحساب. سيؤدي ذلك إلى إزالة ملفك الشخصي ومنشوراتك وبياناتك الشخصية نهائياً خلال 30 يوماً.\n\nالإشعارات — أدِر تفضيلات الإشعارات الفورية من الإعدادات ← الإشعارات أو من إعدادات النظام في جهازك.",
    ),
    "ppSection8Title": MessageLookupByLibrary.simpleMessage(
      "٨. حقوقك وخياراتك",
    ),
    "ppSection9Body": MessageLookupByLibrary.simpleMessage(
      "يستخدم Riff التخزين المحلي على الجهاز (SharedPreferences) لتخزين رموز المصادقة وتفضيلات المستخدم مثل إعدادات المظهر بأمان. تُخزَّن هذه البيانات على جهازك فقط وتُحذف عند تسجيل الخروج.",
    ),
    "ppSection9Title": MessageLookupByLibrary.simpleMessage(
      "٩. ملفات تعريف الارتباط والتخزين المحلي",
    ),
    "presenceLastSeenDate": m16,
    "presenceLastSeenJustNow": MessageLookupByLibrary.simpleMessage(
      "آخر ظهور قبل لحظات",
    ),
    "presenceLastSeenMinutes": m17,
    "presenceLastSeenTodayAt": m18,
    "presenceLastSeenYesterdayAt": m19,
    "presenceOnline": MessageLookupByLibrary.simpleMessage("متصل"),
    "privacyAppearance": MessageLookupByLibrary.simpleMessage("المظهر واللغة"),
    "privacyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل هذا الإعداد. اضغط للمحاولة مرة أخرى.",
    ),
    "privacyPolicyConsentPrefix": MessageLookupByLibrary.simpleMessage(
      "لقد قرأت وأوافق على ",
    ),
    "privacyPolicyDrawer": MessageLookupByLibrary.simpleMessage(
      "سياسة الخصوصية",
    ),
    "privacyPolicyHeaderSubtitle": MessageLookupByLibrary.simpleMessage(
      "خصوصيتك تهمنا. اقرأ كيف نجمع بياناتك ونستخدمها ونحميها.",
    ),
    "privacyPolicyHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "سياسة خصوصية Riff",
    ),
    "privacyPolicyLinkText": MessageLookupByLibrary.simpleMessage(
      "سياسة الخصوصية",
    ),
    "privacyPolicyRequiredSnackbar": MessageLookupByLibrary.simpleMessage(
      "يرجى قراءة سياسة الخصوصية والموافقة عليها للمتابعة.",
    ),
    "privacyPolicyScreenTitle": MessageLookupByLibrary.simpleMessage(
      "سياسة الخصوصية",
    ),
    "privacySection": MessageLookupByLibrary.simpleMessage("الخصوصية"),
    "privateAccount": MessageLookupByLibrary.simpleMessage("حساب خاص"),
    "privateAccountDisclaimer": MessageLookupByLibrary.simpleMessage(
      "عندما يكون حسابك خاصاً، يمكن فقط للأشخاص الذين تعتمدهم متابعتك ورؤية منشوراتك ومقاطعك.",
    ),
    "proceedToLogin": MessageLookupByLibrary.simpleMessage(
      "الانتقال إلى تسجيل الدخول",
    ),
    "profilePhotoUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الصورة الشخصية",
    ),
    "profileSavedFailure": MessageLookupByLibrary.simpleMessage(
      "فشل حفظ الملف الشخصي. يرجى المحاولة مجدداً.",
    ),
    "profileSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الملف الشخصي بنجاح!",
    ),
    "profileSettingsDrawer": MessageLookupByLibrary.simpleMessage(
      "إعدادات الملف الشخصي",
    ),
    "profileSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
      "حدّث اسم المستخدم والبريد الإلكتروني والأنواع الموسيقية.",
    ),
    "profileSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "إعدادات الملف الشخصي",
    ),
    "profileSettingsUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذّر فتح إعدادات الملف الشخصي. حاول مرة أخرى.",
    ),
    "reactToMessageTitle": MessageLookupByLibrary.simpleMessage("تفاعل"),
    "recordVideo": MessageLookupByLibrary.simpleMessage("تسجيل فيديو"),
    "recordVoiceNote": MessageLookupByLibrary.simpleMessage(
      "تسجيل ملاحظة صوتية",
    ),
    "recordingElapsed": m20,
    "recordingInProgress": MessageLookupByLibrary.simpleMessage(
      "جارٍ التسجيل…",
    ),
    "recordingPaused": MessageLookupByLibrary.simpleMessage("متوقف مؤقتًا"),
    "reelWontPlay": MessageLookupByLibrary.simpleMessage(
      "لا يمكن تشغيل هذا الفيديو على هاتفك.",
    ),
    "reelsTitle": MessageLookupByLibrary.simpleMessage("ريلز"),
    "releaseToStop": MessageLookupByLibrary.simpleMessage("ارفع إصبعك للإيقاف"),
    "removeBtn": MessageLookupByLibrary.simpleMessage("إزالة"),
    "removeFollowerBody": m21,
    "removeFollowerTitle": MessageLookupByLibrary.simpleMessage(
      "إزالة المتابع؟",
    ),
    "removeMediaLabel": MessageLookupByLibrary.simpleMessage("إزالة"),
    "removeReactionOption": MessageLookupByLibrary.simpleMessage(
      "إزالة تفاعلي",
    ),
    "replyMessageOption": MessageLookupByLibrary.simpleMessage("رد"),
    "replyToYou": MessageLookupByLibrary.simpleMessage("أنت"),
    "replyingToLabel": m22,
    "reportABugDrawer": MessageLookupByLibrary.simpleMessage("الإبلاغ عن خطأ"),
    "reportABugTitle": MessageLookupByLibrary.simpleMessage("الإبلاغ عن خطأ"),
    "reportCommentTitle": MessageLookupByLibrary.simpleMessage(
      "الإبلاغ عن تعليق",
    ),
    "reportLabel": MessageLookupByLibrary.simpleMessage("إبلاغ"),
    "reportPostOption": MessageLookupByLibrary.simpleMessage(
      "الإبلاغ عن المنشور",
    ),
    "reportPostTitle": MessageLookupByLibrary.simpleMessage("الإبلاغ عن منشور"),
    "reportSubmittedThankYou": MessageLookupByLibrary.simpleMessage(
      "تم إرسال التقرير. شكراً لك.",
    ),
    "requestAFeatureDrawer": MessageLookupByLibrary.simpleMessage("طلب ميزة"),
    "requestBtn": MessageLookupByLibrary.simpleMessage("طلب متابعة"),
    "requestInfoMessage": m23,
    "requestedBtn": MessageLookupByLibrary.simpleMessage("تم الطلب"),
    "requestedToFollowYou": MessageLookupByLibrary.simpleMessage(
      "طلب متابعتك.",
    ),
    "requestsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "تصل هنا أولاً الرسائل من أشخاص لا تتابعهم.",
    ),
    "resendCode": MessageLookupByLibrary.simpleMessage("إعادة إرسال الرمز"),
    "resendCodeFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر إرسال رمز آخر. حاول مرة أخرى.",
    ),
    "resendCodeSent": MessageLookupByLibrary.simpleMessage(
      "أرسلنا لك رمزًا جديدًا.",
    ),
    "resendCodeWait": m24,
    "resetPasswordBtn": MessageLookupByLibrary.simpleMessage("إعادة تعيين"),
    "resetPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "قم بتعيين كلمة مرور جديدة لحسابك حتى تتمكن من تسجيل الدخول والوصول إلى جميع الميزات.",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resetYourPassword": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resumeRecording": MessageLookupByLibrary.simpleMessage("استئناف التسجيل"),
    "retryBtn": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "saveAndContinue": MessageLookupByLibrary.simpleMessage("حفظ ومتابعة"),
    "saveChangesBtn": MessageLookupByLibrary.simpleMessage("حفظ التغييرات"),
    "saveEditBtn": MessageLookupByLibrary.simpleMessage("حفظ"),
    "saveProfileBtn": MessageLookupByLibrary.simpleMessage("حفظ التغييرات"),
    "savedDaysAgo": m25,
    "savedHoursAgo": m26,
    "savedJustNow": MessageLookupByLibrary.simpleMessage("الآن"),
    "savedMinutesAgo": m27,
    "savingBtn": MessageLookupByLibrary.simpleMessage("جارٍ الحفظ…"),
    "searchConversationsHint": MessageLookupByLibrary.simpleMessage(
      "ابحث عن أشخاص ومحادثات…",
    ),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "ابحث عن أشخاص أو منشورات…",
    ),
    "searchHintFollow": MessageLookupByLibrary.simpleMessage("بحث"),
    "searchTitle": MessageLookupByLibrary.simpleMessage("البحث"),
    "searchTryAnotherName": MessageLookupByLibrary.simpleMessage(
      "جرّب اسماً آخر.",
    ),
    "searchUsersHint": MessageLookupByLibrary.simpleMessage(
      "ابحث عن مستخدمين…",
    ),
    "seeLikes": MessageLookupByLibrary.simpleMessage("عرض من أعجبهم المنشور"),
    "selectGenres": MessageLookupByLibrary.simpleMessage(
      "اختر الأنواع الموسيقية التي تحبها.\nهذا يساعدنا في إيجاد مجتمعك.",
    ),
    "selectGenresTitle": MessageLookupByLibrary.simpleMessage(
      "اختر الأنواع الموسيقية",
    ),
    "selectInstruments": MessageLookupByLibrary.simpleMessage(
      "اختر الآلات الموسيقية التي تعزف عليها.\nيمكنك اختيار أكثر من واحدة.",
    ),
    "sendCodeBtn": MessageLookupByLibrary.simpleMessage("إرسال الرمز"),
    "sendComment": MessageLookupByLibrary.simpleMessage("إرسال التعليق"),
    "sendMessage": MessageLookupByLibrary.simpleMessage("إرسال"),
    "sendUsAnEmail": MessageLookupByLibrary.simpleMessage(
      "أرسل لنا بريدًا إلكترونيًا",
    ),
    "sendingFile": MessageLookupByLibrary.simpleMessage("جارٍ إرسال الملف…"),
    "sendingPhoto": MessageLookupByLibrary.simpleMessage("جارٍ إرسال الصورة…"),
    "sendingVideo": MessageLookupByLibrary.simpleMessage("جارٍ إرسال الفيديو…"),
    "sendingVoice": MessageLookupByLibrary.simpleMessage("جارٍ إرسال الصوت…"),
    "serverError": MessageLookupByLibrary.simpleMessage("خطأ في الخادم"),
    "serverProblemTryAgain": MessageLookupByLibrary.simpleMessage(
      "واجه Riff مشكلة في التحميل. حاول مرة أخرى.",
    ),
    "settingsDrawer": MessageLookupByLibrary.simpleMessage("إعدادات التطبيق"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("الإعدادات"),
    "severityLabel": MessageLookupByLibrary.simpleMessage("الخطورة"),
    "shareBtn": MessageLookupByLibrary.simpleMessage("مشاركة"),
    "shareSong": MessageLookupByLibrary.simpleMessage("مشاركة الأغنية"),
    "shareYourIdeaWithRiff": MessageLookupByLibrary.simpleMessage(
      "شارك فكرتك مع فريق Riff",
    ),
    "shareYourIdeas": MessageLookupByLibrary.simpleMessage("شارك أفكارك"),
    "shareYourMusicRiff": MessageLookupByLibrary.simpleMessage(
      "شارك آخر عزفك، أفكارك، أو معداتك...",
    ),
    "shareYourSound": MessageLookupByLibrary.simpleMessage(
      "شارك صوتك. ابحث عن مجتمعك.",
    ),
    "sharedAPost": MessageLookupByLibrary.simpleMessage("شارك منشورًا"),
    "sharedPost": MessageLookupByLibrary.simpleMessage("منشور مشترك"),
    "sharedYourPost": MessageLookupByLibrary.simpleMessage("شارك منشورك."),
    "sharingFromPlatform": m28,
    "shortSummaryOfBug": MessageLookupByLibrary.simpleMessage(
      "ملخص قصير للخطأ",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("إظهار كلمة المرور"),
    "signInFailedWithReason": m29,
    "signingIn": MessageLookupByLibrary.simpleMessage("جارٍ تسجيل الدخول…"),
    "skipBtn": MessageLookupByLibrary.simpleMessage("تخطى"),
    "skipForNow": MessageLookupByLibrary.simpleMessage("تخطى في الوقت الحالي"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage("حدث خطأ ما"),
    "spamOrMisleading": MessageLookupByLibrary.simpleMessage(
      "بريد مزعج أو مضلل",
    ),
    "sponsored": MessageLookupByLibrary.simpleMessage("إعلان"),
    "spotifyApprove": MessageLookupByLibrary.simpleMessage(
      "وافق على الوصول من المتصفح",
    ),
    "spotifyConnectFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال بـ Spotify",
    ),
    "spotifyConnectRetry": MessageLookupByLibrary.simpleMessage(
      "إعادة المحاولة",
    ),
    "spotifyConnectUnavailable": MessageLookupByLibrary.simpleMessage(
      "خدمة Spotify غير متاحة في هذا الإصدار من Riff.",
    ),
    "spotifyConnected": MessageLookupByLibrary.simpleMessage("متصل بـ Spotify"),
    "spotifyConnectedNotShared": MessageLookupByLibrary.simpleMessage(
      "تم الاتصال بـ Spotify، لكن تعذّر إبلاغ Riff — لن يرى الآخرون ما تستمع إليه بعد.",
    ),
    "spotifyConnecting": MessageLookupByLibrary.simpleMessage(
      "جارٍ الاتصال بـ Spotify",
    ),
    "spotifyNothingPlaying": MessageLookupByLibrary.simpleMessage(
      "لا شيء قيد التشغيل",
    ),
    "spotifyPromptBody": MessageLookupByLibrary.simpleMessage(
      "يراه متابعوك مباشرة",
    ),
    "spotifyPromptTitle": MessageLookupByLibrary.simpleMessage(
      "اعرض ما تستمع إليه",
    ),
    "startedFollowingYou": MessageLookupByLibrary.simpleMessage(
      "بدأ بمتابعتك.",
    ),
    "statusDelivered": MessageLookupByLibrary.simpleMessage("وصلت"),
    "statusRead": MessageLookupByLibrary.simpleMessage("قُرئت"),
    "statusSent": MessageLookupByLibrary.simpleMessage("أُرسلت"),
    "step1Of2": MessageLookupByLibrary.simpleMessage("الخطوة 1 من 2"),
    "step2Of2": MessageLookupByLibrary.simpleMessage("الخطوة 2 من 2"),
    "stepsHint": MessageLookupByLibrary.simpleMessage(
      "1. افتح التطبيق\n2. اضغط على...",
    ),
    "stepsToReproduce": MessageLookupByLibrary.simpleMessage(
      "خطوات إعادة التكرار (اختياري)",
    ),
    "stopRecording": MessageLookupByLibrary.simpleMessage("إيقاف التسجيل"),
    "submitBugReportBtn": MessageLookupByLibrary.simpleMessage(
      "إرسال تقرير الخطأ",
    ),
    "submitReportBtn": MessageLookupByLibrary.simpleMessage("إرسال التقرير"),
    "submitRequestBtn": MessageLookupByLibrary.simpleMessage("إرسال الطلب"),
    "successTitle": MessageLookupByLibrary.simpleMessage("تم بنجاح!"),
    "switchCamera": MessageLookupByLibrary.simpleMessage("تبديل الكاميرا"),
    "tabHome": MessageLookupByLibrary.simpleMessage("الرئيسية"),
    "tabPost": MessageLookupByLibrary.simpleMessage("منشور جديد"),
    "tabProfile": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "takeAPhoto": MessageLookupByLibrary.simpleMessage("التقاط صورة"),
    "takePhoto": MessageLookupByLibrary.simpleMessage("التقاط صورة"),
    "takePhotoOrVideo": MessageLookupByLibrary.simpleMessage(
      "التقاط صورة أو فيديو",
    ),
    "tapToAddPhotosOrVideos": MessageLookupByLibrary.simpleMessage(
      "اضغط لإضافة صور أو مقاطع فيديو",
    ),
    "tapToSeeWhy": MessageLookupByLibrary.simpleMessage("اضغط لمعرفة السبب"),
    "tellUsMoreAboutIssue": MessageLookupByLibrary.simpleMessage(
      "أخبرنا المزيد عن المشكلة...",
    ),
    "termsAndConditions": MessageLookupByLibrary.simpleMessage(
      "الشروط والأحكام.",
    ),
    "thisFieldIsRequired": MessageLookupByLibrary.simpleMessage(
      "هذا الحقل مطلوب",
    ),
    "timeDaysAgo": m30,
    "timeHoursAgo": m31,
    "timeJustNow": MessageLookupByLibrary.simpleMessage("الآن"),
    "timeMinutesAgo": m32,
    "timeMonthsAgo": m33,
    "timeWeeksAgo": m34,
    "timeYearsAgo": m35,
    "trendingLabel": MessageLookupByLibrary.simpleMessage("رائج"),
    "tryAgainBtn": MessageLookupByLibrary.simpleMessage("حاول مجدداً"),
    "tryDifferentName": MessageLookupByLibrary.simpleMessage(
      "جرب اسماً مختلفاً\nأو مصطلح بحث آخر.",
    ),
    "unblockBody": m36,
    "unblockBtn": MessageLookupByLibrary.simpleMessage("إلغاء الحظر"),
    "unblockFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر إلغاء حظر هذا الحساب. حاول مرة أخرى.",
    ),
    "unblockTitle": MessageLookupByLibrary.simpleMessage("إلغاء حظر المستخدم؟"),
    "unfollowBtn": MessageLookupByLibrary.simpleMessage("إلغاء المتابعة"),
    "unfollowConfirmBody": MessageLookupByLibrary.simpleMessage(
      "يمكنك متابعته مرة أخرى في أي وقت.",
    ),
    "unfollowConfirmTitle": m37,
    "unknown": MessageLookupByLibrary.simpleMessage("غير معروف"),
    "unlike": MessageLookupByLibrary.simpleMessage("إلغاء الإعجاب"),
    "updateBtn": MessageLookupByLibrary.simpleMessage("تحديث"),
    "userBlocked": m38,
    "userName": MessageLookupByLibrary.simpleMessage("اسم المستخدم"),
    "usernameAvailable": MessageLookupByLibrary.simpleMessage(
      "اسم المستخدم متاح",
    ),
    "usernameChecking": MessageLookupByLibrary.simpleMessage("جارٍ التحقق…"),
    "usernameEnglishOnly": MessageLookupByLibrary.simpleMessage(
      "يجب أن يحتوي اسم المستخدم على أحرف إنجليزية وأرقام وشرطات سفلية أو نقاط فقط",
    ),
    "usernameHint": MessageLookupByLibrary.simpleMessage("مثال: john_doe"),
    "usernameLabel": MessageLookupByLibrary.simpleMessage("اسم المستخدم"),
    "usernameRequired": MessageLookupByLibrary.simpleMessage(
      "اسم المستخدم مطلوب",
    ),
    "usernameTaken": MessageLookupByLibrary.simpleMessage(
      "اسم المستخدم مستخدم بالفعل",
    ),
    "usernameUnchanged": MessageLookupByLibrary.simpleMessage(
      "هذا هو اسم المستخدم الحالي",
    ),
    "videoLabel": MessageLookupByLibrary.simpleMessage("فيديو"),
    "videoMode": MessageLookupByLibrary.simpleMessage("فيديو"),
    "videoTooLarge": MessageLookupByLibrary.simpleMessage(
      "هذا الفيديو كبير جدًا للرفع. من فضلك اختر مقطعًا أقصر.",
    ),
    "videosUpToMinutes": m39,
    "viewPostLabel": MessageLookupByLibrary.simpleMessage("عرض المنشور"),
    "viewsLabel": MessageLookupByLibrary.simpleMessage("المشاهدات"),
    "violenceOrDangerous": MessageLookupByLibrary.simpleMessage(
      "عنف أو محتوى خطير",
    ),
    "voiceNoteLabel": MessageLookupByLibrary.simpleMessage("ملاحظة صوتية"),
    "voicePause": MessageLookupByLibrary.simpleMessage("إيقاف مؤقت"),
    "voicePlay": MessageLookupByLibrary.simpleMessage("تشغيل"),
    "voiceSpeed": MessageLookupByLibrary.simpleMessage("سرعة التشغيل"),
    "watchOnPlatform": m40,
    "whatDoYouListenTo": MessageLookupByLibrary.simpleMessage("ماذا تستمع؟"),
    "whatDoYouPlay": MessageLookupByLibrary.simpleMessage("ماذا تعزف؟"),
    "whatHappened": MessageLookupByLibrary.simpleMessage("ماذا حدث؟"),
    "whatShouldItDo": MessageLookupByLibrary.simpleMessage(
      "ماذا يجب أن تفعل؟ كيف يجب أن تعمل؟",
    ),
    "whatsOnYourMind": MessageLookupByLibrary.simpleMessage(
      "ما الذي يدور في ذهنك؟",
    ),
    "whenSomeonFollows": MessageLookupByLibrary.simpleMessage(
      "عندما يتابع شخص ما هذا الحساب،\nسيظهر هنا.",
    ),
    "whoBenefitAndHow": MessageLookupByLibrary.simpleMessage(
      "من سيستفيد وكيف؟",
    ),
    "whyReportingAccount": MessageLookupByLibrary.simpleMessage(
      "لماذا تبلغ عن هذا الحساب؟",
    ),
    "whyReportingComment": MessageLookupByLibrary.simpleMessage(
      "لماذا تُبلغ عن هذا التعليق؟",
    ),
    "whyReportingPost": MessageLookupByLibrary.simpleMessage(
      "لماذا تُبلغ عن هذا المنشور؟",
    ),
    "whyWouldBeUseful": MessageLookupByLibrary.simpleMessage(
      "لماذا ستكون هذه الميزة مفيدة؟ (اختياري)",
    ),
    "writeCaption": MessageLookupByLibrary.simpleMessage(
      "اكتب تعليقاً… (اختياري)",
    ),
    "wrongCurrentPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور الحالية غير صحيحة",
    ),
    "youLabel": MessageLookupByLibrary.simpleMessage("أنت"),
    "yourCaption": MessageLookupByLibrary.simpleMessage("تعليقك"),
    "yourComment": MessageLookupByLibrary.simpleMessage("تعليقك"),
    "yourCommentFlagged": MessageLookupByLibrary.simpleMessage(
      "تم الإبلاغ عن تعليقك",
    ),
    "yourMusicSocialFeed": MessageLookupByLibrary.simpleMessage(
      "شبكتك الموسيقية الاجتماعية",
    ),
    "yourPostFlagged": MessageLookupByLibrary.simpleMessage(
      "تم الإبلاغ عن منشورك",
    ),
    "yourReportIsAnonymous": MessageLookupByLibrary.simpleMessage(
      "تقريرك مجهول الهوية. نراجع جميع التقارير بعناية.",
    ),
  };
}
