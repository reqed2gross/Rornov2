pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: welcomeView

    property color bgCol: "#0B0B0D"
    property color surfaceCol: "#18181D"
    property color textCol: "#F5F5F5"
    property color mutedCol: "#85858F"
    property color accentCol: "#FF7900"
    property string fontFam: "Inter"
    property var greetings: [
        "Рады видеть вас снова.", "Пусть сегодня найдётся что-то интересное.", "Добро пожаловать в Rorno.", "Начнём с хорошего поиска.", "Новая сессия — новые находки.",
        "Пусть всё нужное будет под рукой.", "Хорошего просмотра и лёгкой навигации.", "Ваше пространство уже готово.", "Можно продолжить с того же места.", "Заглянем в свежую ленту?",
        "Сегодня всё начинается с любопытства.", "Пусть поиск будет точным.", "Приятного времени в Rorno.", "Добро пожаловать обратно.", "Пара кликов — и вы у цели.",
        "Лента ждёт новых открытий.", "Пусть интерфейс помогает, а не мешает.", "Всё готово к следующему запросу.", "Найдите то, что искали.", "Хорошего настроения и хорошей навигации.",
        "Ваши сохранённые подборки на месте.", "Продолжайте исследовать в своём темпе.", "Пусть нужный тег найдётся быстро.", "Спокойного и удобного просмотра.", "Рады вашему возвращению.",
        "Сегодня отличный день для новых открытий.", "Начните с избранного или нового поиска.", "Ваш рабочий стол готов.", "Пусть каждый фильтр будет кстати.", "Добро пожаловать в свою ленту.",
        "Пускай нужное найдётся с первого раза.", "Немного порядка — и поиск проще.", "С возвращением к любимым коллекциям.", "Ваши настройки уже применены.", "Выбирайте, что посмотреть дальше.",
        "Хорошего просмотра на большом экране.", "Пусть новая подборка порадует.", "Поиск начинается здесь.", "Всё готово, можно продолжать.", "Желаем приятного просмотра.",
        "Откройте ленту и найдите вдохновение.", "Добро пожаловать в удобный режим.", "Настроение для новых находок?", "Быстрые клавиши уже готовы.", "Сохранённое всегда рядом.",
        "Пусть этот запуск будет лёгким.", "Давайте найдём что-нибудь новое.", "Подборки ждут вас.", "Время для хорошего поиска.", "Rorno снова к вашим услугам.",
        "Надеемся, вам здесь удобно.", "С возвращением к своим тегам.", "Пусть всё будет на своих местах.", "Начните с любого раздела.", "Сегодня можно найти что-то особенное.",
        "Ваша лента — ваш выбор.", "Пусть настройки подстроятся под вас.", "Новые посты уже близко.", "Исследуйте, сохраняйте, возвращайтесь.", "Добро пожаловать в ваш каталог находок.",
        "Ваш следующий поиск — в одном нажатии.", "Пусть фильтры помогут сузить выбор.", "Здесь удобно продолжать.", "Выбирайте тему под настроение.", "Рады, что вы здесь.",
        "Начинайте, когда будете готовы.", "Всё необходимое собрано в одном месте.", "Пусть работа приложения будет плавной.", "Откройте новые возможности поиска.", "Ваши избранные посты ждут.",
        "Хорошего дня и точных запросов.", "Возвращайтесь к тому, что нравится.", "Всё готово для комфортного просмотра.", "Пусть поиск принесёт результат.", "Найдите свою следующую коллекцию.",
        "Удобный просмотр начинается сейчас.", "Хорошего возвращения в Rorno.", "Выберите раздел и продолжайте.", "Ваша лента уже ждёт.", "Надеемся, день проходит хорошо.",
        "Пусть всё откроется быстро.", "Под рукой — поиск, избранное и настройки.", "Сегодня можно начать с чистого листа.", "Вы уже на правильной странице.", "Пусть просмотр будет приятным.",
        "Ваши предпочтения сохранены.", "Управляйте лентой так, как удобно вам.", "Новые идеи начинаются с поиска.", "Доступ к избранному в один клик.", "С возвращением, всё на месте.",
        "Начните с популярного или своего запроса.", "Найдите время для того, что нравится.", "Rorno готов к следующему поиску.", "Спокойного вечера и хороших находок.", "Пусть всё нужное найдётся.",
        "Продолжим с последней подборки?", "Ваш следующий просмотр начинается здесь.", "Сделайте поиск своим.", "Лёгкой навигации по коллекциям.", "Добро пожаловать — выбирайте, куда дальше."
    ]
    property string currentGreeting: ""

    signal openFeedRequested()
    signal skipForeverRequested()

    anchors.fill: parent
    opacity: 1.0

    function chooseGreeting() {
        currentGreeting = greetings[Math.floor(Math.random() * greetings.length)]
    }

    onVisibleChanged: function() {
        if (visible) {
            chooseGreeting()
            entranceAnimation.restart()
        }
    }

    Component.onCompleted: function() {
        chooseGreeting()
        entranceAnimation.start()
    }

    Rectangle {
        anchors.fill: parent
        color: welcomeView.bgCol
        gradient: Gradient {
            GradientStop { position: 0.0; color: welcomeView.bgCol }
            GradientStop { position: 1.0; color: Qt.darker(welcomeView.bgCol, 1.3) }
        }
    }

    Rectangle {
        id: glowSource
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.72, 560)
        height: width
        radius: width / 2
        color: Qt.rgba(welcomeView.accentCol.r, welcomeView.accentCol.g, welcomeView.accentCol.b, 0.18)
        opacity: 0.42
    }

    MultiEffect {
        anchors.fill: glowSource
        source: glowSource
        blurEnabled: true
        blur: 0.9
        blurMax: 64
        autoPaddingEnabled: false
    }

    ParallelAnimation {
        id: entranceAnimation
        NumberAnimation { target: welcomeCard; property: "opacity"; from: 0.0; to: 1.0; duration: 420; easing.type: Easing.OutCubic }
        NumberAnimation { target: welcomeCard; property: "scale"; from: 0.94; to: 1.0; duration: 480; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: welcomeCard
        anchors.centerIn: parent
        width: Math.min(parent.width - 40, 540)
        height: welcomeContent.implicitHeight + 64
        radius: 20
        color: Qt.rgba(welcomeView.surfaceCol.r, welcomeView.surfaceCol.g, welcomeView.surfaceCol.b, 0.94)
        border.width: 1
        border.color: Qt.rgba(welcomeView.textCol.r, welcomeView.textCol.g, welcomeView.textCol.b, 0.14)
        opacity: 0.0
        scale: 0.94

        ColumnLayout {
            id: welcomeContent
            anchors.fill: parent
            anchors.margins: 30
            spacing: 18

            Label {
                text: "Добро пожаловать"
                color: welcomeView.textCol
                font.family: welcomeView.fontFam
                font.pixelSize: 30
                font.bold: true
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }

            Label {
                text: welcomeView.currentGreeting
                color: welcomeView.mutedCol
                font.family: welcomeView.fontFam
                font.pixelSize: 17
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                Layout.minimumHeight: 56
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            Button {
                id: openFeedButton
                Layout.fillWidth: true
                implicitHeight: 52
                text: "Открыть ленту"
                onClicked: function() { welcomeView.openFeedRequested() }
                background: Rectangle { radius: 12; color: openFeedButton.hovered ? "#FF9A32" : welcomeView.accentCol }
                contentItem: Label {
                    text: openFeedButton.text
                    color: "#F5F5F5"
                    font.family: welcomeView.fontFam
                    font.pixelSize: 16
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                id: skipWelcomeButton
                Layout.fillWidth: true
                implicitHeight: 44
                text: "Больше не показывать"
                onClicked: function() { welcomeView.skipForeverRequested() }
                background: Rectangle {
                    radius: 12
                    color: skipWelcomeButton.hovered
                           ? Qt.rgba(welcomeView.textCol.r, welcomeView.textCol.g, welcomeView.textCol.b, 0.12)
                           : Qt.rgba(welcomeView.textCol.r, welcomeView.textCol.g, welcomeView.textCol.b, 0.07)
                    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                }
                contentItem: Label {
                    text: skipWelcomeButton.text
                    color: welcomeView.mutedCol
                    font.family: welcomeView.fontFam
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
