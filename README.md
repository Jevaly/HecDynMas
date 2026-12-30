# HecDynMas — Geïntegreerd Macro-Ecologisch Model

HecDynMas combineert een **Dynare** dynamisch stochastisch algemeen equilibrium (DSGE) model met een **Hector**-geïnspireerde klimaatmodule tot één volledig geïntegreerd macro-economisch/ecologisch model. De modelstructuur volgt de masterdissertatie van **Jeroen Van Lysebettens (UGent, 2022–2023)**: *"Macroeconomic and welfare effects of alternative policies to reduce CO2 emissions in a quantitative macro model"*.

## Projectbeschrijving

Dit model bouwt voort op vier bronnen:

1. **Van Lysebettens (2023)** — Master thesis (Universiteit Gent). De directe basis voor deze versie: huishouden met vegetatie-welzijn, belastingen op arbeid/kapitaal/consumptie/CO₂, productieve overheidsinvesteringen, terrestrische koolstofcyclus en Krusell-Smith damage functie. Beleidsscenario's: **growth**, **degrowth** en **regrowth**.

2. **Kotlikoff et al. (2019, 2021)** — "Making Carbon Taxation a Generational Win-Win" en "Can Today's and Tomorrow's World Uniformly Gain from Carbon Taxation?". Inspireren de clean/dirty energiestructuur, de CO₂-belasting en de OLG-koppeling economie-klimaat.

3. **Jansen (2020)** — Master thesis (Universiteit Gent). Clean/dirty intermediaire goederen en een Dynare-implementatie.

