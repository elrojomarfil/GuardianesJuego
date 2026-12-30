# PROTOTYPE - NOT FOR PRODUCTION
"""Hace todos los pisos del edificio y la escalera: modelos/, arte/planta*.png, datos/ y las texturas (arte/capas.png), que comparten.
    python herramientas/piso.py"""
import arte, piso7, piso6, escalera
piso7.hace(); piso6.hace(); escalera.hace(); arte.guarda()
