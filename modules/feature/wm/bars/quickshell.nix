{...}: {
  flake.nixosModules.citadel-feature-wm-bars-quickshell = {
    config,
    lib,
    pkgs,
    ...
  }: let
    users = config.citadel.users;
    enabled = lib.filterAttrs (_: u: u.wm.bars.quickshell.enable) users;

    netScript = pkgs.writeShellScript "bar-net" ''
      ip=${pkgs.iproute2}/bin/ip
      set -- $($ip route show default | head -n1)
      gw=$3 dev=$5
      addr=$([ -n "$dev" ] && $ip -4 -o addr show dev "$dev" | ${pkgs.gawk}/bin/awk '{print $4; exit}')
      wifi=$(${pkgs.networkmanager}/bin/nmcli -t -f active,signal,ssid dev wifi 2>/dev/null | ${pkgs.gnugrep}/bin/grep '^yes:' | head -n1)
      printf '%s\n%s\n%s\n%s\n' "$dev" "$addr" "$gw" "$wifi"
    '';
  in {
    config = {
      services.upower.enable = lib.mkIf (enabled != {}) true;

      home-manager.users =
        lib.mapAttrs (_: userCfg:
          lib.mkIf userCfg.wm.bars.quickshell.enable (
            {config, ...}: let
              c = config.lib.stylix.colors.withHashtag;

              shell = pkgs.writeTextDir "shell.qml" ''
                import QtQuick
                import QtQuick.Layouts
                import QtQuick.Controls
                import Quickshell
                import Quickshell.Io
                import Quickshell.Wayland
                import Quickshell.WindowManager
                import Quickshell.Widgets
                import Quickshell.Services.Pipewire
                import Quickshell.Services.UPower
                import Quickshell.Services.Mpris
                import Quickshell.Services.SystemTray

                Scope {
                  id: root
                  readonly property bool sway: !!Quickshell.env("SWAYSOCK")
                  property int cpu: 0
                  property var last: [0, 0]
                  property string mem: ""
                  property var net: ["", "", "", ""]
                  property int failed: 0
                  property string failedList: ""
                  property int games: 0
                  property string mode: "default"
                  readonly property var sink: Pipewire.defaultAudioSink
                  readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
                  readonly property var bat: UPower.displayDevice

                  function capturing(cls, skip) {
                    return Pipewire.nodes.values.filter(n => n.properties["media.class"] === cls
                      && n.properties["stream.capture.sink"] !== "true" && n.name !== skip)
                      .map(n => n.properties["application.name"] || n.name)
                  }

                  PwObjectTracker { objects: Pipewire.nodes.values }
                  SystemClock { id: clock; precision: SystemClock.Minutes }

                  FileView {
                    id: stat; path: "/proc/stat"
                    onLoaded: {
                      const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
                      const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4]
                      const dt = total - root.last[0]
                      if (dt > 0) root.cpu = Math.round(100 * (1 - (idle - root.last[1]) / dt))
                      root.last = [total, idle]
                    }
                  }
                  FileView {
                    id: meminfo; path: "/proc/meminfo"
                    onLoaded: {
                      const get = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))[1]) / 1048576
                      const t = get("MemTotal")
                      root.mem = (t - get("MemAvailable")).toFixed(1) + "G/" + t.toFixed(1) + "G"
                    }
                  }
                  Process {
                    id: netProc; command: ["${netScript}"]
                    stdout: StdioCollector { onStreamFinished: root.net = text.split("\n") }
                  }
                  Process {
                    id: units
                    command: ["${pkgs.systemd}/bin/systemctl", "list-units", "--failed", "--plain", "--no-legend"]
                    stdout: StdioCollector {
                      onStreamFinished: {
                        const l = text.trim().split("\n").filter(s => s)
                        root.failed = l.length
                        root.failedList = l.map(s => s.split(/\s+/)[0]).join("\n")
                      }
                    }
                  }
                  Process {
                    id: gamemode
                    command: ["${pkgs.systemd}/bin/busctl", "--user", "--auto-start=no", "get-property",
                      "com.feralinteractive.GameMode", "/com/feralinteractive/GameMode",
                      "com.feralinteractive.GameMode", "ClientCount"]
                    stdout: StdioCollector { onStreamFinished: root.games = Number(text.split(" ")[1] || 0) }
                  }
                  Process {
                    running: root.sway
                    command: ["${pkgs.sway}/bin/swaymsg", "-m", "-r", "-t", "subscribe", "[\"mode\"]"]
                    stdout: SplitParser {
                      splitMarker: "\n"
                      onRead: line => { try { root.mode = JSON.parse(line).change } catch (e) {} }
                    }
                  }
                  Timer {
                    interval: 5000; running: true; repeat: true; triggeredOnStart: true
                    onTriggered: {
                      stat.reload(); meminfo.reload()
                      netProc.running = true; units.running = true; gamemode.running = true
                    }
                  }

                  component Mod: Rectangle {
                    id: mod
                    property alias text: label.text
                    property string tip: ""
                    property color accent: "transparent"
                    property real maxWidth: 400
                    signal clicked(int button)
                    signal wheel(int delta)
                    visible: text !== ""
                    color: accent
                    implicitHeight: 20
                    implicitWidth: Math.min(label.implicitWidth, maxWidth) + 12
                    Text {
                      id: label
                      anchors.centerIn: parent
                      width: mod.width - 12
                      elide: Text.ElideRight
                      horizontalAlignment: Text.AlignHCenter
                      textFormat: Text.PlainText
                      font.family: "monospace"; font.pixelSize: 13
                      color: mod.accent.a > 0 ? "${c.base00}" : "${c.base05}"
                    }
                    MouseArea {
                      id: mouse
                      anchors.fill: parent; hoverEnabled: true
                      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                      onClicked: e => mod.clicked(e.button)
                      onWheel: e => mod.wheel(e.angleDelta.y > 0 ? 1 : -1)
                    }
                    PopupWindow {
                      anchor.item: mod
                      anchor.edges: Edges.Top
                      anchor.gravity: Edges.Top
                      visible: mouse.containsMouse && mod.tip !== ""
                      implicitWidth: tipText.implicitWidth + 12
                      implicitHeight: tipText.implicitHeight + 8
                      color: "${c.base01}"
                      Text {
                        id: tipText
                        anchors.centerIn: parent
                        text: mod.tip
                        textFormat: Text.PlainText
                        color: "${c.base05}"; font.family: "monospace"; font.pixelSize: 13
                      }
                    }
                  }

                  Variants {
                    model: Quickshell.screens
                    PanelWindow {
                      id: bar
                      required property var modelData
                      screen: modelData
                      anchors { bottom: true; left: true; right: true }
                      implicitHeight: 20
                      color: "${c.base00}"

                      RowLayout {
                        anchors.left: parent.left
                        spacing: 0
                        Repeater {
                          model: (root.sway ? WindowManager.windowsets : WindowManager.screenProjection(bar.screen).windowsets)
                            .filter(w => w.shouldDisplay)
                            .sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true }))
                          Mod {
                            required property var modelData
                            text: modelData.name
                            accent: modelData.urgent ? "${c.base08}" : modelData.active ? "${c.base0D}" : "transparent"
                            onClicked: modelData.activate()
                          }
                        }
                        Mod { text: root.mode === "default" ? "" : root.mode; accent: "${c.base09}" }
                      }

                      RowLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        Mod { text: root.games > 0 ? "🎮" : ""; tip: "Games running: " + root.games }
                        Mod {
                          text: ToplevelManager.activeToplevel?.title ?? ""
                          maxWidth: bar.width / 4
                          tip: ToplevelManager.activeToplevel?.appId ?? ""
                          onClicked: b => { if (b === Qt.MiddleButton) ToplevelManager.activeToplevel?.close() }
                        }
                        Mod { text: root.failed > 0 ? "✗ " + root.failed : ""; accent: "${c.base08}"; tip: root.failedList }
                      }

                      RowLayout {
                        anchors.right: parent.right
                        spacing: 0

                        Mod {
                          accent: "${c.base0E}"
                          maxWidth: 220
                          text: root.player ? (root.player.isPlaying ? "▶ " : "⏸ ") + root.player.trackArtist + " - " + root.player.trackTitle : ""
                          tip: root.player ? root.player.identity + "\n" + root.player.trackArtist : ""
                          onClicked: root.player.togglePlaying()
                          onWheel: d => d > 0 ? root.player.next() : root.player.previous()
                        }
                        Mod {
                          readonly property var mic: root.capturing("Stream/Input/Audio", "cava")
                          readonly property var screen: root.capturing("Stream/Input/Video", "obs")
                          readonly property var out: root.capturing("Stream/Output/Audio", "")
                          accent: "${c.base09}"
                          text: (screen.length ? "🖵" : "") + (out.length ? "🔊" : "") + (mic.length ? "🎤" : "")
                          tip: [].concat(screen.map(n => "Screen: " + n), out.map(n => "Playing: " + n), mic.map(n => "Mic: " + n)).join("\n")
                        }
                        Mod {
                          accent: "${c.base0D}"
                          text: !root.sink?.audio ? "" : root.sink.audio.muted ? "muted" : Math.round(root.sink.audio.volume * 100) + "%"
                          tip: root.sink?.description ?? ""
                          onClicked: b => {
                            if (b === Qt.LeftButton) Quickshell.execDetached(["helvum"])
                            else root.sink.audio.muted = !root.sink.audio.muted
                          }
                          onWheel: d => root.sink.audio.volume = Math.max(0, Math.min(1.5, root.sink.audio.volume + d * 0.01))
                        }
                        Mod {
                          readonly property var wifi: root.net[3].split(":")
                          accent: "${c.base0C}"
                          text: !root.net[0] ? "" : wifi.length > 2 ? wifi.slice(2).join(":") + " (" + wifi[1] + "%)" : root.net[1]
                          tip: root.net[0] + " " + root.net[1] + " via " + root.net[2]
                        }
                        Mod { accent: "${c.base0B}"; text: root.cpu + "% cpu" }
                        Mod { accent: "${c.base0A}"; text: root.mem }
                        Mod {
                          readonly property int pct: Math.round(root.bat.percentage * 100)
                          accent: pct <= 15 && UPower.onBattery ? "${c.base08}" : "${c.base0B}"
                          text: root.bat.isLaptopBattery ? pct + "%" + (UPower.onBattery ? "" : " ⚡") : ""
                        }
                        Mod {
                          id: clockMod
                          property bool alt: false
                          accent: "${c.base07}"
                          text: Qt.formatDateTime(clock.date, alt ? "dddd, MMMM dd, yyyy (HH:mm:ss)" : "HH:mm:ss")
                          onClicked: b => {
                            if (b === Qt.RightButton) alt = !alt
                            else { grid.shift = 0; calendar.visible = !calendar.visible }
                          }
                        }
                        Repeater {
                          model: SystemTray.items
                          MouseArea {
                            id: trayItem
                            required property var modelData
                            implicitWidth: 20; implicitHeight: 20
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: e => {
                              if (e.button === Qt.LeftButton && !modelData.onlyMenu) modelData.activate()
                              else if (modelData.hasMenu) {
                                const p = trayItem.mapToItem(null, 0, 0)
                                modelData.display(bar, p.x, p.y)
                              }
                            }
                            IconImage { anchors.centerIn: parent; implicitSize: 16; source: trayItem.modelData.icon }
                          }
                        }
                      }

                      PopupWindow {
                        id: calendar
                        anchor.item: clockMod
                        anchor.edges: Edges.Top
                        anchor.gravity: Edges.Top
                        implicitWidth: 260; implicitHeight: 220
                        color: "${c.base01}"
                        ColumnLayout {
                          id: grid
                          property int shift: 0
                          readonly property date month: new Date(clock.date.getFullYear(), clock.date.getMonth() + shift, 1)
                          anchors.fill: parent; anchors.margins: 8
                          Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Qt.formatDate(grid.month, "MMMM yyyy")
                            color: "${c.base05}"
                          }
                          MonthGrid {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            month: grid.month.getMonth()
                            year: grid.month.getFullYear()
                            delegate: Text {
                              required property var model
                              text: model.day
                              horizontalAlignment: Text.AlignHCenter
                              color: model.today ? "${c.base08}" : model.month === grid.month.getMonth() ? "${c.base05}" : "${c.base03}"
                            }
                          }
                        }
                        MouseArea {
                          anchors.fill: parent
                          onWheel: e => grid.shift += e.angleDelta.y > 0 ? -1 : 1
                          onClicked: calendar.visible = false
                        }
                      }
                    }
                  }
                }
              '';
            in {
              programs.quickshell = {
                enable = true;
                configs.citadel = "${shell}";
                activeConfig = "citadel";
                systemd.enable = true;
              };
            }
          ))
        users;
    };
  };
}
