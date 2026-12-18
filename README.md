# flx1s-huelle

Hülle für das Linux-Smartphone [Furi Labs FLX1s](https://furilabs.com/) mit zwei Laschen in den unteren Ecken, damit sich das Telefon an einem Band seitlich am Körper tragen lässt. Die Laschen sitzen in den Rundungen der Unterkante und zeigen diagonal nach außen. Das Telefon hängt damit kopfüber und liegt nach dem Hochnehmen richtig herum in der Hand. Unterkante und Längsseiten bleiben frei, so bleiben USB-Buchse, Mikrofon und Lautsprecher zugänglich, und das Telefon passt weiter in ein Dock, dessen Halterung an der Rundung endet. Hängend ruht das Telefon auf der Oberkante der Hülle, und dort liegen keine Aussparungen.

Das Skript `flx1s-oesen.scad` setzt die Laschen mit [OpenSCAD](https://openscad.org/) an eine vorhandene Hülle. Mit `seite = "oben"` setzt es die Laschen wie in der ersten Fassung an die Oberkante, dort gibt es als zweite Form auch Katzenohren, deren Innenohr die Öse bildet.

## Dateien

`flx1s-oesen.stl` ist die Druckdatei: die FAT-Hülle mit zwei Ecklaschen, 92,4 × 176,0 × 14,4 mm, ein geschlossener Körper aus 313 826 Dreiecken, als binäre STL. Jede Lasche sitzt mittig in einer Rundung mit 13 mm Außenradius, steht im Winkel von 45 Grad ab und ragt 9 mm über die Rundung hinaus. Sie ist am Fuß 15 mm und am runden Ende 13 mm breit, 5 mm dick und greift 2,5 mm in die Wand der Hülle. Der Schlitz misst 6 × 4 mm und liegt quer zur Diagonalen, ringsum bleiben 3,5 mm Material. Mit höchstens 15 mm Fußbreite bleibt die Lasche innerhalb der Rundung und ragt nicht neben die geraden Kanten.

`flx1s-oesen.scad` erzeugt die Druckdatei. Alle Maße stehen oben in der Datei und sind dort kommentiert, ebenso die an den Vorlagen gemessene Außenkontur.

`binaer.py` wandelt eine STL im Textformat in eine binäre STL um und braucht dafür nur Python.

`vorlagen/` enthält die beiden STEP-Dateien der Vorlagen und die daraus gewandelten STL-Dateien, die das Skript einliest. Die STEP-Dateien wurden mit [gmsh](https://gmsh.info/) vernetzt, weil OpenSCAD nur geschlossene Netze verarbeitet. Bei der Originalhülle schließt `trimesh.repair.fill_holes` die verbleibenden Löcher.

`vernetzen.py` enthält die Einstellungen, mit denen die FAT-Vorlage vernetzt ist: `Mesh.MeshSizeFromCurvature` 48 (Elemente je Vollkreis einer Rundung), `Mesh.MeshSizeMax` 3 mm, `Mesh.MeshSizeMin` 0,05 mm, Algorithmus 6 (Frontal-Delaunay). Ein erstes, gröberes Netz wich bis zu 0,53 mm von der STEP-Fläche ab, 99 % der Punkte lagen unter 0,22 mm. Das reichte, um an den Rundungen der Druckdatei sichtbare Facetten zu erzeugen, die dem Druckdienst vor dem Druck aufgefallen sind.

## Erzeugen

```
python3 vernetzen.py vorlagen/flx1s-fat-v2.step vorlagen/flx1s-fat-v2.stl
openscad -o flx1s-oesen.stl flx1s-oesen.scad
python3 binaer.py flx1s-oesen.stl flx1s-oesen.stl
openscad -D 'grundlage="original"' -o flx1s-oesen-original.stl flx1s-oesen.scad
openscad -D 'seite="oben"' -o flx1s-oesen-oben.stl flx1s-oesen.scad
openscad -D 'seite="oben"' -D 'form="katze"' -o flx1s-katzenohren.stl flx1s-oesen.scad
```

Getestet mit OpenSCAD 2021.01. Die zweite Zeile braucht auf einem aktuellen Rechner rund sechs Minuten. OpenSCAD 2021.01 schreibt STL als Text, bei der fein vernetzten Vorlage rund 60 MB, die dritte Zeile macht daraus eine binäre STL von rund 16 MB.

Die erste, gedruckte Fassung mit größeren Laschen an der Oberkante liegt im Commit 308d9a6.

## Druck

Die FAT-Vorlage ist für TPU 95A gedacht, gedruckt mit 15 % Füllung. Das Telefon lässt sich nur in eine flexible Hülle einsetzen, weil Kanten an den Seiten es festhalten. In PETG oder PLA wäre die Hülle zu starr. Die Hülle liegt mit der Rückseite auf dem Druckbett, dann liegen auch die Laschen flach, und der Zug beim Tragen läuft entlang der Schichten. Für die Laschen sind 4 bis 5 Wandlinien sinnvoll. Die erste Fassung wurde in TPU 95A HF mit 70 % Füllung gedruckt. Vor dem ersten Tragen ein Gewicht an beide Laschen hängen, etwa eine volle 1,5-Liter-Flasche, und kräftig daran rucken.

## Herkunft und Lizenz

Grundlage ist [Furilabs FLX1s phone case](https://www.printables.com/model/1658666-furilabs-flx1s-phone-case) von [Flukz](https://www.printables.com/@Flukz_264410) und der Remix [FLX1s/FLX1s+ FAT shock resistance phone case](https://www.printables.com/model/1795804-flx1sflx1s-fat-shock-resistance-phone-case) von [spoonie woonie](https://www.printables.com/@spooniewooni_3170700), der die Seiten um 1 mm verstärkt, die Tastenaussparungen schließt und Halterkanten ergänzt. Beide stehen unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Die Laschen, die Katzenohren, das Skript und `binaer.py` stehen ebenfalls unter CC BY 4.0, siehe `LICENSE`.
