import Foundation
import Observation
import SwiftUI

/// The 10 most spoken languages (Ethnologue, total speakers) plus Turkish.
enum Lang: String, CaseIterable, Identifiable {
    case en, zh = "zh-Hans", hi, es, ar, fr, bn, pt, ru, ind = "id", tr

    var id: String { rawValue }
    var locale: Locale { Locale(identifier: rawValue) }
    var isRTL: Bool { self == .ar }

    /// Each language names itself, as in the system language list.
    var nativeName: String {
        switch self {
        case .en: "English"
        case .zh: "简体中文"
        case .hi: "हिन्दी"
        case .es: "Español"
        case .ar: "العربية"
        case .fr: "Français"
        case .bn: "বাংলা"
        case .pt: "Português"
        case .ru: "Русский"
        case .ind: "Bahasa Indonesia"
        case .tr: "Türkçe"
        }
    }

    /// First of the user's preferred system languages that Copi supports, else English.
    static var system: Lang {
        for pref in Locale.preferredLanguages {
            if let match = allCases.first(where: { pref == $0.rawValue || pref.hasPrefix($0.rawValue + "-") }) {
                return match
            }
        }
        return .en
    }
}

enum K: CaseIterable {
    case search, clearSearch, paused, emptyTitle, emptyBody, noResults, noResultsBody
    case clearHistory, copy, showInFinder, delete, image, text
    case options, settings, settingsTitle, language, systemLanguage, about, quit
    case help, github, reportIssue, copyAgain, closePanel
    case launchAtLogin, versionLabel, showHide, recordShortcut, typeShortcut, shortcutHint
    case recordCopies, recordHint, history, itemCount, historyHint
    case version, aboutBody
    case updates, updateAuto, updateCheck, updateChecking, upToDate, updateAvailable, updateInstall, updateInstalling, updateFailed, updateNote
    case accessBlocked, openPrivacy
    case appearance, theme, matchSystem, themeLight, themeDark, accent
    case blue, purple, pink, red, orange, yellow, green, graphite
    case onbWindow, onbWelcomeTitle, onbWelcomeBody, onbCopiesTitle, onbCopiesBody, onbFindTitle, onbFindBody
    case onbPrivacyTitle, onbPrivacyBody, onbNext, onbBack, onbDone
    case autoPaste, autoPasteHint, accessibilityOff, openAccessibility, missingFile, pin, unpin, pinnedHint
    case ignoredApps, ignoredHint, addApp, removeApp, noApps, edit
    case onbPasteTitle, onbPasteBody, onbAllowPaste, onbPasteOn
    case savePasswords, passwordsHint, keepUpTo
}

