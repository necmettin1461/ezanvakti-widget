import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "../code/translations.js" as T

KCM.SimpleKCM {
    // currentValue Qt <= 6.8'de salt-okunur; alias'a yazmak TypeError firlatir.
    // Bu yuzden duz property + currentIndex yonetimi kullaniliyor.
    property string cfg_language
    property int cfg_countryCode
    property int cfg_cityCode
    property int cfg_districtCode
    property alias cfg_cacheDays: cacheDaysSpinBox.value
    property alias cfg_notifyImsak: notifyImsakCheck.checked
    property alias cfg_notifyImsakMinutes: notifyImsakMinutesSpinBox.value
    property alias cfg_notifySunrise: notifySunriseCheck.checked
    property alias cfg_notifySunriseMinutes: notifySunriseMinutesSpinBox.value
    property alias cfg_notifyDhuhr: notifyDhuhrCheck.checked
    property alias cfg_notifyDhuhrMinutes: notifyDhuhrMinutesSpinBox.value
    property alias cfg_notifyAsr: notifyAsrCheck.checked
    property alias cfg_notifyAsrMinutes: notifyAsrMinutesSpinBox.value
    property alias cfg_notifyMaghrib: notifyMaghribCheck.checked
    property alias cfg_notifyMaghribMinutes: notifyMaghribMinutesSpinBox.value
    property alias cfg_notifyIsha: notifyIshaCheck.checked
    property alias cfg_notifyIshaMinutes: notifyIshaMinutesSpinBox.value
    property string cfg_countryName
    property string cfg_countryNameEn
    property string cfg_cityName
    property string cfg_cityNameEn
    property string cfg_districtName

    property var countries: []
    property var cities: []
    property var districts: []
    property bool loadingCountries: false
    property bool loadingCities: false
    property bool loadingDistricts: false

    readonly property string uiLang: T.resolve(cfg_language, Qt.locale().name)

    LayoutMirroring.enabled: uiLang === "ar"
    LayoutMirroring.childrenInherit: true

    Component.onCompleted: {
        loadCountries()
    }

    onUiLangChanged: {
        countries = localize(countries)
        cities = localize(cities)
        countryCombo.currentIndex = indexOfCode(countries, cfg_countryCode)
        cityCombo.currentIndex = indexOfCode(cities, cfg_cityCode)
    }

    // Set displayName for the current language and sort alphabetically
    function localize(list) {
        var result = list.map(function(item) {
            return {
                name: item.name,
                nameEn: item.nameEn,
                code: item.code,
                displayName: T.placeName(uiLang, item.name, item.nameEn)
            }
        })
        var compare = T.compareNames(uiLang)
        result.sort(function(a, b) { return compare(a.displayName, b.displayName) })
        return result
    }

    function indexOfCode(list, code) {
        for (var i = 0; i < list.length; i++) {
            if (list[i].code === code)
                return i
        }
        return -1
    }

    function loadCountries() {
        loadingCountries = true
        countries = []

        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loadingCountries = false
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText)
                        countries = localize(response.map(function(c) {
                            return {
                                name: c.UlkeAdi,
                                nameEn: c.UlkeAdiEn,
                                code: parseInt(c.UlkeID)
                            }
                        }))

                        // Set current country
                        var found = false
                        for (var i = 0; i < countries.length; i++) {
                            if (countries[i].code === cfg_countryCode) {
                                countryCombo.currentIndex = i
                                loadCities(countries[i].code)
                                found = true
                                break
                            }
                        }

                        // If not found, select first country
                        if (!found && countries.length > 0) {
                            countryCombo.currentIndex = 0
                            cfg_countryCode = countries[0].code
                            cfg_countryName = countries[0].name
                            cfg_countryNameEn = countries[0].nameEn
                            loadCities(countries[0].code)
                        }
                    } catch (e) {
                        console.error("Country loading error:", e)
                    }
                }
            }
        }
        xhr.open("GET", "https://ezanvakti.emushaf.net/ulkeler")
        xhr.send()
    }

    function loadCities(countryCode) {
        loadingCities = true
        cities = []
        districts = []

        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loadingCities = false
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText)
                        cities = localize(response.map(function(c) {
                            return {
                                name: c.SehirAdi,
                                nameEn: c.SehirAdiEn,
                                code: parseInt(c.SehirID)
                            }
                        }))

                        // Set current city
                        var found = false
                        for (var i = 0; i < cities.length; i++) {
                            if (cities[i].code === cfg_cityCode) {
                                cityCombo.currentIndex = i
                                loadDistricts(cities[i].code)
                                found = true
                                break
                            }
                        }

                        // If not found, select first city
                        if (!found && cities.length > 0) {
                            cityCombo.currentIndex = 0
                            cfg_cityCode = cities[0].code
                            cfg_cityName = cities[0].name
                            cfg_cityNameEn = cities[0].nameEn
                            loadDistricts(cities[0].code)
                        }
                    } catch (e) {
                        console.error("City loading error:", e)
                    }
                }
            }
        }
        xhr.open("GET", "https://ezanvakti.emushaf.net/sehirler/" + countryCode)
        xhr.send()
    }

    function loadDistricts(cityCode) {
        loadingDistricts = true
        districts = []

        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loadingDistricts = false
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText)
                        districts = response.map(function(d) {
                            return {
                                name: d.IlceAdi,
                                code: parseInt(d.IlceID)
                            }
                        })

                        // Set current district or first district
                        var found = false
                        for (var i = 0; i < districts.length; i++) {
                            if (districts[i].code === cfg_districtCode) {
                                districtCombo.currentIndex = i
                                found = true
                                break
                            }
                        }

                        // If not found, select first district
                        if (!found && districts.length > 0) {
                            districtCombo.currentIndex = 0
                            cfg_districtCode = districts[0].code
                            cfg_districtName = districts[0].name
                        }
                    } catch (e) {
                        console.error("District loading error:", e)
                    }
                }
            }
        }
        xhr.open("GET", "https://ezanvakti.emushaf.net/ilceler/" + cityCode)
        xhr.send()
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: languageCombo
            Kirigami.FormData.label: T.tr(uiLang, "language")
            textRole: "text"
            valueRole: "value"
            model: [
                { text: T.tr(uiLang, "languageAuto"), value: "auto" },
                { text: T.languageNames.tr, value: "tr" },
                { text: T.languageNames.en, value: "en" },
                { text: T.languageNames.ar, value: "ar" }
            ]
            // The model is rebuilt when the language changes, so restore the
            // selection from cfg_language instead of relying on currentIndex.
            onModelChanged: currentIndex = Math.max(0, ["auto"].concat(T.languages).indexOf(cfg_language))
            Component.onCompleted: currentIndex = Math.max(0, ["auto"].concat(T.languages).indexOf(cfg_language))
            onActivated: cfg_language = currentValue
        }

        QQC2.ComboBox {
            id: countryCombo
            Kirigami.FormData.label: T.tr(uiLang, "country")
            textRole: "displayName"
            valueRole: "code"
            model: countries
            enabled: !loadingCountries && countries.length > 0
            onActivated: {
                if (currentIndex >= 0 && currentIndex < countries.length) {
                    var country = countries[currentIndex]
                    cfg_countryName = country.name
                    cfg_countryNameEn = country.nameEn
                    cfg_countryCode = country.code
                    loadCities(country.code)
                }
            }
        }

        QQC2.Label {
            text: loadingCountries ? T.tr(uiLang, "loadingCountries") : ""
            visible: loadingCountries
            font.italic: true
        }

        QQC2.ComboBox {
            id: cityCombo
            Kirigami.FormData.label: T.tr(uiLang, "city")
            textRole: "displayName"
            valueRole: "code"
            model: cities
            enabled: !loadingCities && cities.length > 0
            onActivated: {
                if (currentIndex >= 0 && currentIndex < cities.length) {
                    var city = cities[currentIndex]
                    cfg_cityName = city.name
                    cfg_cityNameEn = city.nameEn
                    cfg_cityCode = city.code
                    loadDistricts(city.code)
                }
            }
        }

        QQC2.Label {
            text: loadingCities ? T.tr(uiLang, "loadingCities") : ""
            visible: loadingCities
            font.italic: true
        }

        QQC2.ComboBox {
            id: districtCombo
            Kirigami.FormData.label: T.tr(uiLang, "district")
            textRole: "name"
            valueRole: "code"
            model: districts
            enabled: !loadingDistricts && districts.length > 0
            onActivated: {
                if (currentIndex >= 0 && currentIndex < districts.length) {
                    var district = districts[currentIndex]
                    cfg_districtCode = district.code
                    cfg_districtName = district.name
                }
            }
        }

        QQC2.Label {
            text: loadingDistricts ? T.tr(uiLang, "loadingDistricts") : ""
            visible: loadingDistricts
            font.italic: true
        }

        Item {
            Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        QQC2.SpinBox {
            id: cacheDaysSpinBox
            Kirigami.FormData.label: T.tr(uiLang, "cacheDays")
            from: 7
            to: 365
            stepSize: 1
            editable: true
        }

        QQC2.Label {
            text: T.tr(uiLang, "cacheHint")
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            color: Kirigami.Theme.disabledTextColor
        }

        Item {
            Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        Kirigami.FormData.label: T.tr(uiLang, "notificationSettings")

        RowLayout {
            QQC2.CheckBox {
                id: notifyImsakCheck
                text: T.tr(uiLang, "imsak")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifyImsakMinutesSpinBox
                from: 1
                to: 60
                enabled: notifyImsakCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifyImsakCheck.checked
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: notifySunriseCheck
                text: T.tr(uiLang, "sunrise")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifySunriseMinutesSpinBox
                from: 1
                to: 60
                enabled: notifySunriseCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifySunriseCheck.checked
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: notifyDhuhrCheck
                text: T.tr(uiLang, "dhuhr")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifyDhuhrMinutesSpinBox
                from: 1
                to: 60
                enabled: notifyDhuhrCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifyDhuhrCheck.checked
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: notifyAsrCheck
                text: T.tr(uiLang, "asr")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifyAsrMinutesSpinBox
                from: 1
                to: 60
                enabled: notifyAsrCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifyAsrCheck.checked
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: notifyMaghribCheck
                text: T.tr(uiLang, "maghrib")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifyMaghribMinutesSpinBox
                from: 1
                to: 60
                enabled: notifyMaghribCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifyMaghribCheck.checked
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: notifyIshaCheck
                text: T.tr(uiLang, "isha")
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
            }
            QQC2.SpinBox {
                id: notifyIshaMinutesSpinBox
                from: 1
                to: 60
                enabled: notifyIshaCheck.checked
            }
            QQC2.Label {
                text: T.tr(uiLang, "minutesBefore")
                enabled: notifyIshaCheck.checked
            }
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            type: Kirigami.MessageType.Information
            text: T.tr(uiLang, "sourceInfo")
            visible: true
        }
    }
}
