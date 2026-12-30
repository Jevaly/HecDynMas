# HecDynMas — Geïntegreerd Macro-Ecologisch Model

HecDynMas combineert een **Dynare** dynamisch stochastisch algemeen equilibrium (DSGE) model met een **Hector**-geïnspireerde klimaatmodule tot één volledig geïntegreerd macro-economisch/ecologisch model voor de Belgische economie.

## Projectbeschrijving

Dit model bouwt voort op drie bronnen:

1. **Babette Jansen (2020)** — Master thesis "Environmental Fiscal Policy and its Distributional and Macroeconomic Effects" (Universiteit Gent). Een OLG-model met heterogene abilities, clean/dirty intermediaire goederen, en een eenvoudig milieustock-mechanisme, geïmplementeerd in Dynare.

2. **Kotlikoff et al. (2021)** — "Making Carbon Taxation a Generational Win-Win" (International Economic Review) en "Can Today's and Tomorrow's World Uniformly Gain from Carbon Taxation?" (multi-regional OLG). Deze papers inspireren de koppeling tussen economie en klimaat via een driedelige koolstofcyclus, tweeboks-temperatuursmodel en Nordhaus-achtige damage functie.

3. **Hector** — Open-source vereenvoudigd klimaatmodel van JGCRI (https://jgcri.github.io/hector/). Levert de uitstoot→concentratie→temperatuur→damage keten.

## Modelarchitectuur

```
┌─────────────────────────────────────────────────────────────┐
│                     HecDynMas Model                         │
├─────────────────────────────────────────────────────────────┤
│  ECONOMische sector (Dynare DSGE)                           │
│  ├── Representatief huishouden (log-utiliteit)              │
│  ├── Finale sector: Cobb-Douglas (K, L, Energy)             │
│  ├── Energy sector: clean/dirty split via koolstofbelasting │
│  └── Overheid (koolstofbelasting, gebalanceerde begroting)  │
├─────────────────────────────────────────────────────────────┤
│  KOPPELING                                                  │
│  └── Emissies (κ × dirty energy) → Koolstofcyclus           │
├─────────────────────────────────────────────────────────────┤
│  KLIMAATMODULE (Hector-geïnspireerd)                        │
│  ├── Driedelige koolstofcyclus (atmosfeer, upper/lower ocean)│
│  ├── Tweeboks-temperatuursmodel                             │
│  └── Nordhaus DICE-achtige damage functie → TFP             │
└─────────────────────────────────────────────────────────────┘
```

## Installatie

### Vereisten

- **Dynare** (versie 4.6 of hoger): https://www.dynare.org/
- **MATLAB** of **Octave** (Dynare vereist een van beide)
- **Git**

### Stappen

```bash
# 1. Clone de repository
 git clone https://github.com/jevaly/HecDynMas.git
 cd HecDynMas

# 2. Installeer Dynare (Ubuntu/Debian)
 sudo apt-get install dynare

# of download van https://www.dynare.org/download/

# 3. Draai het model
 cd model
 octave --no-gui --eval "dynare('hecdynmas.mod')"
```

### Projectstructuur

```
HecDynMas/
├── README.md
├── model/
│   ├── hecdynmas.mod           # Hoofd Dynare modelbestand
│   └── hecdynmas_steadystate.m # Steady-state iteratie voor Dynare
├── climate/
│   ├── hector_interface.py     # Python coupling met Hector (stub voor v1)
│   └── run_simulation.py       # Voorbeeld simulatie script
├── data/
│   └── belgium_calibration.csv # Belgische kalibratieparameters
├── docs/
│   └── model_description.md    # Gedetailleerde modeldocumentatie
└── web/
    ├── index.html              # Interactieve webvisualisatie
    ├── app.js                  # Parameterbesturing en grafieken
    ├── styles.css              # Styling
    └── server.py               # Loopback-server voor Dynare-simulaties
```

## Kalibratie

Het model is gekalibreerd op Belgische data (1995–2007), analoog aan Jansen (2020), en op DICE-2016R voor de klimaatparameters:

| Parameter | Waarde | Beschrijving |
|-----------|--------|--------------|
| capital_share (kapitaalaandeel) | 0.33 | Capital share in production |
| beta (discount factor, jaarlijks) | 0.95 | Time preference |
| elasticity_e (elasticiteit clean/dirty) | 2.0 | Substitutie tussen energy types |
| kappa (emissie coëfficient) | 0.02 | GtC per eenheid dirty energy |
| pi2 (damage parameter) | 0.00236 | Nordhaus DICE-2016R |

Zie `data/belgium_calibration.csv` voor de volledige parameterlijst.

## Interactieve webvisualisatie

De webapp visualiseert de perfect-foresight simulatie en laat toe parameters dynamisch aan te passen. De backend draait Dynare lokaal via Octave en bindt alleen aan `127.0.0.1`.

```bash
python web/server.py
```

Open daarna [de webapp in je browser](http://127.0.0.1:8000). Voor de webapp zijn Python 3, Octave en Dynare vereist.

## Status

**v1 (huidige versie):** Vereenvoudigd model met representatieve agent en reduce-vorm energy sector. Doel: startpunt en proof-of-concept.

**v2 (gepland):**
- Volledige OLG-structuur (55 generaties, Kotlikoff-stijl)
- Heterogene abilities (high/medium/low) zoals Jansen (2020)
- Endogene factor allocatie in energy sector
- Directe Hector-koppeling via Python

## Licentie

Dit project is open source. Zie de thesis van Babette Jansen en de papers van Kotlikoff et al. voor de onderliggende modellen.

## Contact

Voor vragen over dit project: open een issue op GitHub.
