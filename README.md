# flx1s-huelle

Hülle für das Linux-Smartphone [Furi Labs FLX1s](https://furilabs.com/) mit zwei Laschen an der Oberkante, damit sich das Telefon an einem Gurt oder Karabiner seitlich an der Hüfte tragen lässt. Die Laschen sitzen an der Oberkante, weil dort keine Aussparungen für Tasten, Schalter, USB oder Kamera liegen. Hängt die Hülle oben, drückt das Gewicht das Telefon in die Hülle hinein statt heraus.

Das Skript `flx1s-oesen.scad` setzt die Laschen mit [OpenSCAD](https://openscad.org/) an eine vorhandene Hülle. Als zweite Form erzeugt es Katzenohren, deren Innenohr die Öse bildet.

## Dateien

`flx1s-oesen.stl` ist die fertige Druckdatei: die FAT-Hülle mit zwei Laschen, 83,5 × 184,5 × 14,4 mm, ein geschlossener Körper aus 313 774 Dreiecken, als binäre STL. Jede Lasche ist 22 mm breit, 5 mm dick, ragt 13 mm über die Oberkante und greift 2,5 mm in die Wand der Hülle. Der Schlitz misst 12 × 4 mm, ringsum bleiben 4,5 mm Material.

`flx1s-oesen.scad` erzeugt die Druckdatei. Alle Maße stehen oben in der Datei und sind dort kommentiert.

`vorlagen/` enthält die beiden STEP-Dateien der Vorlagen und die daraus gewandelten STL-Dateien, die das Skript einliest. Die STEP-Dateien wurden mit [gmsh](https://gmsh.info/) vernetzt, weil OpenSCAD nur geschlossene Netze verarbeitet. Bei der Originalhülle schließt `trimesh.repair.fill_holes` die verbleibenden Löcher.

`vernetzen.py` enthält die Einstellungen, mit denen die FAT-Vorlage vernetzt ist: `Mesh.MeshSizeFromCurvature` 48 (Elemente je Vollkreis einer Rundung), `Mesh.MeshSizeMax` 3 mm, `Mesh.MeshSizeMin` 0,05 mm, Algorithmus 6 (Frontal-Delaunay). Ein erstes, gröberes Netz wich bis zu 0,53 mm von der STEP-Fläche ab, 99 % der Punkte lagen unter 0,22 mm. Das reichte, um an den Rundungen der Druckdatei sichtbare Facetten zu erzeugen, die dem Druckdienst vor dem Druck aufgefallen sind.

## Erzeugen

```
python3 vernetzen.py vorlagen/flx1s-fat-v2.step vorlagen/flx1s-fat-v2.stl
openscad -o flx1s-oesen.stl flx1s-oesen.scad
python3 -c 'import trimesh; trimesh.load("flx1s-oesen.stl").export("flx1s-oesen.stl")'
openscad -D 'grundlage="original"' -o flx1s-oesen-original.stl flx1s-oesen.scad
openscad -D 'form="katze"' -o flx1s-katzenohren.stl flx1s-oesen.scad
```

Getestet mit OpenSCAD 2021.01. OpenSCAD 2021.01 schreibt STL als Text, bei der fein vernetzten Vorlage rund 60 MB. Die dritte Zeile wandelt die Datei mit [trimesh](https://trimesh.org/) in eine binäre STL um, rund 16 MB.

## Druck

Die FAT-Vorlage ist für TPU 95A gedacht, gedruckt mit 15 % Füllung. Das Telefon lässt sich nur in eine flexible Hülle einsetzen, weil Kanten an den Seiten es festhalten. In PETG oder PLA wäre die Hülle zu starr. Die Hülle liegt mit der Rückseite auf dem Druckbett, dann liegen auch die Laschen flach, und der Zug beim Tragen läuft entlang der Schichten. Für die Laschen sind 4 bis 5 Wandlinien sinnvoll. Vor dem ersten Tragen ein Gewicht an beide Laschen hängen, etwa eine volle 1,5-Liter-Flasche, und kräftig daran rucken.

## Herkunft und Lizenz

Grundlage ist [Furilabs FLX1s phone case](https://www.printables.com/model/1658666-furilabs-flx1s-phone-case) von [Flukz](https://www.printables.com/@Flukz_264410) und der Remix [FLX1s/FLX1s+ FAT shock resistance phone case](https://www.printables.com/model/1795804-flx1sflx1s-fat-shock-resistance-phone-case) von [spoonie woonie](https://www.printables.com/@spooniewooni_3170700), der die Seiten um 1 mm verstärkt, die Tastenaussparungen schließt und Halterkanten ergänzt. Beide stehen unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Die Laschen, die Katzenohren und das Skript stehen ebenfalls unter CC BY 4.0, siehe `LICENSE`.
