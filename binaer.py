#!/usr/bin/env python3
"""Wandelt eine STL im Textformat in eine binäre STL um, ohne Zusatzpakete.

Aufruf: python3 binaer.py EIN.stl AUS.stl
EIN und AUS dürfen dieselbe Datei sein.
"""
import os
import struct
import sys


def main(ein, aus):
    facetten = []
    normale, ecken = None, []
    with open(ein, encoding="ascii", errors="replace") as f:
        for zeile in f:
            teile = zeile.split()
            if not teile:
                continue
            if teile[0] == "facet":
                normale = tuple(map(float, teile[2:5]))
                ecken = []
            elif teile[0] == "vertex":
                ecken.append(tuple(map(float, teile[1:4])))
            elif teile[0] == "endfacet":
                facetten.append((normale, ecken))
    if not facetten:
        sys.exit("keine Dreiecke gefunden, ist die Datei schon binär?")
    zwischen = aus + ".tmp"
    with open(zwischen, "wb") as f:
        f.write(b"flx1s-huelle".ljust(80, b"\0"))
        f.write(struct.pack("<I", len(facetten)))
        for normale, ecken in facetten:
            f.write(struct.pack("<12fH", *normale, *ecken[0], *ecken[1], *ecken[2], 0))
    os.replace(zwischen, aus)
    print(f"{len(facetten)} Dreiecke, {os.path.getsize(aus)} Bytes")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
