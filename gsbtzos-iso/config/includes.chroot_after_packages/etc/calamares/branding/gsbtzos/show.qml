/* gsbtzos 1.0 Calamares slideshow warning.
 * Based on Debian's show.qml (GPL-2.0-or-later).
 */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    Timer {
        interval: 20000
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Image {
            id: background1
            source: "slide1.png"
            width: 467; height: 280
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Rectangle {
            width: 467; height: 280
            anchors.centerIn: background1
            color: "#dd550000"
            radius: 10
            Text {
                anchors.fill: parent
                anchors.margins: 14
                text: "НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО —\nОНО СЛОМАЕТ ВАМ КОМПУТЕР.\n\nDO NOT INSTALL THIS SHIT —\nIT WILL BREAK YOUR COMPUTER.\n\nНо если хотите — выберите хотя бы, куда ставить.\nIf you still want to — at least choose where to put it."
                color: "#ffffff"
                font.pixelSize: 16
                font.bold: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