enum Strings {
    // Values in Lang.allCases order: en, zh, hi, es, ar, fr, bn, pt, ru, id, tr
    static let table: [K: [String]] = [
        .keepUpTo: ["Keep Up To", "最多保留", "अधिकतम रखें", "Conservar hasta", "الاحتفاظ بما يصل إلى", "Conserver jusqu'à", "সর্বোচ্চ রাখুন", "Manter até", "Хранить до", "Simpan Hingga", "En Fazla Sakla"],
        .savePasswords: ["Save Passwords", "保存密码", "पासवर्ड सहेजें", "Guardar contraseñas", "حفظ كلمات السر", "Enregistrer les mots de passe", "পাসওয়ার্ড সংরক্ষণ করুন", "Salvar senhas", "Сохранять пароли", "Simpan Kata Sandi", "Parolaları Kaydet"],
        .passwordsHint: ["Passwords copied from password managers are saved too; turn off Save Passwords to keep them out.", "从密码管理器拷贝的密码也会被保存；关闭“保存密码”即可排除它们。", "पासवर्ड मैनेजर से कॉपी किए गए पासवर्ड भी सहेजे जाते हैं; उन्हें बाहर रखने के लिए “पासवर्ड सहेजें” बंद करें।", "También se guardan las contraseñas copiadas de gestores de contraseñas; desactiva Guardar contraseñas para excluirlas.", "تُحفظ أيضًا كلمات السر المنسوخة من مديري كلمات السر؛ أوقف «حفظ كلمات السر» لاستبعادها.", "Les mots de passe copiés depuis un gestionnaire sont aussi enregistrés ; désactivez Enregistrer les mots de passe pour les exclure.", "পাসওয়ার্ড ম্যানেজার থেকে কপি করা পাসওয়ার্ডও সংরক্ষণ হয়; বাদ দিতে “পাসওয়ার্ড সংরক্ষণ করুন” বন্ধ করুন।", "Senhas copiadas de gerenciadores de senhas também são salvas; desative Salvar senhas para excluí-las.", "Пароли, скопированные из менеджеров паролей, тоже сохраняются; выключите «Сохранять пароли», чтобы исключить их.", "Kata sandi yang disalin dari pengelola kata sandi juga disimpan; matikan Simpan Kata Sandi untuk mengecualikannya.", "Parola yöneticilerinden kopyalanan parolalar da kaydedilir; hariç tutmak için Parolaları Kaydet'i kapat."],
        .onbPasteTitle: ["Paste in One Step", "一步粘贴", "एक कदम में पेस्ट", "Pega en un paso", "الصق بخطوة واحدة", "Collez en une étape", "এক ধাপে পেস্ট", "Cole em um passo", "Вставка в один шаг", "Tempel dalam Satu Langkah", "Tek Adımda Yapıştır"],
        .onbPasteBody: ["CoPi can paste what you choose straight into the app you're using. macOS asks for Accessibility permission for this; you can turn it off in Settings.", "CoPi 可以将你选择的内容直接粘贴到正在使用的 App 中。为此 macOS 会请求辅助功能权限；你可以在设置中关闭此功能。", "CoPi आपकी चुनी हुई चीज़ सीधे उस ऐप में पेस्ट कर सकता है जिसे आप इस्तेमाल कर रहे हैं। इसके लिए macOS एक्सेसिबिलिटी अनुमति माँगता है; आप इसे सेटिंग्स में बंद कर सकते हैं।", "CoPi puede pegar lo que elijas directamente en la app que estás usando. macOS pide permiso de Accesibilidad para ello; puedes desactivarlo en Ajustes.", "يستطيع CoPi لصق ما تختاره مباشرة في التطبيق الذي تستخدمه. يطلب macOS لذلك إذن تسهيلات الاستخدام، ويمكنك إيقافه من الإعدادات.", "CoPi peut coller ce que vous choisissez directement dans l'app que vous utilisez. macOS demande pour cela l'autorisation Accessibilité ; vous pouvez la désactiver dans les Réglages.", "CoPi আপনার বেছে নেওয়া জিনিস সরাসরি আপনার ব্যবহৃত অ্যাপে পেস্ট করতে পারে। এর জন্য macOS অ্যাক্সেসিবিলিটি অনুমতি চায়; সেটিংসে এটি বন্ধ করতে পারেন।", "O CoPi pode colar o que você escolher direto no app que você está usando. Para isso, o macOS pede permissão de Acessibilidade; você pode desativar isso nos Ajustes.", "CoPi может вставлять выбранное прямо в приложение, в котором вы работаете. Для этого macOS запросит разрешение «Универсальный доступ»; его можно отключить в настройках.", "CoPi dapat menempelkan pilihan Anda langsung ke app yang sedang Anda gunakan. Untuk itu macOS meminta izin Aksesibilitas; Anda dapat mematikannya di Pengaturan.", "CoPi seçtiğin şeyi doğrudan kullandığın uygulamaya yapıştırabilir. macOS bunun için Erişilebilirlik izni ister; Ayarlar'dan kapatabilirsin."],
        .onbAllowPaste: ["Allow Pasting", "允许粘贴", "पेस्ट करने की अनुमति दें", "Permitir pegar", "السماح باللصق", "Autoriser le collage", "পেস্ট করার অনুমতি দিন", "Permitir colar", "Разрешить вставку", "Izinkan Menempel", "Yapıştırmaya İzin Ver"],
        .onbPasteOn: ["Pasting is on", "已开启粘贴", "पेस्ट करना चालू है", "Pegar está activado", "اللصق مفعّل", "Le collage est activé", "পেস্ট করা চালু আছে", "Colar está ativado", "Вставка включена", "Menempel aktif", "Yapıştırma açık"],
        .edit: ["Edit", "编辑", "संपादित करें", "Editar", "تعديل", "Modifier", "সম্পাদনা", "Editar", "Изменить", "Edit", "Düzenle"],
        .autoPaste: ["Paste after choosing", "选择后粘贴", "चुनने के बाद पेस्ट करें", "Pegar al elegir", "اللصق بعد الاختيار", "Coller après le choix", "বেছে নেওয়ার পর পেস্ট করুন", "Colar ao escolher", "Вставлять после выбора", "Tempel setelah memilih", "Seçince yapıştır"],
        .autoPasteHint: ["The item you choose is pasted into the app you were using. This needs Accessibility permission.", "你选择的项目会粘贴到你正在使用的 App 中。此功能需要辅助功能权限。", "आप जो आइटम चुनते हैं, वह उस ऐप में पेस्ट हो जाता है जिसे आप इस्तेमाल कर रहे थे। इसके लिए एक्सेसिबिलिटी अनुमति चाहिए।", "El elemento que elijas se pega en la app que estabas usando. Requiere permiso de Accesibilidad.", "يُلصق العنصر الذي تختاره في التطبيق الذي كنت تستخدمه. يتطلب ذلك إذن تسهيلات الاستخدام.", "L'élément choisi est collé dans l'app que vous utilisiez. Nécessite l'autorisation Accessibilité.", "আপনি যে আইটেম বেছে নেন, তা আপনার ব্যবহৃত অ্যাপে পেস্ট হয়। এর জন্য অ্যাক্সেসিবিলিটি অনুমতি লাগে।", "O item escolhido é colado no app que você estava usando. Requer permissão de Acessibilidade.", "Выбранный элемент вставляется в приложение, в котором вы работали. Нужно разрешение «Универсальный доступ».", "Item yang Anda pilih ditempel ke app yang sedang Anda gunakan. Memerlukan izin Aksesibilitas.", "Seçtiğin öğe, kullandığın uygulamaya yapıştırılır. Erişilebilirlik izni gerekir."],
        .accessibilityOff: ["CoPi doesn't have Accessibility permission.", "CoPi 没有辅助功能权限。", "CoPi के पास एक्सेसिबिलिटी अनुमति नहीं है।", "CoPi no tiene permiso de Accesibilidad.", "لا يملك CoPi إذن تسهيلات الاستخدام.", "CoPi n'a pas l'autorisation Accessibilité.", "CoPi-এর অ্যাক্সেসিবিলিটি অনুমতি নেই।", "O CoPi não tem permissão de Acessibilidade.", "У CoPi нет разрешения «Универсальный доступ».", "CoPi tidak memiliki izin Aksesibilitas.", "CoPi'nin Erişilebilirlik izni yok."],
        .openAccessibility: ["Open Accessibility Settings", "打开辅助功能设置", "एक्सेसिबिलिटी सेटिंग्स खोलें", "Abrir ajustes de Accesibilidad", "فتح إعدادات تسهيلات الاستخدام", "Ouvrir les réglages Accessibilité", "অ্যাক্সেসিবিলিটি সেটিংস খুলুন", "Abrir ajustes de Acessibilidade", "Открыть настройки универсального доступа", "Buka Pengaturan Aksesibilitas", "Erişilebilirlik Ayarlarını Aç"],
        .missingFile: ["Not found", "找不到", "नहीं मिला", "No encontrado", "غير موجود", "Introuvable", "পাওয়া যায়নি", "Não encontrado", "Не найдено", "Tidak ditemukan", "Bulunamadı"],
        .pin: ["Pin", "置顶", "पिन करें", "Fijar", "تثبيت", "Épingler", "পিন করুন", "Fixar", "Закрепить", "Sematkan", "Sabitle"],
        .unpin: ["Unpin", "取消置顶", "पिन हटाएँ", "Dejar de fijar", "إلغاء التثبيت", "Désépingler", "পিন সরান", "Desafixar", "Открепить", "Lepas Sematan", "Sabitlemeyi Kaldır"],
        .pinnedHint: ["Pinned items stay on top and are kept when you clear the history.", "置顶的项目会保持在最上方，清除历史记录时也会保留。", "पिन किए गए आइटम सबसे ऊपर रहते हैं और इतिहास साफ़ करने पर भी बने रहते हैं।", "Los elementos fijados se quedan arriba y se conservan al borrar el historial.", "تبقى العناصر المثبّتة في الأعلى ولا تُحذف عند مسح السجل.", "Les éléments épinglés restent en haut et sont conservés quand vous effacez l'historique.", "পিন করা আইটেম সবার উপরে থাকে এবং ইতিহাস মুছলেও থেকে যায়।", "Itens fixados ficam no topo e são mantidos ao limpar o histórico.", "Закреплённые элементы остаются сверху и сохраняются при очистке истории.", "Item yang disematkan tetap di atas dan tidak terhapus saat riwayat dihapus.", "Sabitlenen öğeler en üstte durur ve geçmiş temizlenince silinmez."],
        .ignoredApps: ["Ignored Apps", "忽略的 App", "अनदेखे ऐप", "Apps ignoradas", "التطبيقات المتجاهَلة", "Apps ignorées", "উপেক্ষিত অ্যাপ", "Apps ignorados", "Игнорируемые приложения", "App yang Diabaikan", "Yok Sayılan Uygulamalar"],
        .ignoredHint: ["Copies made in ignored apps are not saved.", "在忽略的 App 中拷贝的内容不会被保存。", "अनदेखे ऐप में की गई कॉपी सहेजी नहीं जातीं।", "Lo que copies en las apps ignoradas no se guarda.", "لا يُحفظ ما تنسخه في التطبيقات المتجاهَلة.", "Les copies faites dans les apps ignorées ne sont pas enregistrées.", "উপেক্ষিত অ্যাপে করা কপি সংরক্ষণ হয় না।", "O que você copiar nos apps ignorados não é salvo.", "Скопированное в игнорируемых приложениях не сохраняется.", "Salinan dari app yang diabaikan tidak disimpan.", "Yok sayılan uygulamalarda kopyaladıkların kaydedilmez."],
        .addApp: ["Add App…", "添加 App…", "ऐप जोड़ें…", "Añadir app…", "إضافة تطبيق…", "Ajouter une app…", "অ্যাপ যোগ করুন…", "Adicionar app…", "Добавить приложение…", "Tambah App…", "Uygulama Ekle…"],
        .removeApp: ["Remove “%@”", "移除“%@”", "“%@” हटाएँ", "Quitar “%@”", "إزالة «%@»", "Retirer « %@ »", "“%@” সরান", "Remover “%@”", "Убрать «%@»", "Hapus “%@”", "“%@” uygulamasını çıkar"],
        .noApps: ["None", "无", "कोई नहीं", "Ninguna", "لا شيء", "Aucune", "কিছু নেই", "Nenhum", "Нет", "Tidak ada", "Yok"],
        .search: ["Search", "搜索", "खोजें", "Buscar", "بحث", "Rechercher", "খুঁজুন", "Buscar", "Поиск", "Cari", "Ara"],
        .clearSearch: ["Clear Search", "清除搜索", "खोज साफ़ करें", "Borrar búsqueda", "مسح البحث", "Effacer la recherche", "খোঁজ মুছুন", "Limpar busca", "Очистить поиск", "Hapus Pencarian", "Aramayı Temizle"],
        .paused: [
            "Saving is paused. New copies aren't added.",
            "保存已暂停，新拷贝的内容不会被添加。",
            "सहेजना रुका हुआ है। नई कॉपी सूची में नहीं जोड़ी जा रहीं।",
            "El guardado está en pausa. Las nuevas copias no se añaden.",
            "الحفظ متوقف مؤقتًا. لن تُضاف النُّسخ الجديدة.",
            "L'enregistrement est en pause. Les nouvelles copies ne sont pas ajoutées.",
            "সংরক্ষণ বিরতিতে আছে। নতুন কপি যোগ হচ্ছে না।",
            "O salvamento está pausado. Novas cópias não são adicionadas.",
            "Сохранение приостановлено. Новые копии не добавляются.",
            "Penyimpanan dijeda. Salinan baru tidak ditambahkan.",
            "Kaydetme duraklatıldı. Yeni kopyalar listeye eklenmiyor.",
        ],
        .emptyTitle: ["Nothing Copied Yet", "尚未拷贝任何内容", "अभी तक कुछ कॉपी नहीं हुआ", "Aún no has copiado nada", "لم يُنسخ شيء بعد", "Rien n'a encore été copié", "এখনো কিছু কপি করা হয়নি", "Nada copiado ainda", "Пока ничего не скопировано", "Belum Ada yang Disalin", "Henüz kopya yok"],
        .emptyBody: [
            "Everything you copy will appear here.",
            "你拷贝的所有内容都会显示在这里。",
            "आप जो भी कॉपी करेंगे, वह यहाँ दिखेगा।",
            "Todo lo que copies aparecerá aquí.",
            "سيظهر هنا كل ما تنسخه.",
            "Tout ce que vous copiez apparaîtra ici.",
            "আপনি যা কপি করবেন সব এখানে দেখা যাবে।",
            "Tudo o que você copiar aparecerá aqui.",
            "Здесь появится всё, что вы скопируете.",
            "Semua yang Anda salin akan muncul di sini.",
            "Kopyaladığın her şey burada görünecek.",
        ],
        .noResults: ["No Results", "无结果", "कोई परिणाम नहीं", "Sin resultados", "لا توجد نتائج", "Aucun résultat", "কোনো ফলাফল নেই", "Nenhum resultado", "Нет результатов", "Tidak Ada Hasil", "Sonuç yok"],
        .noResultsBody: [
            "No matches for “%@”.",
            "没有与“%@”匹配的内容。",
            "“%@” के लिए कोई मिलान नहीं मिला।",
            "No hay coincidencias para “%@”.",
            "لا توجد نتائج مطابقة لـ «%@».",
            "Aucune correspondance pour « %@ ».",
            "“%@”-এর সঙ্গে কোনো মিল পাওয়া যায়নি।",
            "Nenhuma correspondência para “%@”.",
            "Нет совпадений для «%@».",
            "Tidak ada yang cocok dengan “%@”.",
            "“%@” için eşleşme bulunamadı.",
        ],
        .clearHistory: ["Clear History", "清除历史记录", "इतिहास साफ़ करें", "Borrar historial", "مسح السجل", "Effacer l'historique", "ইতিহাস মুছুন", "Limpar histórico", "Очистить историю", "Hapus Riwayat", "Geçmişi Temizle"],
        .copy: ["Copy", "拷贝", "कॉपी करें", "Copiar", "نسخ", "Copier", "কপি করুন", "Copiar", "Скопировать", "Salin", "Kopyala"],
        .showInFinder: ["Show in Finder", "在访达中显示", "Finder में दिखाएँ", "Mostrar en Finder", "إظهار في Finder", "Afficher dans le Finder", "Finder-এ দেখান", "Mostrar no Finder", "Показать в Finder", "Tampilkan di Finder", "Finder'da Göster"],
        .delete: ["Delete", "删除", "हटाएँ", "Eliminar", "حذف", "Supprimer", "মুছুন", "Apagar", "Удалить", "Hapus", "Sil"],
        .image: ["Image", "图像", "चित्र", "Imagen", "صورة", "Image", "ছবি", "Imagem", "Изображение", "Gambar", "Görsel"],
        .text: ["Text", "文本", "टेक्स्ट", "Texto", "نص", "Texte", "টেক্সট", "Texto", "Текст", "Teks", "Metin"],
        .options: ["Options", "选项", "विकल्प", "Opciones", "خيارات", "Options", "বিকল্প", "Opções", "Параметры", "Opsi", "Seçenekler"],
        .settings: ["Settings…", "设置…", "सेटिंग्स…", "Ajustes…", "الإعدادات…", "Réglages…", "সেটিংস…", "Ajustes…", "Настройки…", "Pengaturan…", "Ayarlar…"],
        .settingsTitle: ["Settings", "设置", "सेटिंग्स", "Ajustes", "الإعدادات", "Réglages", "সেটিংস", "Ajustes", "Настройки", "Pengaturan", "Ayarlar"],
        .language: ["Language", "语言", "भाषा", "Idioma", "اللغة", "Langue", "ভাষা", "Idioma", "Язык", "Bahasa", "Dil"],
        .systemLanguage: ["System Language", "系统语言", "सिस्टम भाषा", "Idioma del sistema", "لغة النظام", "Langue du système", "সিস্টেমের ভাষা", "Idioma do sistema", "Язык системы", "Bahasa Sistem", "Sistem Dili"],
        .about: ["About CoPi", "关于 CoPi", "CoPi के बारे में", "Acerca de CoPi", "حول CoPi", "À propos de CoPi", "CoPi সম্পর্কে", "Sobre o CoPi", "О программе CoPi", "Tentang CoPi", "CoPi Hakkında"],
        .quit: ["Quit CoPi", "退出 CoPi", "CoPi बंद करें", "Salir de CoPi", "إنهاء CoPi", "Quitter CoPi", "CoPi বন্ধ করুন", "Encerrar o CoPi", "Завершить CoPi", "Keluar dari CoPi", "CoPi'den Çık"],
        .help: ["Help", "帮助", "सहायता", "Ayuda", "مساعدة", "Aide", "সহায়তা", "Ajuda", "Справка", "Bantuan", "Yardım"],
        .github: ["CoPi on GitHub", "GitHub 上的 CoPi", "GitHub पर CoPi", "CoPi en GitHub", "CoPi على GitHub", "CoPi sur GitHub", "GitHub-এ CoPi", "CoPi no GitHub", "CoPi на GitHub", "CoPi di GitHub", "GitHub'da CoPi"],
        .reportIssue: ["Report an Issue…", "报告问题…", "समस्या की रिपोर्ट करें…", "Informar de un problema…", "الإبلاغ عن مشكلة…", "Signaler un problème…", "সমস্যা জানান…", "Relatar um problema…", "Сообщить о проблеме…", "Laporkan Masalah…", "Sorun Bildir…"],
        .copyAgain: ["Copy Again", "再次拷贝", "फिर से कॉपी करें", "Copiar de nuevo", "النسخ مجددًا", "Copier à nouveau", "আবার কপি করুন", "Copiar novamente", "Скопировать снова", "Salin Lagi", "Tekrar Kopyala"],
        .closePanel: ["Close Panel", "关闭面板", "पैनल बंद करें", "Cerrar panel", "إغلاق اللوحة", "Fermer le panneau", "প্যানেল বন্ধ করুন", "Fechar painel", "Закрыть панель", "Tutup Panel", "Paneli Kapat"],
        .launchAtLogin: ["Start CoPi at Login", "登录时启动 CoPi", "लॉगिन पर CoPi शुरू करें", "Abrir CoPi al iniciar sesión", "تشغيل CoPi عند تسجيل الدخول", "Lancer CoPi à la connexion", "লগইনের সময় CoPi চালু করুন", "Iniciar o CoPi ao iniciar sessão", "Запускать CoPi при входе", "Jalankan CoPi saat Masuk", "Girişte CoPi'yi Başlat"],
        .versionLabel: ["Version", "版本", "संस्करण", "Versión", "الإصدار", "Version", "সংস্করণ", "Versão", "Версия", "Versi", "Sürüm"],
        .showHide: ["Show/Hide CoPi", "显示/隐藏 CoPi", "CoPi दिखाएँ/छिपाएँ", "Mostrar/ocultar CoPi", "إظهار/إخفاء CoPi", "Afficher/masquer CoPi", "CoPi দেখান/লুকান", "Mostrar/ocultar CoPi", "Показать/скрыть CoPi", "Tampilkan/Sembunyikan CoPi", "CoPi'yi Göster/Gizle"],
        .recordShortcut: ["Click to record shortcut", "点按以录制快捷键", "शॉर्टकट रिकॉर्ड करने के लिए क्लिक करें", "Haz clic para grabar un atajo", "انقر لتسجيل اختصار", "Cliquez pour enregistrer un raccourci", "শর্টকাট রেকর্ড করতে ক্লিক করুন", "Clique para gravar um atalho", "Нажмите, чтобы записать сочетание", "Klik untuk merekam pintasan", "Kısayol kaydetmek için tıkla"],
        .typeShortcut: ["Type shortcut…", "请按下快捷键…", "शॉर्टकट दबाएँ…", "Pulsa el atajo…", "اضغط الاختصار…", "Tapez le raccourci…", "শর্টকাট চাপুন…", "Pressione o atalho…", "Нажмите сочетание…", "Tekan pintasan…", "Kısayola bas…"],
        .shortcutHint: ["Use at least one of ⌘, ⌃ or ⌥. Delete clears it, Esc cancels.", "至少使用 ⌘、⌃ 或 ⌥ 中的一个。按 Delete 键清除，按 Esc 键取消。", "⌘, ⌃ या ⌥ में से कम से कम एक का उपयोग करें। Delete से हटाएँ, Esc से रद्द करें।", "Usa al menos ⌘, ⌃ u ⌥. Suprimir lo borra y Esc cancela.", "استخدم واحدًا على الأقل من ⌘ أو ⌃ أو ⌥. يمسحه Delete ويلغي Esc.", "Utilisez au moins ⌘, ⌃ ou ⌥. Supprimer l'efface, Échap annule.", "⌘, ⌃ বা ⌥-এর অন্তত একটি ব্যবহার করুন। Delete মুছে দেয়, Esc বাতিল করে।", "Use pelo menos ⌘, ⌃ ou ⌥. Delete apaga, Esc cancela.", "Используйте хотя бы одну из клавиш ⌘, ⌃ или ⌥. Delete удаляет, Esc отменяет.", "Gunakan setidaknya salah satu dari ⌘, ⌃, atau ⌥. Delete menghapus, Esc membatalkan.", "En az bir ⌘, ⌃ veya ⌥ kullan. Delete siler, Esc iptal eder."],
        .updates: ["Updates", "更新", "अपडेट", "Actualizaciones", "التحديثات", "Mises à jour", "আপডেট", "Atualizações", "Обновления", "Pembaruan", "Güncellemeler"],
        .updateAuto: ["Check for updates daily", "每天检查更新", "रोज़ अपडेट जाँचें", "Buscar actualizaciones a diario", "التحقق من التحديثات يوميًا", "Rechercher les mises à jour chaque jour", "প্রতিদিন আপডেট দেখুন", "Verificar atualizações diariamente", "Проверять обновления ежедневно", "Periksa pembaruan setiap hari", "Güncellemeleri günlük kontrol et"],
        .updateCheck: ["Check Now", "立即检查", "अभी जाँचें", "Buscar ahora", "تحقق الآن", "Rechercher maintenant", "এখনই দেখুন", "Verificar agora", "Проверить сейчас", "Periksa Sekarang", "Şimdi Kontrol Et"],
        .updateChecking: ["Checking…", "正在检查…", "जाँच हो रही है…", "Buscando…", "جارٍ التحقق…", "Recherche…", "দেখা হচ্ছে…", "Verificando…", "Проверка…", "Memeriksa…", "Kontrol ediliyor…"],
        .upToDate: ["CoPi is up to date", "CoPi 已是最新版本", "CoPi अप टू डेट है", "CoPi está actualizado", "‏CoPi محدَّث", "CoPi est à jour", "CoPi আপ টু ডেট", "O CoPi está atualizado", "CoPi обновлён", "CoPi sudah versi terbaru", "CoPi güncel"],
        .updateAvailable: ["Version %@ is available", "有新版本 %@ 可用", "संस्करण %@ उपलब्ध है", "Versión %@ disponible", "الإصدار %@ متاح", "La version %@ est disponible", "সংস্করণ %@ পাওয়া যাচ্ছে", "A versão %@ está disponível", "Доступна версия %@", "Versi %@ tersedia", "%@ sürümü mevcut"],
        .updateInstall: ["Install and Restart", "安装并重新启动", "इंस्टॉल करें और फिर से शुरू करें", "Instalar y reiniciar", "تثبيت وإعادة التشغيل", "Installer et redémarrer", "ইনস্টল করে আবার চালু করুন", "Instalar e reiniciar", "Установить и перезапустить", "Instal dan Mulai Ulang", "Kur ve Yeniden Başlat"],
        .updateInstalling: ["Installing…", "正在安装…", "इंस्टॉल हो रहा है…", "Instalando…", "جارٍ التثبيت…", "Installation…", "ইনস্টল হচ্ছে…", "Instalando…", "Установка…", "Menginstal…", "Kuruluyor…"],
        .updateFailed: ["Couldn't check for updates", "无法检查更新", "अपडेट की जाँच नहीं हो सकी", "No se pudo buscar actualizaciones", "تعذّر التحقق من التحديثات", "Impossible de rechercher les mises à jour", "আপডেট দেখা যায়নি", "Não foi possível verificar atualizações", "Не удалось проверить обновления", "Tidak dapat memeriksa pembaruan", "Güncellemeler kontrol edilemedi"],
        .updateNote: ["Contacts github.com only when you check. Nothing else is sent.", "仅在检查时连接 github.com，不会发送其他任何内容。", "केवल जाँच करने पर github.com से संपर्क होता है। और कुछ नहीं भेजा जाता।", "Solo se conecta a github.com cuando buscas. No se envía nada más.", "يتصل بـ github.com فقط عند التحقق. لا يُرسل أي شيء آخر.", "Se connecte à github.com uniquement lors d'une recherche. Rien d'autre n'est envoyé.", "শুধু যাচাই করার সময় github.com-এ যোগাযোগ করে। অন্য কিছু পাঠানো হয় না।", "Conecta-se ao github.com apenas quando você verifica. Nada mais é enviado.", "Обращается к github.com только при проверке. Больше ничего не отправляется.", "Hanya menghubungi github.com saat Anda memeriksa. Tidak ada hal lain yang dikirim.", "Yalnızca kontrol ettiğinde github.com'a bağlanır. Başka hiçbir şey gönderilmez."],
        .accessBlocked: ["macOS is limiting CoPi's clipboard access. Allow it in Privacy & Security → Paste from Other Apps.", "macOS 正在限制 CoPi 访问剪贴板。请在“隐私与安全性”→“从其他 App 粘贴”中允许。", "macOS CoPi की क्लिपबोर्ड पहुँच सीमित कर रहा है। गोपनीयता और सुरक्षा → अन्य ऐप्स से पेस्ट करें में इसकी अनुमति दें।", "macOS está limitando el acceso de CoPi al portapapeles. Permítelo en Privacidad y seguridad → Pegar desde otras apps.", "يقيّد macOS وصول CoPi إلى الحافظة. اسمح به في الخصوصية والأمن ← اللصق من التطبيقات الأخرى.", "macOS limite l'accès de CoPi au presse-papiers. Autorisez-le dans Confidentialité et sécurité → Coller depuis d'autres apps.", "macOS CoPi-এর ক্লিপবোর্ড অ্যাক্সেস সীমিত করছে। গোপনীয়তা ও নিরাপত্তা → অন্য অ্যাপ থেকে পেস্ট-এ অনুমতি দিন।", "O macOS está limitando o acesso do CoPi à área de transferência. Permita em Privacidade e Segurança → Colar de outros apps.", "macOS ограничивает доступ CoPi к буферу обмена. Разрешите его в разделе «Конфиденциальность и безопасность» → «Вставка из других приложений».", "macOS membatasi akses papan klip CoPi. Izinkan di Privasi & Keamanan → Tempel dari App Lain.", "macOS, CoPi'nin panoya erişimini kısıtlıyor. Gizlilik ve Güvenlik → Diğer Uygulamalardan Yapıştır bölümünden izin ver."],
        .openPrivacy: ["Open Privacy Settings", "打开隐私设置", "गोपनीयता सेटिंग्स खोलें", "Abrir ajustes de privacidad", "فتح إعدادات الخصوصية", "Ouvrir les réglages de confidentialité", "গোপনীয়তা সেটিংস খুলুন", "Abrir ajustes de privacidade", "Открыть настройки конфиденциальности", "Buka Pengaturan Privasi", "Gizlilik Ayarlarını Aç"],
        .appearance: ["Appearance", "外观", "दिखावट", "Apariencia", "المظهر", "Apparence", "চেহারা", "Aparência", "Оформление", "Tampilan", "Görünüm"],
        .theme: ["Theme", "主题", "थीम", "Tema", "السمة", "Thème", "থিম", "Tema", "Тема", "Tema", "Tema"],
        .matchSystem: ["Match System", "跟随系统", "सिस्टम के अनुसार", "Igual que el sistema", "مطابقة النظام", "Suivre le système", "সিস্টেম অনুযায়ী", "Igual ao sistema", "Как в системе", "Ikuti Sistem", "Sistemi Takip Et"],
        .themeLight: ["Light", "浅色", "हल्का", "Claro", "فاتح", "Clair", "হালকা", "Claro", "Светлая", "Terang", "Açık"],
        .themeDark: ["Dark", "深色", "गहरा", "Oscuro", "داكن", "Sombre", "গাঢ়", "Escuro", "Тёмная", "Gelap", "Koyu"],
        .accent: ["Accent color:", "强调色：", "एक्सेंट रंग:", "Color de énfasis:", "لون التمييز:", "Couleur d’accentuation :", "অ্যাকসেন্ট রং:", "Cor de destaque:", "Цвет акцента:", "Warna aksen:", "Vurgu rengi:"],
        .blue: ["Blue", "蓝色", "नीला", "Azul", "أزرق", "Bleu", "নীল", "Azul", "Синий", "Biru", "Mavi"],
        .purple: ["Purple", "紫色", "बैंगनी", "Morado", "بنفسجي", "Violet", "বেগুনি", "Roxo", "Фиолетовый", "Ungu", "Mor"],
        .pink: ["Pink", "粉色", "गुलाबी", "Rosa", "وردي", "Rose", "গোলাপি", "Rosa", "Розовый", "Merah Muda", "Pembe"],
        .red: ["Red", "红色", "लाल", "Rojo", "أحمر", "Rouge", "লাল", "Vermelho", "Красный", "Merah", "Kırmızı"],
        .orange: ["Orange", "橙色", "नारंगी", "Naranja", "برتقالي", "Orange", "কমলা", "Laranja", "Оранжевый", "Oranye", "Turuncu"],
        .yellow: ["Yellow", "黄色", "पीला", "Amarillo", "أصفر", "Jaune", "হলুদ", "Amarelo", "Жёлтый", "Kuning", "Sarı"],
        .green: ["Green", "绿色", "हरा", "Verde", "أخضر", "Vert", "সবুজ", "Verde", "Зелёный", "Hijau", "Yeşil"],
        .graphite: ["Graphite", "石墨色", "ग्रेफ़ाइट", "Grafito", "رمادي غرافيت", "Graphite", "গ্রাফাইট", "Grafite", "Графитовый", "Grafit", "Grafit"],
        .onbWindow: ["Welcome", "欢迎", "स्वागत है", "Bienvenido", "مرحبًا", "Bienvenue", "স্বাগতম", "Boas-vindas", "Добро пожаловать", "Selamat Datang", "Hoş geldin"],
        .onbWelcomeTitle: ["Welcome to CoPi", "欢迎使用 CoPi", "CoPi में आपका स्वागत है", "Te damos la bienvenida a CoPi", "مرحبًا بك في CoPi", "Bienvenue dans CoPi", "CoPi-তে স্বাগতম", "Boas-vindas ao CoPi", "Добро пожаловать в CoPi", "Selamat datang di CoPi", "CoPi'ye hoş geldin"],
        .onbWelcomeBody: ["A clipboard manager for your Mac, right in the menu bar. Everything you copy is kept for you.", "Mac 上的剪贴板管理器，就在菜单栏中。你拷贝的所有内容都会为你保留。", "आपके Mac के लिए क्लिपबोर्ड मैनेजर, सीधे मेनू बार में। आप जो भी कॉपी करते हैं, वह आपके लिए सहेजा रहता है।", "Un gestor del portapapeles para tu Mac, en la barra de menús. Todo lo que copias se guarda para ti.", "مدير حافظة لجهاز Mac، مباشرةً في شريط القوائم. كل ما تنسخه يُحفظ لك.", "Un gestionnaire de presse-papiers pour votre Mac, directement dans la barre des menus. Tout ce que vous copiez est conservé.", "আপনার Mac-এর জন্য একটি ক্লিপবোর্ড ম্যানেজার, সরাসরি মেনু বারে। আপনি যা কপি করেন সব আপনার জন্য রাখা থাকে।", "Um gerenciador de área de transferência para o seu Mac, direto na barra de menus. Tudo o que você copia fica guardado.", "Менеджер буфера обмена для Mac прямо в строке меню. Всё, что вы копируете, сохраняется.", "Pengelola papan klip untuk Mac Anda, langsung di bar menu. Semua yang Anda salin disimpan untuk Anda.", "Mac'in için, doğrudan menü çubuğunda bir pano yöneticisi. Kopyaladığın her şey senin için saklanır."],
        .onbCopiesTitle: ["Everything you copy", "你拷贝的一切", "आपकी हर कॉपी", "Todo lo que copias", "كل ما تنسخه", "Tout ce que vous copiez", "আপনার সব কপি", "Tudo o que você copia", "Всё, что вы копируете", "Semua yang Anda salin", "Kopyaladığın her şey"],
        .onbCopiesBody: ["Text, links, images and files appear as tiles with previews. Click one to copy it again.", "文本、链接、图像和文件会以带预览的方块显示。点按一个即可再次拷贝。", "टेक्स्ट, लिंक, इमेज और फ़ाइलें प्रीव्यू वाली टाइलों के रूप में दिखती हैं। फिर से कॉपी करने के लिए किसी पर क्लिक करें।", "Textos, enlaces, imágenes y archivos aparecen como mosaicos con vista previa. Haz clic en uno para copiarlo de nuevo.", "تظهر النصوص والروابط والصور والملفات كمربعات مع معاينة. انقر على أحدها لنسخه مجددًا.", "Textes, liens, images et fichiers apparaissent en vignettes avec aperçu. Cliquez sur l'une d'elles pour la copier à nouveau.", "টেক্সট, লিংক, ছবি ও ফাইল প্রিভিউসহ টাইল হিসেবে দেখা যায়। আবার কপি করতে যেকোনোটিতে ক্লিক করুন।", "Textos, links, imagens e arquivos aparecem como blocos com pré-visualização. Clique em um para copiá-lo novamente.", "Текст, ссылки, изображения и файлы показываются плитками с превью. Нажмите на плитку, чтобы скопировать её снова.", "Teks, tautan, gambar, dan file muncul sebagai ubin dengan pratinjau. Klik salah satunya untuk menyalinnya lagi.", "Metinler, bağlantılar, resimler ve dosyalar önizlemeli kutular olarak görünür. Tekrar kopyalamak için birine tıkla."],
        .onbFindTitle: ["Find it fast", "快速找到", "जल्दी खोजें", "Encuéntralo rápido", "اعثر عليه بسرعة", "Retrouvez-le vite", "দ্রুত খুঁজুন", "Encontre rápido", "Быстрый поиск", "Temukan dengan cepat", "Hızlıca bul"],
        .onbFindBody: ["Type to search, move with the arrow keys and press Return. Set a shortcut in Settings to open CoPi from anywhere.", "输入即可搜索，用方向键移动，然后按下 Return 键。在设置中设定快捷键，即可随时打开 CoPi。", "खोजने के लिए टाइप करें, तीर कुंजियों से चलें और Return दबाएँ। कहीं से भी CoPi खोलने के लिए सेटिंग्स में शॉर्टकट सेट करें।", "Escribe para buscar, muévete con las flechas y pulsa Retorno. Define un atajo en Ajustes para abrir CoPi desde cualquier lugar.", "اكتب للبحث وتنقّل بمفاتيح الأسهم ثم اضغط Return. عيّن اختصارًا في الإعدادات لفتح CoPi من أي مكان.", "Tapez pour rechercher, déplacez-vous avec les flèches et appuyez sur Retour. Définissez un raccourci dans les Réglages pour ouvrir CoPi de n'importe où.", "খুঁজতে টাইপ করুন, তীর কী দিয়ে সরান এবং Return চাপুন। যেকোনো জায়গা থেকে CoPi খুলতে সেটিংসে একটি শর্টকাট দিন।", "Digite para buscar, mova-se com as setas e pressione Return. Defina um atalho nos Ajustes para abrir o CoPi de qualquer lugar.", "Начните печатать для поиска, перемещайтесь стрелками и нажмите Return. Задайте сочетание клавиш в настройках, чтобы открывать CoPi откуда угодно.", "Ketik untuk mencari, bergerak dengan tombol panah, lalu tekan Return. Atur pintasan di Pengaturan untuk membuka CoPi dari mana saja.", "Aramak için yaz, ok tuşlarıyla gez ve Return'e bas. CoPi'yi her yerden açmak için Ayarlar'dan bir kısayol belirle."],
        .onbPrivacyTitle: ["Stays on your Mac", "只保存在你的 Mac 上", "आपके Mac पर ही रहता है", "Se queda en tu Mac", "يبقى على جهاز Mac", "Reste sur votre Mac", "আপনার Mac-এই থাকে", "Fica no seu Mac", "Остаётся на вашем Mac", "Tetap di Mac Anda", "Mac'inde kalır"],
        .onbPrivacyBody: ["Your history is stored only on this Mac. If macOS asks about clipboard access, allow CoPi.", "你的历史记录只存储在这台 Mac 上。如果 macOS 询问剪贴板访问权限，请允许 CoPi。", "आपका इतिहास केवल इसी Mac पर सहेजा जाता है। अगर macOS क्लिपबोर्ड पहुँच के बारे में पूछे, तो CoPi को अनुमति दें।", "Tu historial se guarda solo en este Mac. Si macOS pregunta por el acceso al portapapeles, permite CoPi.", "يُحفظ سجلك على جهاز Mac هذا فقط. إذا سأل macOS عن الوصول إلى الحافظة، فاسمح لـ CoPi.", "Votre historique est stocké uniquement sur ce Mac. Si macOS demande l'accès au presse-papiers, autorisez CoPi.", "আপনার ইতিহাস শুধু এই Mac-এ রাখা হয়। macOS ক্লিপবোর্ড অ্যাক্সেস চাইলে CoPi-কে অনুমতি দিন।", "Seu histórico fica guardado só neste Mac. Se o macOS perguntar sobre o acesso à área de transferência, permita o CoPi.", "История хранится только на этом Mac. Если macOS спросит о доступе к буферу обмена, разрешите его CoPi.", "Riwayat Anda hanya disimpan di Mac ini. Jika macOS menanyakan akses papan klip, izinkan CoPi.", "Geçmişin yalnızca bu Mac'te saklanır. macOS pano erişimini sorarsa CoPi'ye izin ver."],
        .onbNext: ["Continue", "继续", "जारी रखें", "Continuar", "متابعة", "Continuer", "চালিয়ে যান", "Continuar", "Продолжить", "Lanjutkan", "Devam"],
        .onbBack: ["Back", "返回", "वापस", "Atrás", "رجوع", "Retour", "পেছনে", "Voltar", "Назад", "Kembali", "Geri"],
        .onbDone: ["Get started", "开始使用", "शुरू करें", "Empezar", "ابدأ", "Commencer", "শুরু করুন", "Começar", "Начать", "Mulai", "Başla"],
        .recordCopies: ["Save Copied Items", "保存拷贝的内容", "कॉपी की गई चीज़ें सहेजें", "Guardar lo copiado", "حفظ العناصر المنسوخة", "Enregistrer les éléments copiés", "কপি করা আইটেম সংরক্ষণ করুন", "Salvar itens copiados", "Сохранять скопированное", "Simpan Item yang Disalin", "Kopyalananları Kaydet"],
        .recordHint: [
            "Turn off to stop adding new copies to the history.",
            "关闭后，新拷贝的内容将不再添加到历史记录。",
            "बंद करने पर नई कॉपी इतिहास में नहीं जुड़ेंगी।",
            "Desactívalo para dejar de añadir nuevas copias al historial.",
            "أوقفه لكي لا تُضاف النُّسخ الجديدة إلى السجل.",
            "Désactivez pour ne plus ajouter les nouvelles copies à l'historique.",
            "বন্ধ করলে নতুন কপি ইতিহাসে যোগ হবে না।",
            "Desative para deixar de adicionar novas cópias ao histórico.",
            "Выключите, чтобы новые копии не добавлялись в историю.",
            "Matikan agar salinan baru tidak ditambahkan ke riwayat.",
            "Kapatırsan yeni kopyalar geçmişe eklenmez.",
        ],
        .history: ["History", "历史记录", "इतिहास", "Historial", "السجل", "Historique", "ইতিহাস", "Histórico", "История", "Riwayat", "Geçmiş"],
        .itemCount: ["Items saved: %d", "已保存项目：%d", "सहेजे गए आइटम: %d", "Elementos guardados: %d", "العناصر المحفوظة: %d", "Éléments enregistrés : %d", "সংরক্ষিত আইটেম: %d", "Itens salvos: %d", "Сохранено элементов: %d", "Item tersimpan: %d", "Kayıtlı öğe: %d"],
        .historyHint: ["Up to %d items are kept.", "最多保留 %d 项。", "अधिकतम %d आइटम रखे जाते हैं।", "Se guardan hasta %d elementos.", "يُحتفظ بما يصل إلى %d عنصر.", "Jusqu'à %d éléments sont conservés.", "সর্বোচ্চ %dটি আইটেম রাখা হয়।", "São mantidos até %d itens.", "Хранится до %d элементов.", "Hingga %d item disimpan.", "En fazla %d öğe saklanır."],
        .version: ["Version %@", "版本 %@", "संस्करण %@", "Versión %@", "الإصدار %@", "Version %@", "সংস্করণ %@", "Versão %@", "Версия %@", "Versi %@", "Sürüm %@"],
        .aboutBody: [
            "A simple clipboard manager that lives in your menu bar and keeps what you copy.",
            "一款驻留在菜单栏、保存你所拷贝内容的简洁剪贴板管理器。",
            "एक सरल क्लिपबोर्ड मैनेजर जो मेनू बार में रहता है और आपकी कॉपी की गई चीज़ें सँभालकर रखता है।",
            "Un gestor de portapapeles sencillo que vive en la barra de menús y guarda lo que copias.",
            "مدير حافظة بسيط يعيش في شريط القائمة ويحتفظ بما تنسخه.",
            "Un gestionnaire de presse-papiers simple qui vit dans la barre des menus et conserve ce que vous copiez.",
            "একটি সহজ ক্লিপবোর্ড ম্যানেজার যা মেনু বারে থাকে এবং আপনার কপি করা জিনিস রেখে দেয়।",
            "Um gerenciador de área de transferência simples que fica na barra de menus e guarda o que você copia.",
            "Простой менеджер буфера обмена в строке меню, который хранит всё, что вы копируете.",
            "Pengelola papan klip sederhana yang ada di bar menu dan menyimpan apa yang Anda salin.",
            "Menü çubuğunda yaşayan, kopyaladıklarını saklayan basit bir pano yöneticisi.",
        ],
    ]

