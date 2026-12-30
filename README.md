# HecDynMas — Geïntegreerd Macro-Ecologisch Model (OLG)

HecDynMas combineert een **Dynare** dynamisch stochastisch algemeen equilibrium (DSGE) model met een **Hector**-geïnspireerde klimaatmodule tot één volledig geïntegreerd macro-economisch/ecologisch model. Versie **v3** implementeert de **overlapping-generations (OLG)**-structuur van de masterdissertatie van **Jeroen Van Lysebettens (UGent, 2022–2023)**: *"Macroeconomic and welfare effects of alternative policies to reduce CO2 emissions in a quantitative macro model"*.

## Projectbeschrijving

Dit model bouwt voort op vier bronnen:

1. **Van Lysebettens (2023)** — Master thesis (Universiteit Gent). De directe basis: OLG-huishoudens (12 lewensperioden, pensionering na periode 9), PAYG-pensioenen, belastingen op arbeid/kapitaal/consumptie/CO₂, productieve overheidsinvesteringen, terrestrische koolstofcyclus en Krusell-Smith damage functie. Beleidsscenario's: **growth**, **degrowth** en **regrowth**.

2. **Kotlikoff et al. (2019, 2021)** — "Making Carbon Taxation a Generational Win-Win" en "Can Today's and Tomorrow's World Uniformly Gain from Carbon Taxation?". Inspireren de OLG-koppeling economie-klimaat en de clean/dirty energiestructuur.

3. **Jansen (2020)** — Master thesis (Universiteit Gent). Clean/dirty intermediaire goederen en een Dynare-implementatie.

