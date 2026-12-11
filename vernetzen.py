"""Vernetzt eine STEP-Datei mit gmsh und schreibt eine binäre STL.

Aufruf: python3 vernetzen.py EINGABE.step AUSGABE.stl [ELEMENTE_JE_KREIS]

ELEMENTE_JE_KREIS steuert, wie fein Rundungen aufgelöst werden
(Mesh.MeshSizeFromCurvature, Vorgabe 48). Benötigt das Python-Modul gmsh.
"""
import sys
import gmsh

quelle, ziel = sys.argv[1], sys.argv[2]
je_kreis = int(sys.argv[3]) if len(sys.argv) > 3 else 48

gmsh.initialize()
gmsh.option.setNumber("General.Terminal", 0)
gmsh.model.occ.importShapes(quelle)
gmsh.model.occ.synchronize()
gmsh.option.setNumber("Mesh.MeshSizeFromCurvature", je_kreis)
gmsh.option.setNumber("Mesh.MeshSizeMax", 3.0)
gmsh.option.setNumber("Mesh.MeshSizeMin", 0.05)
gmsh.option.setNumber("Mesh.Algorithm", 6)
gmsh.model.mesh.generate(2)
gmsh.option.setNumber("Mesh.Binary", 1)
gmsh.write(ziel)
gmsh.finalize()
