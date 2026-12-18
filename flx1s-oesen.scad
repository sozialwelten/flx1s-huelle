// Ösen für eine FLX1s-Hülle: zwei Laschen zum Einhängen von Karabinern,
// Haken, Ringen oder Gurtband. Standard sind Laschen in den beiden unteren
// Ecken, diagonal nach außen. Dann hängt das Telefon kopfüber und liegt nach
// dem Hochnehmen richtig herum in der Hand. Unterkante und Längsseiten
// bleiben frei, etwa für ein Dock.
//
// Grundlage: „Furilabs FLX1s phone case“ von Flukz (CC BY 4.0),
// https://www.printables.com/model/1658666-furilabs-flx1s-phone-case
// oder der Remix „FLX1s/FLX1s+ FAT shock resistance phone case“,
// https://www.printables.com/model/1795804-flx1sflx1s-fat-shock-resistance-phone-case
//
// Erzeugen:  openscad -o flx1s-oesen.stl flx1s-oesen.scad
// Andere Grundlage: openscad -D 'grundlage="original"' -o flx1s-oesen-original.stl flx1s-oesen.scad
// Laschen an der Oberkante (erste Fassung): openscad -D 'seite="oben"' -o flx1s-oesen-oben.stl flx1s-oesen.scad
// Katzenohren an der Oberkante: openscad -D 'seite="oben"' -D 'form="katze"' -o flx1s-katzenohren.stl flx1s-oesen.scad
//
// Koordinaten wie in den STEP-Dateien, in mm: x Breite, y Länge (0 unten an der
// USB-Buchse), z Dicke (Außenseite der Rückwand bei z = -3,35, das Telefon liegt ab z = 0).

grundlage = "fat";            // "fat" oder "original"
seite     = "ecken";          // "ecken" (unten in den Rundungen) oder "oben"
form      = "lasche";         // "lasche" oder "katze" (Katzenohren nur bei seite = "oben")

// Lage der beiden Laschen oder Ohren an der Oberkante (Mitte, in x), nur bei seite = "oben"
lasche_x = [23, 53.5];

// Form der Lasche; dicke und einbindung gelten auch für die Ohren
ueberstand   = 9;    // so weit ragt die Lasche über die Kante der Hülle hinaus
breite       = 13;   // Breite am runden Ende
breite_fuss  = 15;   // Breite am Übergang zur Hülle; in den Ecken höchstens etwa 15, sonst ragt der Fuß über die Rundung
dicke        = 5;    // Dicke ab der Außenseite der Rückwand
einbindung   = 2.5;  // so tief greift die Lasche in die Wand der Hülle ein

// Form der Katzenohren
ohr_breite   = 26;   // Breite am Ansatz an der Hülle
ohr_hoehe    = 20;   // so weit ragt die Ohrspitze über die Oberkante hinaus
ohr_neigung  = 4;    // so weit kippt die Spitze nach außen, 0 steht gerade
ohr_spitze   = 4;    // Radius der abgerundeten Spitze
ohr_wand     = 4.5;  // Materialstärke rund um die Öffnung im Ohr
ohr_boden    = 1.5;  // Abstand der Öffnung von der Oberkante
oeffnung_rundung = 2; // Radius der Ecken in der Öffnung

// Schlitz für Haken, Karabiner oder Ringe
schlitz_laenge = 6;
schlitz_hoehe  = 4;
steg_aussen    = 3.5; // Material zwischen Schlitz und Ende der Lasche

$fn = 64;

fat        = grundlage == "fat";
datei      = fat ? "vorlagen/flx1s-fat-v2.stl" : "vorlagen/flx1s-case.stl";
oberkante  = fat ? 168.02 : 167.02;
rueckwand  = -3.35;

// Außenkontur der Hülle in der Ebene der Rückwand, gemessen an den Vorlagen
x_links    = fat ? -3.5 : -2.5;
x_rechts   = fat ? 80   : 79;
unterkante = fat ? -3.5 : -2.5;
eckradius  = fat ? 13   : 12.1;

// Lasche als Fläche: Mitte bei x = 0, Kante der Hülle bei y = kante, zeigt nach +y
module lasche_2d(kante) {
    r = breite / 2;
    ende = kante + ueberstand;
    difference() {
        hull() {
            translate([0, ende - r]) circle(r = r);
            translate([-breite_fuss / 2, kante - einbindung]) square([breite_fuss, 0.01]);
        }
        // Schlitz
        sy = ende - steg_aussen - schlitz_hoehe / 2;
        hull() {
            translate([-(schlitz_laenge - schlitz_hoehe) / 2, sy]) circle(d = schlitz_hoehe);
            translate([(schlitz_laenge - schlitz_hoehe) / 2, sy]) circle(d = schlitz_hoehe);
        }
    }
}

// Lasche an der Oberkante
module lasche_oben(cx) {
    translate([0, 0, rueckwand])
    linear_extrude(height = dicke)
    translate([cx, 0])
    // Die Lasche beginnt erst in der Wand, damit sie nicht in den Platz
    // für das Telefon hineinragt.
    intersection() {
        lasche_2d(oberkante);
        translate([-breite_fuss, oberkante - einbindung]) square([2 * breite_fuss, ueberstand + einbindung]);
    }
}

// Lasche in einer unteren Ecke, diagonal nach außen; s = -1 links, 1 rechts
module lasche_ecke(s) {
    cx = s > 0 ? x_rechts - eckradius : x_links + eckradius;
    cy = unterkante + eckradius;
    richtung = s > 0 ? -45 : -135;
    translate([0, 0, rueckwand])
    linear_extrude(height = dicke)
    difference() {
        translate([cx, cy]) rotate(richtung - 90) lasche_2d(eckradius);
        // nicht in den Platz für das Telefon: Außenkontur um einbindung verkleinert
        offset(r = eckradius - einbindung)
            translate([x_links + eckradius, unterkante + eckradius])
            square([x_rechts - x_links - 2 * eckradius, oberkante]);
        // nicht neben die geraden Kanten: unter der Unterkante und neben der Längsseite frei
        translate([s > 0 ? cx - 100 : cx, unterkante - 100]) square([100, 100]);
        translate([s > 0 ? x_rechts : x_links - 100, cy]) square([100, 100]);
    }
}

module ohr(cx, richtung) {
    spitze = [cx + richtung * ohr_neigung, oberkante + ohr_hoehe - ohr_spitze];
    translate([0, 0, rueckwand])
    linear_extrude(height = dicke)
    difference() {
        aussen(cx, spitze);
        // Öffnung: das Ohr um die Wandstärke verkleinert, erst oberhalb der Hülle
        intersection() {
            // Innen abgerundet, damit der Karabiner nicht in einer spitzen Ecke zieht
            offset(r = oeffnung_rundung) offset(r = -ohr_wand - oeffnung_rundung) aussen(cx, spitze);
            translate([cx - ohr_breite, oberkante + ohr_boden]) square([2 * ohr_breite, ohr_hoehe]);
        }
    }
}

module aussen(cx, spitze) {
    hull() {
        translate(spitze) circle(r = ohr_spitze);
        translate([cx - ohr_breite / 2, oberkante - einbindung]) square([ohr_breite, 0.01]);
    }
}

union() {
    import(datei, convexity = 6);
    if (seite == "ecken") {
        lasche_ecke(-1);
        lasche_ecke(1);
    } else if (form == "katze") {
        ohr(lasche_x[0], -1);
        ohr(lasche_x[1], 1);
    } else {
        for (x = lasche_x) lasche_oben(x);
    }
}
