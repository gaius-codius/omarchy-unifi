// REQ-B14's expanded detail: label on the left, value on the right.
//
// Shared by both pages because both details are the same shape — an array of
// `{ key, label, value, copy }` decided in `ViewModel.js`. It is deliberately
// NOT given the port and radio tables: a client has no ports, and padding the
// client detail with empty `ports`/`radios` so one component could render both
// would be inventing fields to make a delegate shorter. The Devices page owns
// those tables, which is where the difference actually is.
//
// Every `value` is already a string when it arrives (BIZ-003 / AC-B10: `null`
// renders as "unknown", never as 0), so nothing here decides anything —
// REQ-014. That includes which rows can be copied: `copy` is non-empty exactly
// when there is a real value behind the rendered one, so this file never has to
// know that "unknown" is a placeholder and not an address.
import QtQuick
import qs.Commons as Commons

Column {
  id: root

  property var rows: []
  property color foreground: Commons.Color.foreground
  property string fontFamily: Commons.Style.font.family
  property var emphasis: null
  // The key of the row most recently copied, or "". Owned by the panel, which
  // also clears it — this component is rebuilt on every poll and could not hold
  // the state across one.
  property string copiedKey: ""

  readonly property color _secondary: emphasis ? emphasis.secondary : foreground
  readonly property color _tertiary: emphasis ? emphasis.tertiary : foreground
  // The label column. `PortTable` aligns its "Ports" and "Radios" labels to the
  // same edge, so the whole expanded row reads as one two-column table.
  readonly property real labelWidth: Math.round(width * 0.22)

  signal copyRequested(string key, string text)
  // A row with a `target` opens something instead of copying: a device's
  // "Clients" row opens the Clients page filtered to that device.
  signal openRequested(string key, string target)

  spacing: Commons.Style.spacing.xs

  Repeater {
    model: root.rows
    delegate: Item {
      id: detailRow
      required property var modelData
      width: root.width
      implicitHeight: Math.max(detailLabel.implicitHeight, detailValue.implicitHeight)

      readonly property bool copyable: modelData.copy !== ""
      // `undefined`-guarded: Details' rows (Panel.qml) are built by `metaRows`,
      // which does not set `target`.
      readonly property bool linked: modelData.target !== undefined && modelData.target !== ""
      readonly property bool clickable: copyable || linked
      readonly property bool copied: root.copiedKey === modelData.key

      // The hover tint is the only resting affordance. A copyable value should
      // not shout about it — most of these rows are read, not clicked — but it
      // has to answer the pointer, or the feature is invisible.
      Rectangle {
        anchors.fill: parent
        anchors.leftMargin: -Commons.Style.spacing.xs
        anchors.rightMargin: -Commons.Style.spacing.xs
        radius: Commons.Style.cornerRadius
        color: Commons.Style.controlFill(false, true, root.foreground, root.foreground)
        visible: detailRow.clickable && copyArea.containsMouse
      }

      Text {
        id: detailLabel
        anchors.left: parent.left
        width: root.labelWidth
        text: modelData.label
        color: root._tertiary
        font.family: root.fontFamily
        font.pixelSize: Commons.Style.font.caption
        textFormat: Text.PlainText
        elide: Text.ElideRight
      }
      readonly property bool hasBar: typeof modelData.fraction === "number"

      Text {
        id: detailValue
        anchors.left: detailLabel.right
        // A barred row gives the figure a fixed slot ("100%" at most) so the
        // bars all start at one x; every other row lets the value run.
        anchors.right: detailRow.hasBar ? undefined
          : detailRow.linked ? openMark.left : copiedMark.left
        width: detailRow.hasBar ? barSlot.width : undefined
        anchors.rightMargin: copiedMark.visible || openMark.visible ? Commons.Style.spacing.xs : 0
        text: modelData.value
        color: root._secondary
        font.family: root.fontFamily
        font.pixelSize: Commons.Style.font.caption
        textFormat: Text.PlainText
        elide: Text.ElideRight
      }

      // Sizes the figure's slot in the font itself, so it scales with it.
      TextMetrics {
        id: barSlot
        font.family: root.fontFamily
        font.pixelSize: Commons.Style.font.caption
        text: "100.0%"
      }

      // The bar: a 2 px track at the ground's wash with the fraction drawn in
      // tertiary over it. Quiet on purpose — the digits are the reading, and
      // the bar is the glance.
      Rectangle {
        visible: detailRow.hasBar
        anchors.left: detailValue.right
        anchors.leftMargin: Commons.Style.spacing.lg
        anchors.right: parent.right
        anchors.verticalCenter: detailValue.verticalCenter
        height: 2
        color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.1)

        Rectangle {
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          width: detailRow.hasBar ? Math.round(parent.width * modelData.fraction) : 0
          color: root._tertiary
        }
      }

      // The confirmation. Copying is otherwise completely silent — the value
      // looks identical before and after — so without this there is no way to
      // tell a successful copy from a click that missed.
      //
      // No Timer. The panel clears it on the next thing the user does: another
      // copy, a page change, collapsing the row, closing the panel. A message
      // that waits for the next action instead of a deadline cannot disappear
      // while it is being read.
      Text {
        id: copiedMark
        anchors.right: parent.right
        anchors.baseline: detailValue.baseline
        visible: detailRow.copied
        width: visible ? implicitWidth : 0
        text: "Copied"
        color: root._tertiary
        font.family: root.fontFamily
        font.pixelSize: Commons.Style.font.caption
        textFormat: Text.PlainText
      }

      // The resting mark of a row that goes somewhere. Unlike a copy, opening
      // is not something a reader would guess a label/value row does, so it is
      // shown before the pointer arrives rather than only on hover.
      Text {
        id: openMark
        anchors.right: parent.right
        anchors.baseline: detailValue.baseline
        // No `width: visible ? implicitWidth : 0` as on `copiedMark`: the value
        // anchors to this mark only when it is visible, and on an always-shown
        // Text that binding is reported as a loop.
        visible: detailRow.linked
        text: "Show \u203a"
        color: copyArea.containsMouse ? root.foreground : root._tertiary
        font.family: root.fontFamily
        font.pixelSize: Commons.Style.font.caption
        textFormat: Text.PlainText
      }

      MouseArea {
        id: copyArea
        anchors.fill: parent
        enabled: detailRow.clickable
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        // The RAW value — `modelData.copy`, not `modelData.value`. The two
        // differ wherever the rendering added anything, and what should land on
        // the clipboard is what the reader would otherwise have typed.
        onClicked: {
          if (detailRow.linked) root.openRequested(modelData.key, modelData.target)
          else root.copyRequested(modelData.key, modelData.copy)
        }
      }
    }
  }
}
