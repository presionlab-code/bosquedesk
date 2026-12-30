import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// Bosque: hora, clima, calendario y reloj mundial en una sola ventana.
// La lógica del calendario viene del reloj de Omarchy; Clima.qml y Zonas.qml traen los otros datos.
Panel {
  id: root
  moduleName: "omarchy.clock"
  ipcTarget: "omarchy.clock"
  manageIpc: false

  property var anchorItem: null

  // The bar tracks the widget mounted in its slot — BarWidget.qml — not this
  // nested panel. Everything the bar identifies a panel by has to be that
  // widget: the popout coordinator (and with it the open-panel dot under the
  // pill) compares against `slot.activeItem`, and switchPanelFrom looks the
  // slot up the same way.
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  // ---- Today. The wall clock keeps this honest across midnight so the
  //      highlight rolls over without the panel being reopened.
  property date today: new Date()
  readonly property string todayKey: Model.keyForDate(today)

  // The month on screen. Stepping moves this and nothing else: the grid is
  // a read-out, not a picker, so there is no per-day cursor to keep in sync.
  property int viewYear: today.getFullYear()
  property int viewMonth: today.getMonth()
  // A wheel notch steps one month, and a touchpad adds up its smaller deltas
  // until they make a notch's worth.
  property real wheelAccumulator: 0

  // Local noon, so a first of the month with no midnight (Havana, April 2012)
  // still names its own month; UTC would name the previous one west of Greenwich.
  readonly property date viewDate: new Date(viewYear, viewMonth, 1, 12)
  readonly property bool viewingCurrentMonth: viewYear === today.getFullYear() && viewMonth === today.getMonth()

  // Pinned to today, not to the month being browsed — stepping through the
  // calendar does not change how much of the year is gone.
  readonly property real yearDone: Model.yearProgress(today.getFullYear(), today.getMonth(), today.getDate())
  readonly property int yearDonePercent: Model.yearProgressPercent(today.getFullYear(), today.getMonth(), today.getDate())

  // Unset falls through to the locale's own first day, so a fresh install
  // starts out matching the rest of the desktop rather than a hardcoded
  // convention. Clicking the grid's "W" heading writes the choice back to
  // shell.json.
  readonly property int weekStart: Model.normalizedWeekStart(setting("weekStartDay", null), labelLocale.firstDayOfWeek)
  // Names and the default week start follow the Omarchy language rather than
  // the system locale, which only catches up at the next login.
  readonly property var labelLocale: Qt.locale(Commons.I18n.formatLocale)
  // Qt's MMMM is the genitive form ("октября"), right beside a day but not
  // in a month heading, so the title takes the standalone name ("октябрь")
  // and lets each language order it against the year.
  readonly property string monthYearLabel: Commons.I18n.t("clock.monthYear")
    .arg(labelLocale.standaloneMonthName(viewMonth, Locale.LongFormat))
    .arg(viewDate.toLocaleDateString(labelLocale, "yyyy"))
  readonly property string nextWeekStartLabel: labelLocale.dayName(Model.toggledWeekStart(weekStart), Locale.LongFormat)
  readonly property var weekdays: Model.weekdayOrder(weekStart)
  readonly property var weeks: Model.monthGrid(viewYear, viewMonth, weekStart, todayKey)


  // Guarded so the widget renders before the bar is injected (the bar-widget
  // contract instantiates it bare).
  readonly property color contentForeground: bar ? bar.foreground : Commons.Color.foreground
  readonly property string contentFontFamily: bar ? bar.fontFamily : Style.font.family

  readonly property bool bosque: Qt.colorEqual(Commons.Color.accent, "#ff6a45")
  readonly property string letra: bosque ? "Red Hat Display" : contentFontFamily
  readonly property color texto: Commons.Color.popups.text
  readonly property color suave: bosque ? "#d9b5bc" : Util.alpha(texto, 0.78)
  readonly property color apagado: bosque ? "#a07a8c" : Util.alpha(texto, 0.55)
  readonly property color raya: Util.alpha(texto, 0.1)
  // 24 horas si la barra las usa
  readonly property bool hour24: String(setting("format", "HH")).indexOf("H") !== -1
  property date ahora: new Date()

  // Lo que la barra pone junto a la hora
  readonly property string resumenClima: clima.label === "" ? "" : clima.label + " " + clima.reportTempNum + "°"

  Clima {
    id: clima
    settings: root.settings
    campo: panel.loadedContent ? panel.loadedContent.campoLugar : null
    onTerminado: root.soltarTeclado()
  }
  Zonas {
    id: zonas
    settings: root.settings
    abierto: root.opened
    hour24: root.hour24
    onGuardar: function(cities) { root.persistSettings({ cities: cities }) }
  }
  function agregarCiudad(zone, label) { zonas.add(zone, label, null) }
  function quitarCiudad(label) { zonas.removeAt(zonas.zones.findIndex(function(z) { return z.label === label })) }
  function soltarTeclado() { Qt.callLater(function() { if (panel.loadedContent) panel.loadedContent.forceActiveFocus() }) }
  Timer { interval: 1000; running: root.opened; repeat: true; triggeredOnStart: true; onTriggered: root.ahora = new Date() }

  function open() {
    refresh()
    clima.refresh()
    root.controller.show()
  }

  function close() {
    // Dismissing the panel mid-edit would otherwise leave the inputs up,
    // waiting behind a closed popup for the next time it opens.
    if (clima.editingLocation) clima.cancelEditingLocation()
    if (panel.loadedContent) panel.loadedContent.ciudades.stop()
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function refresh() {
    root.today = new Date()
    root.goToToday()
  }

  // The same catch-up for the calendar's own clock, which is how today moves
  // after a sleep that crossed midnight. Its onDateChanged keeps a browsed
  // month, where refresh() would send it back to today.
  function resync() {
    clock.resync()
  }

  function goToToday() {
    root.viewYear = today.getFullYear()
    root.viewMonth = today.getMonth()
  }

  function moveMonth(delta) {
    var next = Model.stepMonth(viewYear, viewMonth, delta)
    root.viewYear = next.year
    root.viewMonth = next.month
  }

  function moveYear(delta) {
    moveMonth(delta * 12)
  }

  // Applied locally first so the panel redraws on the click itself; the
  // shell.json write comes back through the bar as the same value. With no
  // writable entry (the widget is not in the layout) it stays a session-only
  // preference rather than doing nothing. The host widget builds its own
  // entry when the label format is cycled, so it has to be kept in step or
  // it would write this key straight back out from a stale copy.
  function persistSettings(values) {
    var entry = { id: root.moduleName }
    for (var existing in root.settings) if (existing !== "id") entry[existing] = root.settings[existing]
    for (var key in values) entry[key] = values[key]

    root.settings = entry
    if (root.hostWidget && "settings" in root.hostWidget) root.hostWidget.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  function setWeekStart(day) {
    var next = Model.normalizedWeekStart(day, root.weekStart)
    if (next === root.weekStart) return
    persistSettings({ weekStartDay: Model.weekStartSettingName(next) })
  }

  function toggleWeekStart() {
    setWeekStart(Model.toggledWeekStart(root.weekStart))
  }

  // English short day names, matching the rest of the interface.
  function weekdayLabel(weekday) {
    return String(labelLocale.dayName(weekday, Locale.ShortFormat)).toUpperCase()
  }

  WallClock {
    id: clock
    onDateChanged: {
      if (Model.keyForDate(clock.date) === String(root.todayKey)) return
      var followToday = root.viewingCurrentMonth
      root.today = clock.date
      if (followToday) root.goToToday()
    }
  }

  component Letra: Text {
    textFormat: Text.PlainText
    color: root.texto
    font.family: root.letra
    font.pixelSize: Style.space(15)
    font.features: ({ "tnum": 1 })
  }
  component Boton: PanelActionButton {
    foreground: root.suave
    hoverColor: root.texto
    fontFamily: root.contentFontFamily
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: panel.loadedContent
    padding: Style.space(30)
    contentWidth: panel.fittedContentWidth(Style.space(980))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      id: keyCatcher
      property alias campoLugar: campoLugar
      property alias ciudades: ciudades
      implicitHeight: todo.implicitHeight
      anchors.fill: parent
      blocked: clima.editingLocation || ciudades.active
      onMoveRequested: function(dx, dy) {
        if (dx !== 0) root.moveMonth(dx)
        if (dy !== 0) root.moveYear(dy)
      }
      onActivateRequested: root.goToToday()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(t) {
        if (t === "t" || t === "T") root.goToToday()
        else if (t === "w" || t === "W") root.toggleWeekStart()
        else if (t === "+") ciudades.start()
      }

      Flickable {
        id: desliza
        anchors.fill: parent
        contentWidth: width
        contentHeight: todo.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: todo
          width: desliza.width
          spacing: Style.space(22)

          // ---- Hora y clima
          Item {
            width: parent.width
            height: Math.max(hora.height, tiempo.height)

            Column {
              id: hora
              spacing: Style.space(4)
              Letra {
                text: Qt.formatTime(root.ahora, root.hour24 ? "HH:mm" : "h:mm")
                font.pixelSize: Style.space(74)
                font.weight: Font.Medium
                font.letterSpacing: -2
                lineHeight: 0.86
              }
              Letra {
                text: root.ahora.toLocaleDateString(root.labelLocale, "dddd, MMMM d")
                color: root.suave
                font.pixelSize: Style.space(19)
              }
            }

            Row {
              id: tiempo
              visible: !clima.editingLocation && clima.label !== ""
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              spacing: Style.space(28)

              Letra {
                anchors.verticalCenter: parent.verticalCenter
                text: clima.label
                color: "#ffb45c"
                font.family: root.contentFontFamily
                font.pixelSize: Style.space(50)
              }
              Column {
                anchors.verticalCenter: parent.verticalCenter
                Letra {
                  text: (clima.reportTempNum || "—") + "°"
                  font.pixelSize: Style.space(46)
                  font.weight: Font.Medium
                }
                Letra {
                  width: Math.min(implicitWidth, Style.space(160))
                  text: clima.reportLocation || "—"
                  color: lugar.hovered ? root.texto : root.apagado
                  font.pixelSize: Style.space(14)
                  elide: Text.ElideRight
                  HoverHandler { id: lugar; cursorShape: Qt.PointingHandCursor }
                  TapHandler { onTapped: clima.startEditingLocation() }
                }
              }
              Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.space(4)
                Repeater {
                  model: ["Feels like " + clima.reportFeels.replace(/[CF]$/, ""), "Wind " + clima.reportWind, "Humidity " + clima.reportHumidity]
                  Letra { required property string modelData; text: modelData; color: root.suave }
                }
              }
              Rectangle { width: 1; height: Style.space(78); anchors.verticalCenter: parent.verticalCenter; color: root.raya }
              Repeater {
                model: clima.forecastDays
                Column {
                  id: dia
                  required property var modelData
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(6)
                  Letra {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.labelLocale.standaloneDayName(new Date(dia.modelData.date + "T12:00:00").getDay(), Locale.ShortFormat)
                    color: root.apagado
                    font.pixelSize: Style.space(14)
                  }
                  Letra {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: clima.dayIcon(dia.modelData)
                    color: root.suave
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.space(22)
                  }
                  Row {
                    spacing: Style.space(5)
                    Letra { text: clima.bareTempForDay(dia.modelData, "max"); font.weight: Font.DemiBold }
                    Letra { text: clima.bareTempForDay(dia.modelData, "min"); color: root.apagado }
                  }
                }
              }
            }

            // Tocar el lugar lo cambia por este campo
            TextField {
              id: campoLugar
              visible: clima.editingLocation
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              width: Style.space(360)
              enabled: !clima.savingLocation
              placeholderText: Commons.I18n.t("weather.searchCity")
              foreground: root.texto
              font.family: root.letra
              onTextChanged: if (clima.editingLocation && !clima.savingLocation) clima.pedirSugerencias()
              Keys.onPressed: function(event) {
                if (event.key === Qt.Key_Escape) clima.cancelEditingLocation()
                else if (event.key === Qt.Key_Down) { if (clima.suggestionIndex < clima.locationSuggestions.length - 1) clima.suggestionIndex++ }
                else if (event.key === Qt.Key_Up) { if (clima.suggestionIndex > 0) clima.suggestionIndex-- }
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) clima.commitLocation()
                else return
                event.accepted = true
              }
            }
          }

          Rectangle { width: parent.width; height: 1; color: root.raya }

          // ---- Calendario y ciudades
          Row {
            width: parent.width
            spacing: Style.space(44)

            Column {
              id: calendario
              width: (parent.width - parent.spacing) / 2
              spacing: Style.space(8)

              Item {
                width: parent.width
                height: Style.space(32)
                Letra {
                  anchors.verticalCenter: parent.verticalCenter
                  text: root.monthYearLabel
                  font.pixelSize: Style.space(17)
                  font.weight: Font.DemiBold
                  HoverHandler { cursorShape: root.viewingCurrentMonth ? Qt.ArrowCursor : Qt.PointingHandCursor }
                  TapHandler { onTapped: root.goToToday() }
                }
                Row {
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  Boton { iconText: "‹"; onClicked: root.moveMonth(-1) }
                  Boton { iconText: "›"; onClicked: root.moveMonth(1) }
                }
              }

              Row {
                Repeater {
                  model: root.weekdays
                  Letra {
                    required property var modelData
                    width: calendario.width / 7
                    horizontalAlignment: Text.AlignHCenter
                    text: root.labelLocale.standaloneDayName(modelData, Locale.NarrowFormat)
                    color: root.apagado
                    font.pixelSize: Style.space(13)
                  }
                }
              }

              Column {
                id: cuadricula
                Repeater {
                  model: root.weeks
                  Row {
                    id: semana
                    required property var modelData
                    Repeater {
                      model: semana.modelData.days
                      Item {
                        id: celda
                        required property var modelData
                        width: calendario.width / 7
                        height: Style.space(44)
                        Rectangle {
                          visible: celda.modelData.today
                          anchors.centerIn: parent
                          width: Style.space(38); height: width; radius: width / 2
                          color: Commons.Color.accent
                        }
                        Letra {
                          anchors.centerIn: parent
                          text: Commons.I18n.formatNumber(celda.modelData.day)
                          color: celda.modelData.today ? Commons.Color.popups.background : root.texto
                          opacity: celda.modelData.inMonth || celda.modelData.today ? 1 : 0.32
                          font.pixelSize: Style.space(16)
                          font.weight: celda.modelData.today ? Font.Bold : Font.Normal
                        }
                      }
                    }
                  }
                }
                WheelHandler {
                  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                  onWheel: function(event) {
                    root.wheelAccumulator += event.angleDelta.y
                    while (Math.abs(root.wheelAccumulator) >= 120) {
                      root.moveMonth(root.wheelAccumulator > 0 ? -1 : 1)
                      root.wheelAccumulator -= root.wheelAccumulator > 0 ? 120 : -120
                    }
                  }
                }
              }
            }

            Column {
              width: calendario.width
              spacing: Style.space(8)

              Item {
                width: parent.width
                height: Style.space(32)
                Letra {
                  anchors.verticalCenter: parent.verticalCenter
                  text: "World clock"
                  font.pixelSize: Style.space(17)
                  font.weight: Font.DemiBold
                }
                Boton {
                  visible: !ciudades.active
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  iconText: "+"
                  tooltipText: "Add a city"
                  onClicked: ciudades.start()
                }
              }

              CitySearch {
                id: ciudades
                visible: active
                width: parent.width
                showButton: false
                limit: 4
                placeLimit: 3
                options: zonas.zoneOptions
                existing: zonas.zones
                placesFor: function(text) { return zonas.placesFor(text) }
                placesPending: function(text) { return zonas.placesPending(text) }
                loading: zonas.zoneCatalogText === ""
                offsetLabel: function(id) { return zonas.utcLabelFor(id) }
                foreground: root.texto
                dim: root.suave
                fainter: root.apagado
                fontFamily: root.letra
                fontSize: Style.space(15)
                onActiveChanged: zonas.buscando = active
                onQueryChanged: zonas.requestPlaces(query)
                onMatchesChanged: zonas.searchZoneIds = matches.map(function(m) { return m.value })
                onPicked: function(label, id, place) { listaCiudades.alFinal = true; zonas.add(id, label, place) }
                onDismissed: root.soltarTeclado()
              }

              // Tan alta como el calendario; si hay más ciudades, se desliza
              Flickable {
                id: listaCiudades
                // Al añadir una ciudad se baja hasta ella, que entra al final
                property bool alFinal: false
                onContentHeightChanged: {
                  if (alFinal && contentHeight > height) contentY = contentHeight - height
                  alFinal = false
                }
                visible: !ciudades.active
                width: parent.width
                height: cuadricula.height + Style.space(24)
                contentHeight: lista.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height

                Column {
                  id: lista
                  width: parent.width
                  Repeater {
                    model: zonas.filas
                    Item {
                      id: fila
                      required property var modelData
                      required property int index
                      width: lista.width
                      height: Style.space(56)

                      HoverHandler { id: encima }
                      Rectangle { visible: fila.index > 0; width: parent.width; height: 1; color: root.raya }
                      Letra {
                        id: nombre
                        anchors { left: parent.left; right: horaCiudad.left; rightMargin: Style.space(40); top: parent.top; topMargin: Style.space(8) }
                        text: fila.modelData.label
                        elide: Text.ElideRight
                        font.pixelSize: Style.space(17)
                        font.weight: Font.DemiBold
                      }
                      Letra {
                        anchors { left: parent.left; top: nombre.bottom }
                        text: fila.modelData.ready ? fila.modelData.dayLabel || "Today" : "…"
                        color: root.apagado
                        font.pixelSize: Style.space(13)
                      }
                      Letra {
                        id: horaCiudad
                        anchors { right: parent.right; baseline: nombre.baseline }
                        text: fila.modelData.ready ? fila.modelData.time + (fila.modelData.meridiem ? " " + fila.modelData.meridiem : "") : ""
                        font.pixelSize: Style.space(21)
                        font.weight: Font.Medium
                      }
                      Letra {
                        anchors { right: parent.right; top: nombre.bottom }
                        text: fila.modelData.ready ? fila.modelData.relative || (fila.modelData.id === zonas.localZone ? "Here" : "") : ""
                        color: root.apagado
                        font.pixelSize: Style.space(13)
                      }
                      Boton {
                        visible: encima.hovered && zonas.zones.length > 1
                        anchors { right: horaCiudad.left; rightMargin: Style.space(8); verticalCenter: horaCiudad.verticalCenter }
                        iconText: "✕"
                        fontSize: Style.font.bodySmall
                        tooltipText: "Remove"
                        onClicked: zonas.removeAt(fila.index)
                      }
                    }
                  }
                }
              }
            }
          }
        }

        // Sugerencias al cambiar el lugar del clima
        Rectangle {
          visible: clima.editingLocation && clima.locationSuggestions.length > 0
          x: todo.width - width
          y: hora.height / 2 + Style.space(26)
          width: Style.space(360)
          height: sugerencias.height + Style.space(12)
          radius: Style.cornerRadius
          color: Commons.Color.popups.background
          border { width: 1; color: Util.alpha(root.texto, 0.2) }
          Column {
            id: sugerencias
            x: Style.space(6); y: x
            width: parent.width - x * 2
            Repeater {
              model: clima.locationSuggestions
              Rectangle {
                id: sugerencia
                required property var modelData
                required property int index
                width: sugerencias.width
                height: Style.space(48)
                radius: Style.cornerRadius
                color: index === clima.suggestionIndex ? root.raya : "transparent"
                Letra { x: Style.space(12); y: Style.space(5); width: parent.width - x * 2; elide: Text.ElideRight; text: sugerencia.modelData.name }
                Letra { x: Style.space(12); y: Style.space(26); width: parent.width - x * 2; elide: Text.ElideRight; text: sugerencia.modelData.description || ""; color: root.apagado; font.pixelSize: Style.space(12) }
                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPositionChanged: clima.suggestionIndex = sugerencia.index
                  onClicked: clima.pickSuggestion(sugerencia.modelData)
                }
              }
            }
          }
        }
      }
    }
  }
}
