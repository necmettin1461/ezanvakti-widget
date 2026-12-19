// Widget arayuz cevirileri (tr / en / ar)

.pragma library

var languages = ["tr", "en", "ar"]

var strings = {
    tr: {
        imsak: "İmsak",
        sunrise: "Güneş",
        dhuhr: "Öğle",
        asr: "İkindi",
        maghrib: "Akşam",
        isha: "Yatsı",
        title: "Namaz Vakitleri",
        nextPrayer: "⏰ Bir Sonraki Vakit",
        notification: "KARDEŞİM ÖNCE NAMAZ! %1 vakti için %2 dk kaldı!",
        errTodayNotFound: "Bugünün vakti bulunamadı",
        errNoData: "Veri alınamadı",
        errParse: "Veri işlenirken hata: %1",
        errConnection: "Bağlantı hatası: %1",
        language: "Dil:",
        languageAuto: "Sistem dili",
        country: "Ülke:",
        city: "Şehir:",
        district: "İlçe:",
        loadingCountries: "Ülkeler yükleniyor...",
        loadingCities: "Şehirler yükleniyor...",
        loadingDistricts: "İlçeler yükleniyor...",
        cacheDays: "Önbellek günü:",
        cacheHint: "Çevrimdışı kullanım için kaç günlük veri indirileceğini belirler. İnternet olmadan da vakitleri görebilirsiniz.",
        notificationSettings: "Bildirim ayarları:",
        minutesBefore: "dk önce",
        sourceInfo: "Namaz vakitleri T.C. Diyanet İşleri Başkanlığı verilerinden alınmaktadır. 202 ülke desteklenmektedir."
    },
    en: {
        imsak: "Imsak",
        sunrise: "Sunrise",
        dhuhr: "Dhuhr",
        asr: "Asr",
        maghrib: "Maghrib",
        isha: "Isha",
        title: "Prayer Times",
        nextPrayer: "⏰ Next Prayer",
        notification: "Prayer comes first! %2 min left until %1.",
        errTodayNotFound: "Today's prayer times not found",
        errNoData: "No data received",
        errParse: "Error while processing data: %1",
        errConnection: "Connection error: %1",
        language: "Language:",
        languageAuto: "System language",
        country: "Country:",
        city: "City:",
        district: "District:",
        loadingCountries: "Loading countries...",
        loadingCities: "Loading cities...",
        loadingDistricts: "Loading districts...",
        cacheDays: "Cache days:",
        cacheHint: "How many days of data to download for offline use. Prayer times stay available without an internet connection.",
        notificationSettings: "Notifications:",
        minutesBefore: "min before",
        sourceInfo: "Prayer times are provided by the Presidency of Religious Affairs of Türkiye (Diyanet). 202 countries are supported."
    },
    ar: {
        imsak: "الإمساك",
        sunrise: "الشروق",
        dhuhr: "الظهر",
        asr: "العصر",
        maghrib: "المغرب",
        isha: "العشاء",
        title: "مواقيت الصلاة",
        nextPrayer: "⏰ الصلاة القادمة",
        notification: "الصلاة أولاً! بقي %2 دقيقة على %1.",
        errTodayNotFound: "لم يتم العثور على مواقيت اليوم",
        errNoData: "لم يتم استلام البيانات",
        errParse: "خطأ أثناء معالجة البيانات: %1",
        errConnection: "خطأ في الاتصال: %1",
        language: "اللغة:",
        languageAuto: "لغة النظام",
        country: "الدولة:",
        city: "المدينة:",
        district: "المنطقة:",
        loadingCountries: "جارٍ تحميل الدول...",
        loadingCities: "جارٍ تحميل المدن...",
        loadingDistricts: "جارٍ تحميل المناطق...",
        cacheDays: "أيام التخزين المؤقت:",
        cacheHint: "عدد أيام البيانات التي يتم تنزيلها للاستخدام دون اتصال. ستبقى المواقيت متاحة بدون إنترنت.",
        notificationSettings: "الإشعارات:",
        minutesBefore: "دقيقة قبل",
        sourceInfo: "مواقيت الصلاة مأخوذة من رئاسة الشؤون الدينية التركية (ديانت). يتم دعم 202 دولة."
    }
}

// Display names of the languages, always shown in their own language
var languageNames = { tr: "Türkçe", en: "English", ar: "العربية" }

// "auto" -> language of the system locale, falling back to English
function resolve(lang, systemLocaleName) {
    if (languages.indexOf(lang) !== -1)
        return lang
    var sys = (systemLocaleName || "").split(/[_-]/)[0]
    return languages.indexOf(sys) !== -1 ? sys : "en"
}

function tr(lang, key) {
    var table = strings[lang] || strings.en
    var text = table[key] !== undefined ? table[key] : strings.tr[key]
    for (var i = 2; i < arguments.length; i++)
        text = text.replace("%" + (i - 1), arguments[i])
    return text
}

// Turkish names for "tr", English names (API offers no Arabic) otherwise
function placeName(lang, nameTr, nameEn) {
    return (lang === "tr" || !nameEn) ? nameTr : nameEn
}

function compareNames(lang) {
    var locale = lang === "tr" ? "tr" : "en"
    return function(a, b) { return a.localeCompare(b, locale) }
}
