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
    case launchAtLogin, versionLabel, built, globalShortcut, showHide, recordShortcut, typeShortcut, shortcutHint
    case recordCopies, recordHint, history, itemCount, historyHint
    case version, aboutBody
    case updates, updateAuto, updateCheck, updateChecking, upToDate, updateAvailable, updateInstall, updateInstalling, updateFailed, updateNote
    case accessBlocked, openPrivacy
    case appearance, theme, matchSystem, themeLight, themeDark, accent
    case blue, purple, pink, red, orange, yellow, green, graphite
}

enum Strings {
    // Values in Lang.allCases order: en, zh, hi, es, ar, fr, bn, pt, ru, id, tr
    static let table: [K: [String]] = [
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
        .built: ["Built", "构建时间", "बिल्ड समय", "Compilado", "وقت البناء", "Compilé", "বিল্ডের সময়", "Compilado", "Собрано", "Dibuat", "Derlenme"],
        .globalShortcut: ["Global Shortcut", "全局快捷键", "ग्लोबल शॉर्टकट", "Atajo global", "اختصار عام", "Raccourci global", "গ্লোবাল শর্টকাট", "Atalho global", "Глобальное сочетание клавиш", "Pintasan Global", "Genel Kısayol"],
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
        .historyHint: [
            "Up to %d items are kept. Passwords from password managers are never saved.",
            "最多保留 %d 项。来自密码管理器的密码绝不会被保存。",
            "अधिकतम %d आइटम रखे जाते हैं। पासवर्ड मैनेजर के पासवर्ड कभी सहेजे नहीं जाते।",
            "Se guardan hasta %d elementos. Las contraseñas de los gestores de contraseñas nunca se guardan.",
            "يُحتفظ بما يصل إلى %d عنصر. لا تُحفظ أبدًا كلمات السر القادمة من مديري كلمات السر.",
            "Jusqu'à %d éléments sont conservés. Les mots de passe des gestionnaires de mots de passe ne sont jamais enregistrés.",
            "সর্বোচ্চ %dটি আইটেম রাখা হয়। পাসওয়ার্ড ম্যানেজারের পাসওয়ার্ড কখনো সংরক্ষণ করা হয় না।",
            "São mantidos até %d itens. Senhas de gerenciadores de senhas nunca são salvas.",
            "Хранится до %d элементов. Пароли из менеджеров паролей никогда не сохраняются.",
            "Hingga %d item disimpan. Kata sandi dari pengelola kata sandi tidak pernah disimpan.",
            "En fazla %d öğe saklanır. Parola yöneticilerinden gelen parolalar asla kaydedilmez.",
        ],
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
