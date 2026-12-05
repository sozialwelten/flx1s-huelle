// Ösen für eine FLX1s-Hülle: zwei Katzenohren (oder schlichte Laschen) an der
// Oberkante, zum Einhängen von Karabinern, Ringen oder Gurtband.
//
// Grundlage: „Furilabs FLX1s phone case“ von Flukz (CC BY 4.0),
// https://www.printables.com/model/1658666-furilabs-flx1s-phone-case
// oder der Remix „FLX1s/FLX1s+ FAT shock resistance phone case“,
// https://www.printables.com/model/1795804-flx1sflx1s-fat-shock-resistance-phone-case
//
// Erzeugen:  openscad -o flx1s-oesen.stl flx1s-oesen.scad
// Andere Grundlage: openscad -D 'grundlage="original"' -o flx1s-oesen-original.stl flx1s-oesen.scad
// Katzenohren statt Laschen: openscad -D 'form="katze"' -o flx1s-katzenohren.stl flx1s-oesen.scad
//
// Koordinaten wie in den STEP-Dateien, in mm: x Breite, y Länge (0 unten an der
// USB-Buchse), z Dicke (Außenseite der Rückwand bei z = -3,35, das Telefon liegt ab z = 0).

grundlage = "fat";            // "fat" oder "original"
form      = "lasche";         // "lasche" oder "katze"

// Lage der beiden Ohren oder Laschen (Mitte, in x)
lasche_x = [23, 53.5];

// Form der Lasche (bei form = "lasche"); dicke und einbindung gelten auch für die Ohren
ueberstand   = 13;   // so weit ragt die Lasche über die Oberkante der Hülle hinaus
breite       = 22;   // Breite am runden Ende
breite_fuss  = 26;   // Breite am Übergang zur Hülle, gibt einen weichen Übergang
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

// Schlitz für Karabiner, Ring oder Gurtband bis 12 mm
schlitz_laenge = 12;
schlitz_hoehe  = 4;
steg_aussen    = 4.5; // Material zwischen Schlitz und Ende der Lasche

$fn = 64;

datei      = grundlage == "fat" ? "vorlagen/flx1s-fat-v2.stl" : "vorlagen/flx1s-case.stl";
oberkante  = grundlage == "fat" ? 168.02 : 167.02;
rueckwand  = -3.35;

module lasche(cx) {
    r = breite / 2;
    ende = oberkante + ueberstand;
    translate([0, 0, rueckwand])
    linear_extrude(height = dicke)
    difference() {
        // Die Lasche beginnt erst in der Wand, damit sie nicht in den Platz
        // für das Telefon hineinragt.
        intersection() {
            hull() {
                translate([cx, ende - r]) circle(r = r);
                translate([cx - breite_fuss / 2, oberkante - einbindung]) square([breite_fuss, 0.01]);
            }
            translate([cx - breite_fuss, oberkante - einbindung]) square([2 * breite_fuss, ueberstand + einbindung]);
        }
        // Schlitz
        sy = ende - steg_aussen - schlitz_hoehe / 2;
        hull() {
            translate([cx - (schlitz_laenge - schlitz_hoehe) / 2, sy]) circle(d = schlitz_hoehe);
            translate([cx + (schlitz_laenge - schlitz_hoehe) / 2, sy]) circle(d = schlitz_hoehe);
        }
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
    if (form == "katze") {
        ohr(lasche_x[0], -1);
        ohr(lasche_x[1], 1);
    } else {
        for (x = lasche_x) lasche(x);
    }
}
