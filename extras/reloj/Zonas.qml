import QtQuick
import Quickshell.Io
import qs.Commons as Commons
import "ZonasModel.js" as Model

// Bosque: las ciudades y sus horas, con el modelo del reloj mundial de Omarchy (Elsewhen).
Item {
  id: root
  visible: false
  property var settings: ({})
  property bool abierto: false
  property bool hour24: true
  property bool buscando: false
  property var searchZoneIds: []
  signal guardar(var cities)

  readonly property var zones: {
    var z = Model.parseCities(settings ? settings.cities : null, "")
    return z.length > 0 || localZone === "" ? z : [{ label: Model.labelForZoneId(localZone), id: localZone }]
  }
  readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)
  readonly property var words: ({ t: Commons.I18n.t, tn: Commons.I18n.tn, fmt: Commons.I18n.formatNumber,
    am: formatLocale.amText, pm: formatLocale.pmText,
    date: function(p) { return new Date(p.year, p.month, p.day, 12).toLocaleDateString(root.formatLocale, "ddd d MMM") } })

  property var probe: ({})
  property var searchProbe: ({})
  property string localZone: ""
  property string zoneCatalogText: ""
  property double nowMs: Date.now()
  property int localOffset: -(new Date().getTimezoneOffset())
  property bool probeQueued: false
  readonly property var filas: Model.rows(zones, probe, nowMs, localOffset, hour24, words)
  readonly property var zoneOptions: Model.zoneOptions(zoneCatalogText, zones)

  function tick() { nowMs = Date.now(); localOffset = -(new Date().getTimezoneOffset()) }
  function refresh() {
    if (probeProc.running) { probeQueued = true; return }
    probeProc.command = Model.probeCommand(zones.map(function(z) { return z.id }), true)
    probeProc.running = true
  }
  function add(id, label, place) { save(Model.addZone(zones, id, label || "", place)) }
  function removeAt(index) { if (zones.length > 1) save(Model.removeZoneAt(zones, index)) }
  function save(next) { if (next !== zones) root.guardar(Model.serializeCities(next)) }
  function utcLabelFor(id) { return searchProbe[id] === undefined ? "" : Model.utcOffsetLabel(searchProbe[id].offsetMinutes, words) }

  onZonesChanged: Qt.callLater(refresh)
  onAbiertoChanged: if (abierto) { tick(); refresh() }
  onBuscandoChanged: if (buscando && zoneCatalogText === "" && !catalogProc.running) catalogProc.running = true
  onSearchZoneIdsChanged: probeSearch()
  function probeSearch() {
    if (searchZoneIds.length === 0 || searchProc.running) return
    var missing = searchZoneIds.filter(function(id) { return searchProbe[id] === undefined })
    if (missing.length === 0) return
    searchProc.ultima = searchZoneIds.join()
    searchProc.command = Model.probeCommand(missing, false)
    searchProc.running = true
  }

  Process {
    id: probeProc
    stdout: StdioCollector {
      onStreamFinished: {
        root.probe = Object.assign({}, root.probe, Model.parseProbe(text))
        var lz = Model.localZoneFromProbe(text)
        if (lz !== "") root.localZone = lz
        root.tick()
      }
    }
    onRunningChanged: if (!running && root.probeQueued) { root.probeQueued = false; Qt.callLater(root.refresh) }
  }
  Process {
    id: searchProc
    property string ultima: ""
    onRunningChanged: if (!running && ultima !== root.searchZoneIds.join()) Qt.callLater(root.probeSearch)
    stdout: StdioCollector {
      onStreamFinished: {
        root.searchProbe = Object.assign({}, root.searchProbe, Model.parseProbe(text))
      }
    }
  }
  Process {
    id: catalogProc
    command: ["timedatectl", "list-timezones"]
    stdout: StdioCollector { onStreamFinished: root.zoneCatalogText = text }
  }

  // Lugares que no están en la lista de zonas: se buscan al dejar de escribir, de uno en uno
  property var placeCache: ({})
  property string placeWanted: ""
  function requestPlaces(text) {
    var q = Model.placeQuery(text)
    if (q === "" || placeCache[q] !== undefined) return
    placeWanted = q
    placeDebounce.restart()
  }
  function lookupPlaces() {
    var q = placeWanted
    if (q === "" || placeCache[q] !== undefined || placeProc.running) return
    placeProc.query = q
    placeProc.command = ["curl", "-fsS", "--max-time", "8", Model.geocodeUrl(q)]
    placeProc.running = true
  }
  function placesFor(text) { var q = Model.placeQuery(text); return q === "" ? [] : (placeCache[q] || []) }
  function placesPending(text) { var q = Model.placeQuery(text); return q !== "" && placeCache[q] === undefined }
  Timer { id: placeDebounce; interval: 300; onTriggered: root.lookupPlaces() }
  Process {
    id: placeProc
    property string query: ""
    onRunningChanged: if (!running) Qt.callLater(root.lookupPlaces)
    stdout: StdioCollector {
      onStreamFinished: {
        var next = Object.assign({}, root.placeCache)
        next[placeProc.query] = Model.placeOptions(text)
        root.placeCache = next
      }
    }
  }

  Timer { interval: 1000; running: root.abierto; repeat: true; onTriggered: root.tick() }
  Timer { interval: 300000; running: root.abierto; repeat: true; onTriggered: root.refresh() }
}