4. **Hector / Hartin et al. (2015)** en **Krusell & Smith (2022)** — Open-source vereenvoudigd klimaatmodel van JGCRI (https://jgcri.github.io/hector/) voor de koolstofcyclus, en de damage functie van de regionale temperatuur.

## Modelarchitectuur (v2)

```
┌─────────────────────────────────────────────────────────────┐
│                     HecDynMas Model (v2)                    │
├─────────────────────────────────────────────────────────────┤
│  ECONOMische sector (Dynare DSGE)                           │
│  ├── Huishouden: log-consumptie, arbeid, vegetatie-welzijn  │
│  ├── Belastingen: τ_w (arbeid), τ_k (kapitaal),             │
│  │   τ_c (consumptie), tax (CO₂/emissies)                   │
│  ├── Finale sector: Cobb-Douglas (K, L, Energy)             │
│  ├── Energy sector: clean energy gebruikt land (h_e)        │
│  └── Overheid: G_y (clean tech), G_v (vegetatie/regrowth),  │
│      G_c (consumptie), lump-sum transfer z (gebalanceerd)   │
├─────────────────────────────────────────────────────────────┤
│  KOPPELING                                                  │
│  └── Emissies (κ × dirty energy) → Koolstofcyclus           │
│      Landgebruik (h_e) → LUC → vegetatie                   │
├─────────────────────────────────────────────────────────────┤
│  KLIMAATMODULE (Hector-geïnspireerd)                        │
│  ├── Atmosferische + oceanische koolstofcyclus              │
│  ├── Terrestrische cyclus: vegetatie (C_v), detritus (C_d), │
│  │   bodem (C_s), incl. CO2-opname en landgebruik          │
│  ├── Tweeboks-temperatuursmodel                             │
│  └── Krusell-Smith damage functie → TFP                     │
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

Het model berekent een steady state bij `tax = 0` (via `hecdynmas_steadystate.m`) en simuleert daarna de overgang naar een permanente koolstofbelasting van `tax = 0.05` over 200 perioden.

### Projectstructuur

```
HecDynMas/
├── README.md
├── model/
│   ├── hecdynmas.mod           # Hoofd Dynare modelbestand (v2)
│   └── hecdynmas_steadystate.m # Steady-state iteratie voor Dynare
├── climate/
│   ├── hector_interface.py     # Python coupling met Hector (stub)
│   └── run_simulation.py       # Voorbeeld simulatie script
├── data/
│   └── belgium_calibration.csv # Kalibratieparameters (42 parameters)
├── docs/
│   ├── model_description.md    # Gedetailleerde modeldocumentatie
│   └── HecDynMas_modelrapport.pdf # Gecompileerd modelrapport (v1)
└── web/
    ├── index.html              # Interactieve webvisualisatie
    ├── app.js                  # Parameters, scenario's en grafieken
    ├── styles.css              # Styling
    └── server.py               # Loopback-server voor Dynare-simulaties
```

## Kalibratie

De parameters zijn gekalibreerd op:

- **Belgische en internationale macro-data** voor de economische parameters (World Bank Development Indicators, basisjaar 2017, analoog aan de dissertatie)
- **IEA/EIA energiedata** voor de emissiecoëfficient (κ kalibreert op ~10 GtC/jaar steady-state emissies)
- **NASA Earth Observations** voor de biome/landstructuur (in de dissertatie: 18 biomen)
- **Hector (Hartin et al. 2015)** voor de koolstofcyclus structuur
- **Krusell & Smith (2022)** voor de damage functie

Zie `data/belgium_calibration.csv` voor de volledige parameterlijst (42 parameters) met bronnen.

## Interactieve webvisualisatie

De webapp visualiseert de perfect-foresight simulatie en laat toe parameters en beleidsscenario's dynamisch aan te passen. De backend draait Dynare lokaal via Octave en bindt alleen aan `127.0.0.1`.

```bash
python web/server.py
```

Open daarna [de webapp in je browser](http://127.0.0.1:8000). Voor de webapp zijn Python 3, Octave en Dynare vereist.

Beschikbare scenario's:

| Scenario | Koolstofbelasting | Investering vegetatie (g_v) | Doel |
|----------|------------------|----------------------------|------|
| Growth (basis) | 0.02 | 0.01 | Basis scenario met puur fiscale instrumenten |
| Degrowth | 0.15 | 0.01 | Legislatieve CO2-reductie via hoge koolstofbelasting |
| Regrowth | 0.05 | 0.05 | Investering in vegetatie (koolstofvastlegging + welvaart) |

Grafieken: BBP (Y), consumptie (C), dirty energy (E_d), CO₂ in de atmosfeer (CO2_a), temperatuuranomalie (T_a), klimaatschade (D), vegetatie-koolstof (C_v) en periode-nut (U).

## Status

**v2 (huidige versie):** Uitgebreid volgens de dissertatie van Van Lysebettens (2023):

- Terrestrische koolstofcyclus met drie pools (vegetatie, detritus, bodem)
- Land in de energy productie en landcompetitie met de ecologie
- Vegetatie-welzijn in het nut van het huishouden
- Vier belastingen (arbeid, kapitaal, consumptie, CO₂) en gebalanceerde overheidsbegroting met lump-sum transfers
- Productieve investeringen in clean tech en vegetatie (regrowth-instrument)
- Krusell-Smith damage functie
- Kalibratie die een realistische steady state oplevert (±1 °C opwarming, ±5% TFP-schade)

**v3 (gepland / volgende stappen):**

- Volledige OLG-structuur: 12 levensperioden, pensionering na periode 9 (leeftijd 65), PAYG-pensioenen (eq. 15–18 dissertatie)
- Vier energy bronnen (clean, oil, gas, coal) met eindige reserves en stijgende extractiekosten (eq. 6 en 10). Let op: eindige reserves vragen overgangsdynamiek i.p.v. steady-state analyse.
- Endogene landallocatie tussen energy en ecologie (par. 3.3.2.4)
- Asymmetrische damage functie (ν+ en ν-, eq. 11)
- 18 regio's/biomen zoals Kotlikoff et al. (2021)
- Directe Hector-koppeling (C++ via R-wrapper, zoals bijlage A van de dissertatie)
- Welfare analyse per generatie (zoals Kotlikoff et al.)

## Licentie

Dit project is open source. Zie de dissertatie van Van Lysebettens, de thesis van Jansen en de papers van Kotlikoff et al. voor de onderliggende modellen.

## Contact

Voor vragen over dit project: open een issue op GitHub.
