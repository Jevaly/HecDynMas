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
│  ECONOMische sector (Dynare)                                │
│  ├── OLG-huishoudens (jaarlijkse perioden)                  │
│  ├── Finale goederenproductie (CES: clean + dirty)          │
│  ├── Intermediaire goederen (Cobb-Douglas: K, L)            │
│  └── Overheid (koolstofbelasting, transfers)                │
├─────────────────────────────────────────────────────────────┤
│  KOPPELING                                                  │
│  └── Emissies uit dirty productie → Koolstofcyclus          │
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
- **MATLAB** or **Octave** (Dynare vereist een van beide)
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
 dynare model/hecdynmas.mod
```

### Projectstructuur

```
HecDynMas/
├── README.md
├── model/
│   └── hecdynmas.mod          # Hoofd Dynare modelbestand
├── climate/
│   └── hector_interface.py    # Python coupling met Hector (optioneel)
├── data/
│   └── belgium_calibration.csv # Belgische kalibratieparameters
└── docs/
    └── model_description.md   # Gedetailleerde modeldocumentatie
```

## Kalibratie

Het model is gekalibreerd op Belgische data (1995–2007), analoog aan Jansen (2020):

| Parameter | Waarde | Beschrijving |
|-----------|--------|--------------|
| α (kapitaalaandeel) | 0.3 | Capital share in production |
| β (discount factor, jaarlijks) | 0.99 | Time preference |
| λ (elasticiteit clean/dirty) | 2.0 | Substitutie tussen intermediair |
| τ_D (koolstofbelasting) | 2.44% | Milieubelasting |
| ψ (absorptie) | 0.05 | Koolstofabsorptie oceanen |

## Licentie

Dit project is open source. Zie de thesis van Babette Jansen en de papers van Kotlikoff et al. voor de onderliggende modellen.

## Contact

Voor vragen over dit project: open een issue op GitHub.