    /// Every key exists in every language, nothing is empty, and each translation keeps the English placeholders.
    static func selfCheck() {
        func placeholders(_ s: String) -> [String] {
            s.matches(of: /%[@d]/).map { String($0.output) }
        }
        for key in K.allCases {
            let values = table[key] ?? []
            precondition(values.count == Lang.allCases.count, "\(key): \(values.count) translations")
            for (lang, value) in zip(Lang.allCases, values) {
                precondition(!value.isEmpty, "\(key) empty in \(lang)")
                precondition(placeholders(value) == placeholders(values[0]), "\(key) placeholders differ in \(lang)")
            }
        }
        print("strings OK: \(K.allCases.count) keys × \(Lang.allCases.count) languages")
    }
}

/// Current UI language; views re-render when it changes.
@MainActor @Observable
final class Localizer {
    static let shared = Localizer()

    /// nil follows the system language.
    var choice: Lang? = UserDefaults.standard.string(forKey: "language").flatMap(Lang.init(rawValue:)) {
        didSet { UserDefaults.standard.set(choice?.rawValue, forKey: "language") }
    }

    var lang: Lang { choice ?? .system }

    func callAsFunction(_ key: K, _ args: CVarArg...) -> String {
        let value = Strings.table[key]![Lang.allCases.firstIndex(of: lang)!]
        return args.isEmpty ? value : String(format: value, locale: lang.locale, arguments: args)
    }
}

@MainActor let L = Localizer.shared

/// Applies the chosen language's locale (dates, digits) and writing direction to a view tree.
struct Localized<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .environment(\.locale, L.lang.locale)
            .environment(\.layoutDirection, L.lang.isRTL ? .rightToLeft : .leftToRight)
            .modifier(AccentTint())
    }
}
