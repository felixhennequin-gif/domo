# Câblage — ventilos 3 broches via MOSFET

```
            +12 V (alim ventilos) ──────────────┬──────────────┐
                                                │              │
                                        Ventilo 1 (+, rouge)  Ventilo 2 (+, rouge)
                                                │              │
                                        Ventilo 1 (−, noir)   Ventilo 2 (−, noir)
                                                │              │
                                          MOSFET 1 (D)    MOSFET 2 (D)
 ESP32 GPIO25 ──[220 Ω]── G ┐                   │              │
 ESP32 GPIO26 ──[220 Ω]── G ┼──── (S) ──────────┴──────────────┴──── GND alim
                 10 kΩ G→S ┘                                     │
 ESP32 GND ──────────────────────────────────────────────────────┘  (masse commune !)

 Tachy (jaune) ventilo 1 ──|◀── 1N4148 ──┬── GPIO32     (idem ventilo 2 → GPIO33)
                    (bague côté ventilo)    └── 10 kΩ ── 3,3 V
```

| Signal | GPIO | Notes |
|---|---|---|
| PWM ventilo 1 | 25 | LEDC, 500 Hz (le PC817 des modules D4184 ne suit pas 25 kHz) |
| PWM ventilo 2 | 26 | |
| Tachy ventilo 1 | 32 | pull-up vers **3,3 V** (jamais 12 V : l'ESP32 n'est pas tolérant 5 V) |
| Tachy ventilo 2 | 33 | |

Points d'attention :

- **MOSFET logic-level obligatoire** (ex. IRLZ44N, AOD4184, IRLB8721) : avec 3,3 V sur la grille,
  un IRF520/IRFZ44N conduit mal et chauffe. Les modules « IRF520 » rouges ne conviennent pas.
- **Diode 1N4148 sur chaque tachy, bague côté ventilo** : le MOSFET coupe le fil noir, la masse du ventilo
  flotte vers 12 V pendant les coupures et le jaune peut suivre → la diode empêche le 12 V d'atteindre le GPIO
  (max 3,6 V), le jaune ne peut que tirer la broche à 0 V.
- **Module D4184/AOD4184** (VIN+/VIN−/OUT+/OUT−/PWM/GND) : alim sur VIN, ventilo sur OUT, GPIO sur PWM, GND ESP32 sur GND.
- **Masse commune** entre l'ESP32 et l'alim 12 V.
- Diode de roue libre (ex. 1N5819) en parallèle de chaque ventilo, cathode côté +12 V, si le module n'en a pas.
- **RPM indicatifs** : en PWM low-side le ventilo perd sa masse pendant les coupures, le tachy est haché.
  Les valeurs sont justes à 0 % et 100 %, approximatives entre les deux.
- Si un ventilo décroche à bas régime : monter `min_power` ou baisser `pwm_freq` (100–500 Hz) dans `esphome/ventilos.yaml`.
- GPIO choisis hors broches de strapping (0, 2, 5, 12, 15) et hors 34–39 (pas de pull-up interne).
