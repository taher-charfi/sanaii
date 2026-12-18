import '../models/enums.dart';

/// Le texte français sert de clé. Sans traduction arabe, il est affiché tel quel.
String traduire(Langue langue, String cle,
    [Map<String, String> parametres = const {}]) {
  var texte = langue == Langue.ar ? arabe[cle] ?? cle : cle;
  parametres.forEach((k, v) => texte = texte.replaceAll('{$k}', v));
  return texte;
}

const arabe = <String, String>{
  // Firebase
  'Connexion de l\'équipe': 'دخول الفريق',
  'Un instant…': 'لحظة…',
  'Trop d\'essais. Réessayez plus tard.': 'محاولات كثيرة. أعد المحاولة لاحقا.',
  'Pas de connexion. Vérifiez Internet puis réessayez.':
      'لا يوجد اتصال. تحقق من الإنترنت ثم أعد المحاولة.',
  'L\'envoi de SMS n\'est pas activé pour ce numéro.':
      'إرسال الرسائل القصيرة غير مفعّل لهذا الرقم.',
  'Connexion impossible. Réessayez.': 'تعذّر الدخول. أعد المحاولة.',
  'Modification refusée par le serveur. Réessayez.':
      'رفض الخادم هذا التغيير. أعد المحاولة.',
  'Chargement des artisans…': 'جارٍ تحميل الصنايعية…',
  'Hors connexion : les dernières données connues sont affichées.':
      'دون اتصال: تُعرض آخر البيانات المعروفة.',
  'Accès à la base refusé. Vérifiez les règles Firestore.':
      'رُفض الوصول إلى قاعدة البيانات. تحقق من قواعد Firestore.',
  'Sur tous les téléphones, les profils fictifs reviennent à leur état de départ. Leurs avis, contacts, rendez-vous et signalements sont effacés.':
      'على جميع الهواتف، تعود الملفات الوهمية إلى حالتها الأولى، وتُحذف تقييماتها واتصالاتها ومواعيدها وبلاغاتها.',
  'Sanaï3i, projet SUP\'COM 2025/2026. Version de démonstration : profils et avis fictifs, données partagées par Firebase.':
      'Sanaï3i، مشروع SUP\'COM 2025/2026. نسخة تجريبية: ملفات وتقييمات وهمية، وبيانات مشتركة عبر Firebase.',

  // Navigation
  'Rechercher': 'بحث',
  'Espace artisan': 'فضاء الصنايعي',
  'Compte': 'حسابي',

  // Métiers
  'Mécanicien': 'ميكانيكي',
  'Plombier': 'سبّاك',
  'Électricien': 'كهربائي',
  'Menuisier': 'نجّار',
  'Peintre': 'دهّان',
  'Serrurier': 'صانع أقفال',
  'Climatisation': 'تكييف',
  'Maçon': 'بنّاء',
  'Électroménager': 'آلات منزلية',
  'Mécanicien indépendant': 'ميكانيكي مستقل',
  'Garage auto': 'ورشة سيارات',

  // Zones
  'Ariana': 'أريانة',
  'El Ghazala': 'الغزالة',
  'Ennasr': 'النصر',
  'El Menzah': 'المنزه',
  'Tunis Centre': 'وسط تونس',
  'Le Bardo': 'باردو',
  'La Manouba': 'منوبة',
  'La Soukra': 'سكرة',
  'La Marsa': 'المرسى',
  'Carthage': 'قرطاج',
  'Ben Arous': 'بن عروس',
  'Mégrine': 'مقرين',
  'Ezzahra': 'الزهراء',

  // Spécialités et services
  'Moteur': 'المحرك',
  'Freins': 'الفرامل',
  'Électricité auto': 'كهرباء السيارات',
  'Dépannage sur place': 'إصلاح على عين المكان',
  'Fuite': 'تسرّب مياه',
  'Chauffe-eau': 'سخان ماء',
  'Débouchage': 'تسريح القنوات',
  'Sanitaires': 'تجهيزات صحية',
  'Panne générale': 'عطب عام',
  'Tableau électrique': 'لوحة كهربائية',
  'Éclairage': 'إنارة',
  'Prises': 'مقابس',
  'Prise': 'مقبس',
  'Cuisine': 'مطابخ',
  'Portes': 'أبواب',
  'Réparation de meubles': 'إصلاح الأثاث',
  'Placards': 'خزائن',
  'Intérieur': 'دهن داخلي',
  'Façade': 'واجهات',
  'Enduit': 'تلبيس الجدران',
  'Étanchéité': 'عزل ضد الماء',
  'Porte claquée': 'باب مغلق',
  'Changement de serrure': 'تبديل القفل',
  'Blindage': 'تصفيح الأبواب',
  'Installation': 'تركيب',
  'Entretien': 'صيانة',
  'Recharge de gaz': 'تعبئة الغاز',
  'Carrelage': 'تبليط',
  'Cloison': 'حواجز',
  'Rénovation': 'ترميم',
  'Lave-linge': 'غسالة',
  'Réfrigérateur': 'ثلاجة',
  'Four': 'فرن',
  'Diagnostic': 'تشخيص',
  'Vidange': 'تغيير الزيت',
  'Déplacement': 'تنقّل',
  'Dépannage': 'إصلاح عطب',
  'Pose de porte': 'تركيب باب',
  'Pièce de 12 m²': 'غرفة 12 م²',
  'Ouverture de porte': 'فتح باب',

  // Accueil
  'Besoin d\'un artisan ?': 'تحتاج صنايعي؟',
  'Trouvez, comparez et contactez un artisan près de vous, sans créer de compte.':
      'ابحث وقارن واتصل بصنايعي قريب منك، دون إنشاء حساب.',
  'Métier, ex. plombier': 'الحرفة، مثلا سبّاك',
  'Modifier': 'تغيير',
  'Uniquement les artisans disponibles maintenant': 'المتاحون الآن فقط',
  'Urgence': 'حالة عاجلة',
  '{n} artisans disponibles autour de vous': '{n} صنايعي متاح حولك',
  'Métiers': 'الحرف',
  'Tout voir': 'عرض الكل',
  'Réduire': 'عرض أقل',
  'Vous êtes artisan ?': 'هل أنت صنايعي؟',
  'Créez votre profil en moins de 5 min': 'أنشئ ملفك في أقل من 5 دقائق',
  'Ma position, près de {zone}': 'موقعي، قرب {zone}',
  'Où avez-vous besoin d\'un artisan ?': 'أين تحتاج الصنايعي؟',
  'Utiliser ma position': 'استعمال موقعي',
  'Activez la localisation, ou choisissez une zone.':
      'فعّل تحديد الموقع أو اختر منطقة.',
  'Position refusée. Choisissez une zone dans la liste.':
      'لم يُسمح بالموقع. اختر منطقة من القائمة.',
  'Recherche de votre position…': 'جارٍ تحديد موقعك…',
  'Sanaï3i couvre le Grand Tunis pour le moment. Choisissez une zone.':
      'صنايعي يغطي تونس الكبرى حاليا. اختر منطقة.',
  'Position introuvable. Choisissez une zone dans la liste.':
      'تعذّر تحديد الموقع. اختر منطقة من القائمة.',

  // Résultats
  'Distance': 'المسافة',
  'Meilleures notes': 'أفضل التقييمات',
  'Prix': 'السعر',
  'Affiner la recherche': 'تدقيق البحث',
  'Trier par': 'ترتيب حسب',
  'Rayon : {n} km': 'النطاق: {n} كم',
  'rayon {n} km': 'نطاق {n} كم',
  '{n} km': '{n} كم',
  '{n} m': '{n} م',
  '{n} h': '{n} س',
  '{n} min': '{n} د',
  'Afficher les résultats': 'عرض النتائج',
  'Tous les artisans': 'كل الصنايعية',
  'Disponible maintenant': 'متاح الآن',
  'Note ≥ 4': 'التقييم ≥ 4',
  '1 artisan trouvé': 'صنايعي واحد',
  '{n} artisans trouvés': '{n} صنايعي',
  'Liste': 'قائمة',
  'Carte': 'خريطة',
  'Aucun artisan ici pour le moment': 'لا يوجد صنايعي هنا حاليا',
  'Élargissez la zone ou retirez un filtre.':
      'وسّع النطاق أو احذف أحد الشروط.',
  'Élargir à 30 km': 'توسيع إلى 30 كم',
  'Retirer les filtres': 'حذف الشروط',
  'Disponible, encore {duree}': 'متاح، بقي {duree}',
  'Non disponible': 'غير متاح',
  'Pas encore d\'avis': 'لا توجد آراء بعد',
  '({n} avis)': '({n} رأي)',
  '{n} avis': '{n} رأي',
  '{n} sur 5': '{n} من 5',
  'dès {n} DT': 'من {n} د.ت',
  'Retirer des favoris': 'حذف من المفضلة',
  'Ajouter aux favoris': 'إضافة إلى المفضلة',
  'Profil validé': 'ملف موثّق',

  // Contact
  'Appeler': 'اتصال',
  'Appel': 'مكالمة',
  'WhatsApp': 'واتساب',
  'Bonjour {nom}, je vous ai trouvé sur Sanaï3i. J\'ai besoin d\'un service : {metier}, à {zone}. Êtes-vous disponible ?':
      'السلام عليكم {nom}، وجدتك على تطبيق صنايعي. أحتاج خدمة: {metier}، في {zone}. هل أنت متاح؟',
  'Impossible d\'ouvrir le téléphone sur cet appareil.':
      'تعذّر فتح الهاتف على هذا الجهاز.',
  'Impossible d\'ouvrir WhatsApp sur cet appareil.':
      'تعذّر فتح واتساب على هذا الجهاز.',
  'Avez-vous pu joindre {nom} ?': 'هل تمكنت من الاتصال بـ{nom}؟',
  'Vous avez déjà noté cet artisan.': 'لقد قيّمت هذا الصنايعي.',
  'Votre avis aide d\'autres clients à choisir : ponctualité, qualité du travail et respect du prix.':
      'رأيك يساعد غيرك على الاختيار: احترام الوقت وجودة العمل واحترام السعر.',
  'Oui, laisser un avis': 'نعم، إضافة رأي',
  'Oui': 'نعم',
  'Oui, plus tard': 'نعم، لاحقا',
  'Non, je n\'ai pas pu le joindre': 'لا، لم أتمكن من الاتصال به',
  '1 avis par client et par artisan': 'رأي واحد لكل حريف ولكل صنايعي',

  // Profil
  '{nom}, {metier} à {zone}. Contact : {tel}':
      '{nom}، {metier} في {zone}. الاتصال: {tel}',
  'Partage impossible.': 'تعذّرت المشاركة.',
  'Partager ce profil': 'مشاركة الملف',
  'Profil indisponible': 'الملف غير متاح',
  'Cet artisan n\'est plus visible sur Sanaï3i.':
      'هذا الصنايعي لم يعد ظاهرا.',
  'Profil validé par l\'équipe': 'ملف وثّقه الفريق',
  'Non disponible pour le moment': 'غير متاح حاليا',
  'Mis à jour {quand}, expire dans {duree}':
      'حُدّث {quand}، ينتهي خلال {duree}',
  'Demandez un rendez-vous pour plus tard.': 'اطلب موعدا لاحقا.',
  'À propos': 'نبذة',
  '{zone} et {n} km autour': '{zone} و{n} كم حولها',
  'Avis': 'الآراء',
  'Avis {note} / 5': 'الآراء {note} / 5',
  'Contactez cet artisan et laissez le premier avis.':
      'اتصل به وكن أول من يبدي رأيه.',
  'Ponctualité': 'احترام الوقت',
  'Qualité du travail': 'جودة العمل',
  'Respect du prix': 'احترام السعر',
  'Réalisations': 'أعمال منجزة',
  'Photo de réalisation': 'صورة عمل منجز',
  '{n} photos': '{n} صور',
  'Prix indicatifs': 'أسعار تقريبية',
  'à confirmer avec l\'artisan': 'تُؤكَّد مع الصنايعي',
  'Derniers avis': 'آخر الآراء',
  'Laisser un avis': 'إضافة رأي',
  'Signaler ce profil': 'الإبلاغ عن الملف',
  'Signaler cet avis': 'الإبلاغ عن الرأي',
  'Demander un rendez-vous': 'طلب موعد',
  'Réponse de l\'artisan': 'ردّ الصنايعي',
  'Avis sur {nom}': 'آراء حول {nom}',
  'Que se passe-t-il ?': 'ما المشكلة؟',
  'L\'équipe Sanaï3i examine chaque signalement.':
      'فريق صنايعي ينظر في كل بلاغ.',
  'Signalement envoyé. Merci.': 'تم إرسال البلاغ. شكرا.',
  'Disponibilité trompeuse': 'حالة توفر مضلّلة',
  'Numéro injoignable': 'رقم لا يجيب',
  'Faux profil': 'ملف مزيّف',
  'Comportement inapproprié': 'سلوك غير لائق',
  'Propos injurieux': 'كلام مسيء',
  'Avis mensonger': 'رأي كاذب',
  'Publicité': 'إشهار',

  // Rendez-vous
  'Demande envoyée à {nom}. Vous serez prévenu de sa réponse.':
      'أُرسل الطلب إلى {nom}. سيصلك إشعار بردّه.',
  'Rendez-vous avec {nom}': 'موعد مع {nom}',
  'Quel jour ?': 'أي يوم؟',
  'Aujourd\'hui': 'اليوم',
  'Demain': 'غدا',
  'À quel moment ?': 'في أي وقت؟',
  'Matin, 8 h à 12 h': 'صباحا، 8 إلى 12',
  'Après-midi, 13 h à 17 h': 'بعد الظهر، 13 إلى 17',
  'Soir, 17 h à 20 h': 'مساء، 17 إلى 20',
  'Votre besoin (facultatif)': 'ما تحتاجه (اختياري)',
  'Ex. : fuite sous l\'évier': 'مثلا: تسرّب تحت الحوض',
  'Envoyer la demande': 'إرسال الطلب',
  'L\'artisan accepte ou refuse. Rien à payer dans l\'application.':
      'الصنايعي يقبل أو يرفض. لا دفع داخل التطبيق.',
  'En attente': 'في الانتظار',
  'Accepté': 'مقبول',
  'Refusé': 'مرفوض',
  'Accepter': 'قبول',
  'Refuser': 'رفض',
  'Rendez-vous': 'المواعيد',
  'Aucun rendez-vous': 'لا توجد مواعيد',
  'Les demandes des clients apparaîtront ici.': 'ستظهر طلبات الحرفاء هنا.',
  'Ouvrez un profil pour demander un rendez-vous.':
      'افتح ملف صنايعي لطلب موعد.',

  // Vérification
  'Confirmer votre numéro': 'تأكيد رقمك',
  'Connexion artisan': 'دخول الصنايعي',
  'Une dernière étape': 'خطوة أخيرة',
  'Nous vérifions que ce numéro est bien le vôtre.': 'نتأكد أن الرقم لك.',
  'Nous vérifions votre numéro pour garantir un seul avis par client et par artisan.':
      'نتحقق من رقمك لضمان رأي واحد لكل حريف ولكل صنايعي.',
  'Votre prénom': 'اسمك',
  'Affiché sur vos avis et vos demandes.': 'يظهر في آرائك وطلباتك.',
  'Ex. : Sarra M.': 'مثلا: سارة م.',
  'Numéro de téléphone': 'رقم الهاتف',
  'Code reçu par SMS': 'الرمز المستلم برسالة',
  'Code à six chiffres': 'رمز من ستة أرقام',
  'Renvoyer le code dans {n} s': 'إعادة الإرسال بعد {n} ث',
  'Renvoyer le code': 'إعادة إرسال الرمز',
  'Mode démonstration, aucun SMS envoyé. Votre code : {code}':
      'وضع تجريبي دون رسائل. رمزك: {code}',
  'Votre numéro n\'est jamais affiché publiquement sur votre avis.':
      'رقمك لا يظهر أبدا مع رأيك.',
  'Vérifier et continuer': 'تحقّق ومتابعة',
  'Recevoir le code': 'استلام الرمز',
  'Modifier le numéro': 'تغيير الرقم',
  'Indiquez votre prénom.': 'اكتب اسمك.',
  'Code incorrect. Vérifiez les six chiffres.': 'رمز خاطئ. تثبّت من الأرقام الستة.',
  'Votre code Sanaï3i : {code}': 'رمز صنايعي الخاص بك: {code}',

  // Avis
  'Votre avis sur {nom}': 'رأيك في {nom}',
  'A-t-il répondu ou est-il venu à l\'heure ?': 'هل أجاب أو حضر في الوقت؟',
  'La réparation a-t-elle été bien faite ?': 'هل كان الإصلاح جيدا؟',
  'Le prix annoncé a-t-il été respecté ?': 'هل احترم السعر المتفق عليه؟',
  '': '',
  'Mauvais': 'سيئ',
  'Moyen': 'متوسط',
  'Bien': 'جيد',
  'Très bien': 'جيد جدا',
  'Excellent': 'ممتاز',
  'Commentaire (facultatif)': 'تعليق (اختياري)',
  'Ex. : rapide et honnête, il a trouvé la panne en dix minutes.':
      'مثلا: سريع وأمين، وجد العطب في عشر دقائق.',
  'Les avis signalés sont examinés par l\'équipe Sanaï3i.':
      'فريق صنايعي ينظر في الآراء المبلّغ عنها.',
  'Publier l\'avis': 'نشر الرأي',
  'Notez les trois critères': 'قيّم المعايير الثلاثة',
  'Merci, votre avis est publié.': 'شكرا، تم نشر رأيك.',

  // Règles
  'Saisissez un numéro à 8 chiffres.': 'أدخل رقما من 8 أرقام.',
  'Ce code a expiré. Demandez-en un nouveau.': 'انتهت صلاحية الرمز. اطلب رمزا جديدا.',
  'Trop d\'essais. Demandez un nouveau code.': 'محاولات كثيرة. اطلب رمزا جديدا.',
  'Confirmez d\'abord votre numéro.': 'أكّد رقمك أولا.',
  'Vous ne pouvez pas noter votre profil.': 'لا يمكنك تقييم ملفك.',
  'Contactez cet artisan avant de laisser un avis.':
      'اتصل بالصنايعي قبل إبداء رأيك.',
  'Notez les trois critères.': 'قيّم المعايير الثلاثة.',
  'Le commentaire est trop long.': 'التعليق طويل جدا.',
  'Choisissez une date à venir.': 'اختر تاريخا قادما.',
  'Une demande est déjà en attente chez cet artisan.':
      'لديك طلب في الانتظار عند هذا الصنايعي.',
  'Complétez le métier, le nom et la zone.': 'أكمل الحرفة والاسم والمنطقة.',
  'Acceptez la publication de votre numéro pour continuer.':
      'وافق على نشر رقمك للمتابعة.',
  'Ce numéro a déjà un profil. Connectez-vous.': 'لهذا الرقم ملف. سجّل الدخول.',
  'Votre profil doit être validé avant d\'activer ce statut.':
      'يجب توثيق ملفك قبل تفعيل هذه الحالة.',
  'Vous avez déjà envoyé ce signalement.': 'لقد أرسلت هذا البلاغ.',

  // Notifications
  '{nom} a laissé un avis sur votre travail.': '{nom} أبدى رأيه في عملك.',
  'Nouvelle demande de rendez-vous de {nom}.': 'طلب موعد جديد من {nom}.',
  '{nom} a accepté votre rendez-vous.': '{nom} قبل موعدك.',
  '{nom} n\'est pas libre à ce créneau.': '{nom} غير متاح في هذا الوقت.',
  'Votre statut « Disponible maintenant » a expiré. Réactivez-le si besoin.':
      'انتهت حالة «متاح الآن». فعّلها من جديد عند الحاجة.',
  'Votre profil est validé. Les clients peuvent vous trouver.':
      'تم توثيق ملفك. يمكن للحرفاء العثور عليك.',
  'Votre profil n\'a pas été validé. Motif : {motif}':
      'لم يتم توثيق ملفك. السبب: {motif}',
  'Votre profil est suspendu par l\'équipe Sanaï3i.':
      'علّق فريق صنايعي ملفك.',

  // Inscription
  'Créer mon profil artisan': 'إنشاء ملفي',
  'Étape 1 sur 3 · Informations · environ 2 min':
      'الخطوة 1 من 3 · المعلومات · دقيقتان تقريبا',
  'Étape 2 sur 3 · Réalisations et prix': 'الخطوة 2 من 3 · الأعمال والأسعار',
  'Quel est votre métier ?': 'ما هي حرفتك؟',
  'Nom et prénom': 'الاسم واللقب',
  'Ex. : Ali Ben Salah': 'مثلا: علي بن صالح',
  'Téléphone (appels et WhatsApp)': 'الهاتف (مكالمات وواتساب)',
  'Zone d\'intervention': 'منطقة العمل',
  'Choisir une zone': 'اختر منطقة',
  'Ce numéro est aussi mon numéro WhatsApp': 'هذا الرقم هو رقمي على واتساب',
  'J\'accepte que mon numéro soit visible des clients':
      'أوافق على ظهور رقمي للحرفاء',
  'Continuer': 'متابعة',
  'Profil envoyé. L\'équipe le vérifie avant publication.':
      'أُرسل ملفك. يتحقق منه الفريق قبل النشر.',
  'Montrez votre travail': 'أظهر عملك',
  'Ajoutez 3 à 6 photos de vos réalisations.': 'أضف من 3 إلى 6 صور لأعمالك.',
  'Vos spécialités': 'اختصاصاتك',
  'Prix indicatifs (facultatif)': 'أسعار تقريبية (اختياري)',
  'Affichés « dès … DT » ; vous confirmez le prix au téléphone.':
      'تظهر «من … د.ت» وتؤكد السعر بالهاتف.',
  'Étape 3 : l\'équipe Sanaï3i vérifie votre profil avant sa publication.':
      'الخطوة 3: فريق صنايعي يتحقق من ملفك قبل نشره.',
  'Envoyer pour validation': 'إرسال للتوثيق',
  'Passer cette étape': 'تخطي هذه الخطوة',
  'Prendre une photo': 'التقاط صورة',
  'Choisir dans la galerie': 'اختيار من الصور',
  'Photo impossible. Vérifiez l\'accès aux images.':
      'تعذّرت الصورة. تثبّت من إذن الوصول.',
  'Retirer cette photo': 'حذف الصورة',
  'Ajouter': 'إضافة',
  'Indiquez un service et un prix sur chaque ligne.':
      'اكتب الخدمة والسعر في كل سطر.',
  'Service, ex. diagnostic': 'الخدمة، مثلا تشخيص',
  'DT': 'د.ت',
  'Retirer ce service': 'حذف الخدمة',
  'Ajouter un service': 'إضافة خدمة',

  // Espace artisan
  'Aucun profil avec ce numéro. Créez le vôtre.': 'لا ملف بهذا الرقم. أنشئ ملفك.',
  'Faites-vous connaître près de chez vous': 'عرّف بنفسك في منطقتك',
  'Gratuit. Les clients vous appellent directement.':
      'مجانا. الحرفاء يتصلون بك مباشرة.',
  'Un profil en trois étapes': 'ملف في ثلاث خطوات',
  'Métier, zone, photos. Moins de 5 minutes.': 'الحرفة، المنطقة، الصور. أقل من 5 دقائق.',
  'Disponible quand vous voulez': 'متاح متى شئت',
  'Le statut s\'éteint seul après 24 h.': 'تنطفئ الحالة وحدها بعد 24 ساعة.',
  'Des avis de vrais clients': 'آراء حرفاء حقيقيين',
  'Vous pouvez répondre à chacun.': 'يمكنك الرد على كل رأي.',
  'Déjà inscrit ? Se connecter': 'لديك ملف؟ سجّل الدخول',
  'Démonstration : entrer comme Ali': 'تجربة: الدخول باسم Ali',
  'Bonjour {nom}': 'مرحبا {nom}',
  'Notifications': 'الإشعارات',
  'Motif : {motif}': 'السبب: {motif}',
  'Profil renvoyé à l\'équipe.': 'أُعيد إرسال الملف إلى الفريق.',
  'Renvoyer pour validation': 'إعادة الإرسال للتوثيق',
  'Demandes de rendez-vous': 'طلبات المواعيد',
  'Contacts reçus': 'الاتصالات الواردة',
  'Mes avis': 'آراء الحرفاء',
  'Mon profil': 'ملفي',
  'Mes photos': 'صوري',
  '{n} services': '{n} خدمات',
  '{n} au total': '{n} في المجموع',
  'Vue client': 'كما يراك الحريف',
  'Voir mon profil': 'عرض ملفي',
  'Quitter l\'espace artisan': 'الخروج من فضاء الصنايعي',
  'Profil validé, visible par les clients': 'ملف موثّق وظاهر للحرفاء',
  'En attente de validation par l\'équipe': 'في انتظار توثيق الفريق',
  'Profil à corriger': 'ملف يحتاج تصحيحا',
  'Profil suspendu par l\'équipe': 'ملف معلّق من الفريق',
  'encore': 'بقي',
  '{h} h {m}': '{h} س {m}',
  'Éteint': 'مطفأ',
  'Les clients vous voient disponible jusqu\'à {quand}.':
      'يراك الحرفاء متاحا إلى {quand}.',
  'Activez pour apparaître dans les recherches urgentes.':
      'فعّل الحالة لتظهر في الطلبات العاجلة.',
  'Statut renouvelé pour 24 h.': 'جُدّدت الحالة لـ24 ساعة.',
  'Renouveler pour 24 h': 'تجديد لـ24 ساعة',
  'sur les 7 derniers jours': 'في آخر 7 أيام',
  '{a} appels · {w} WhatsApp': '{a} مكالمة · {w} واتساب',
  '7 j': '7 أيام',
  '-{n} sem.': 'قبل {n} أس',
  'Vos clients peuvent vous noter après un appel ou un rendez-vous.':
      'يمكن لحرفائك تقييمك بعد مكالمة أو موعد.',
  'Répondre': 'ردّ',
  'Modifier la réponse': 'تعديل الرد',
  'Votre réponse': 'ردّك',
  'Publier la réponse': 'نشر الرد',
  'Indiquez votre nom.': 'اكتب اسمك.',
  'Profil enregistré.': 'تم حفظ الملف.',
  'Activité': 'النشاط',
  'Votre expérience, ce que vous réparez…': 'خبرتك وما تصلحه…',
  'Être contacté sur WhatsApp': 'استقبال رسائل واتساب',
  'Enregistrer': 'حفظ',
  'Prix enregistrés.': 'تم حفظ الأسعار.',

  // Compte
  'Réinitialiser la démonstration ?': 'إعادة ضبط التجربة؟',
  'Vos favoris, contacts, avis et profils créés sur ce téléphone seront effacés.':
      'ستُمحى المفضلة والاتصالات والآراء والملفات المنشأة على هذا الهاتف.',
  'Annuler': 'إلغاء',
  'Réinitialiser': 'إعادة الضبط',
  'Données de démonstration rechargées.': 'أُعيد تحميل بيانات التجربة.',
  'Visiteur': 'زائر',
  'Le numéro n\'est demandé que pour un avis ou un rendez-vous.':
      'نطلب الرقم فقط لإبداء رأي أو طلب موعد.',
  'Déconnexion': 'خروج',
  'Se connecter': 'دخول',
  'Favoris': 'المفضلة',
  'Mes contacts': 'اتصالاتي',
  'Mes rendez-vous': 'مواعيدي',
  'Équipe et démonstration': 'الفريق والتجربة',
  'Modération': 'الإشراف',
  'Réinitialiser la démonstration': 'إعادة ضبط التجربة',
  'Sanaï3i, projet SUP\'COM 2025/2026. Version de démonstration : profils et avis fictifs, données gardées sur ce téléphone.':
      'صنايعي، مشروع SUP\'COM 2025/2026. نسخة تجريبية: ملفات وآراء وهمية والبيانات محفوظة على هذا الهاتف.',
  'Accès réservé à l\'équipe': 'مخصص للفريق',
  'Code de l\'équipe': 'رمز الفريق',
  'Code incorrect.': 'رمز خاطئ.',
  'Entrer': 'دخول',
  'Aucun favori': 'لا توجد مفضلة',
  'Touchez le cœur d\'un artisan pour le retrouver ici, même hors connexion.':
      'المس قلب الصنايعي لتجده هنا حتى دون إنترنت.',
  'Aucun contact': 'لا توجد اتصالات',
  'Les artisans que vous appelez apparaissent ici pour les noter plus tard.':
      'يظهر هنا من اتصلت بهم لتقييمهم لاحقا.',
  'Non joint': 'لم يتم الاتصال',
  'Rien de nouveau': 'لا جديد',
  'Les réponses et les demandes de rendez-vous arrivent ici.':
      'تصل هنا الردود وطلبات المواعيد.',

  // Modération
  'Photos insuffisantes': 'صور غير كافية',
  'Informations incomplètes': 'معلومات ناقصة',
  'Profil en double': 'ملف مكرر',
  'Pourquoi refuser ce profil ?': 'لماذا ترفض هذا الملف؟',
  'Profil de {nom} refusé.': 'رُفض ملف {nom}.',
  'Profil de {nom} publié.': 'نُشر ملف {nom}.',
  'Quitter la modération': 'الخروج من الإشراف',
  'Profils à valider ({n})': 'ملفات للتوثيق ({n})',
  'Signalements ({n})': 'بلاغات ({n})',
  'Tout est validé': 'كل الملفات موثّقة',
  'Les nouveaux profils arriveront ici.': 'ستصل الملفات الجديدة هنا.',
  'Aucun signalement': 'لا توجد بلاغات',
  'Les avis et profils signalés arriveront ici.':
      'ستصل الآراء والملفات المبلّغ عنها هنا.',
  'Inscription': 'التسجيل',
  'Téléphone vérifié': 'هاتف موثّق',
  '{p} photos, {n} prix': '{p} صور، {n} أسعار',
  'Valider': 'توثيق',
  'Profil de {nom}': 'ملف {nom}',
  'signalé 1 fois': 'بلاغ واحد',
  'signalé {n} fois': '{n} بلاغات',
  'Masqué aux clients en attente de votre décision.':
      'مخفي عن الحرفاء في انتظار قرارك.',
  'Signalement classé.': 'تم حفظ البلاغ.',
  'Ignorer': 'تجاهل',
  'Avis masqué.': 'أُخفي الرأي.',
  'Profil suspendu.': 'عُلّق الملف.',
  'Masquer l\'avis': 'إخفاء الرأي',
  'Suspendre': 'تعليق',
  'Contacter': 'اتصال',
  'Voir le profil': 'عرض الملف',

  // Temps
  'à l\'instant': 'الآن',
  'il y a {duree}': 'منذ {duree}',
  'hier': 'أمس',
  'il y a {n} jours': 'منذ {n} أيام',
};