4. **Hector / Hartin et al. (2015)** en **Krusell & Smith (2022)** — Open-source vereenvoudigd klimaatmodel van JGCRI (https://jgcri.github.io/hector/) voor de koolstofcyclus, en de damage functie van de regionale temperatuur.

## Modelarchitectuur (v3, OLG)

```
┌─────────────────────────────────────────────────────────────┐
│                  HecDynMas Model (v3, OLG)                  │
├─────────────────────────────────────────────────────────────┤
│  HUISHOUDENS (12 generaties, OLG)                           │
│  ├── j=1..9 werken, j=10..12 gepensioneerd (leeftijd 65+)   │
│  ├── Nut: log-consumptie + CRRA-vrije tijd + vegetatie      │
│  ├── Begroting per generatie, geen erfenissen               │
│  │   (omega_0 = omega_12 = 0)                               │
│  └── PAYG-pensioen: pp = rho_a·(1-τ_w)·W·L/9                │
├─────────────────────────────────────────────────────────────┤
│  PRODUKTIE                                                  │
│  ├── Finale sector: Cobb-Douglas (K, L, Energy)             │
│  ├── Energy sector: clean/dirty split via CO2-belasting     │
│  └── Energiesectorwinst pi_E naar huishoudens (Walras)      │
├─────────────────────────────────────────────────────────────┤
│  OVERHEID                                                   │
│  ├── Belastingen: τ_w, τ_k, τ_c, CO2-tax                    │
│  ├── G_y (clean tech), G_v (vegetatie/regrowth), G_c        │
│  └── Lump-sum transfer z sluit de begroting                 │
├─────────────────────────────────────────────────────────────┤
│  KLIMAATMODULE (Hector-geïnspireerd)                        │
│  ├── Atmosferische + oceanische koolstofcyclus              │
│  ├── Terrestrische cyclus: vegetatie (C_v), detritus (C_d), │
│  │   bodem (C_s), incl. CO2-opname en landgebruik          │
│  ├── Tweeboks-temperatuursmodel                             │
│  └── Krusell-Smith damage functie → TFP                     │
└─────────────────────────────────────────────────────────────┘
```

Het model telt **57 vergelijkingen** en **57 variabelen** (12 consumpties, 11 vermogens, 9 arbeidsaanbod, aggregaten, productie, overheid en klimaat).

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

Het model berekent de steady state numeriek met `fsolve` (in `hecdynmas_steadystate.m`, 57 vergelijkingen) en simuleert daarna de overgang naar een permanente koolstofbelasting van `tax = 0.05` over 200 perioden.

### Projectstructuur

```
HecDynMas/
├── README.md
├── model/
│   ├── hecdynmas.mod           # Hoofd Dynare modelbestand (v3, OLG)
│   └── hecdynmas_steadystate.m # Numerieke steady-state solver (fsolve)
├── climate/
│   ├── hector_interface.py     # Python coupling met Hector (stub)
│   └── run_simulation.py       # Voorbeeld simulatie script
├── data/
│   └── belgium_calibration.csv # Kalibratieparameters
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

- **Macro-data** (World Bank Development Indicators, basisjaar 2017) voor de economische parameters
- **IEA/EIA energiedata** voor de emissiecoëfficient (κ kalibreert op ~10 GtC/jaar steady-state emissies)
- **Hector (Hartin et al. 2015)** voor de koolstofcyclus structuur en landpools
- **Krusell & Smith (2022)** voor de damage functie

Zie `data/belgium_calibration.csv` voor de volledige parameterlijst met bronnen.

**Let op bij de kalibratie:** de OLG-steady state heeft een hoge rente (R ≈ 0,24) en een lage kapitaalvoorraad, doordat de steady-state rente in een OLG-model wordt bepaald door de levenscyclusbesparingen (PAYG-pensioenen, depreciatie en voorkeuren) in plaats van door β alleen. Voor realistischere waarden kunnen `beta`, `delta_k`, `rho_a`, `chi` en `theta` worden geherkalibreerd.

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
| Degrowth | 0.15 | 0.01 | CO2-reductie via hoge koolstofbelasting |
| Regrowth | 0.05 | 0.05 | Investering in vegetatie (koolstofvastlegging + welvaart) |

Grafieken: BBP (Y), aggregate consumptie (C), kapitaal (K), dirty energy (E_d), CO₂ in de atmosfeer (CO2_a), temperatuuranomalie (T_a), klimaatschade (D), vegetatie-koolstof (C_v), Consumptie van generatie 1 (c1) en 12 (c12) om de OLG-levensloop te tonen, en het PAYG-pensioen (pp).

## Status

**v3 (huidige versie): OLG-model**

- Volledige OLG-structuur: 12 lewensperioden, werk in j=1..9, pensionering in j=10..12
- Begrotingsvergelijkingen per generatie, Euler-vergelijkingen over de levensloop
- CRRA-vrije tijd en vegetatie-welzijn in het nut (eq. 13)
- PAYG-pensioen (wage-geindexeerde vereenvoudiging van eq. 16)
- Vier belastingen (arbeid, kapitaal, consumptie, CO₂) en gebalanceerde begroting
- Productieve investeringen in clean tech en vegetatie (regrowth)
- Terrestrische koolstofcyclus (vegetatie, detritus, bodem) en Krusell-Smith damage
- Numerieke steady-state solver (fsolve, 57 vergelijkingen)

**v4 (gepland / volgende stappen):**

- Volledige lag-gebaseerde PAYG-pensioenen (eq. 16 dissertatie)
- Vier energy bronnen (clean, oil, gas, coal) met eindige reserves en extractiekosten (eq. 6 en 10) — vereist overgangsdynamiek i.p.v. steady-state analyse
- Endogene landallocatie tussen energy en ecologie (par. 3.3.2.4)
- 18 regio's/biomen zoals Kotlikoff et al. (2021)
- Directe Hector-koppeling (C++ via R-wrapper, zoals bijlage A van de dissertatie)
- Welfare analyse per generatie (zoals Kotlikoff et al.)
- Herkalibratie voor een realistische steady-state rente

## Licentie

Dit project is open source. Zie de dissertatie van Van Lysebettens, de thesis van Jansen en de papers van Kotlikoff et al. voor de onderliggende modellen.

## Contact

Voor vragen over dit project: open een issue op GitHub.
