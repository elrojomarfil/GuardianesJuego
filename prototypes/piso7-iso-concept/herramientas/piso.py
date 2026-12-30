# PROTOTYPE - NOT FOR PRODUCTION
"""Hace todos los pisos del edificio y la escalera: modelos/, arte/planta*.png, datos/ y las texturas (arte/capas.png), que comparten.
    python herramientas/piso.py"""
import arte, piso7, piso6, piso5, piso1, piso0, escalera, bajada
piso7.hace(); piso6.hace(); piso5.hace(); piso1.hace(); piso0.hace(); escalera.hace(); bajada.hace(); arte.guarda()
