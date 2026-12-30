# HecDynMas — Geïntegreerd Macro-Ecologisch Model (OLG)

HecDynMas combineert een **Dynare** dynamisch stochastisch algemeen equilibrium (DSGE) model met een **Hector**-geïnspireerde klimaatmodule tot één volledig geïntegreerd macro-economisch/ecologisch model. Versie **v3** implementeert de **overlapping-generations (OLG)**-structuur van de masterdissertatie van **Jeroen Van Lysebettens (UGent, 2022–2023)**: *"Macroeconomic and welfare effects of alternative policies to reduce CO2 emissions in a quantitative macro model"*, uitgebreid met een **erfenismotief (bequest motive)** dat de kapitaalaccumulatie herstelt en de steady-state rente naar een neoklassiek niveau brengt (netto MPK = 5%).

## Projectbeschrijving

Dit model bouwt voort op vier bronnen:

1. **Van Lysebettens (2023)** — Master thesis (Universiteit Gent). De directe basis: OLG-huishoudens (12 lewensperioden, pensionering na periode 9), PAYG-pensioenen, belastingen op arbeid/kapitaal/consumptie/CO₂, productieve overheidsinvesteringen, terrestrische koolstofcyclus en Krusell-Smith damage functie. Beleidsscenario's: **growth**, **degrowth** en **regrowth**. Het **erfenismotief** is een uitbreiding om de steady-state rente te kalibreren.

2. **Kotlikoff et al. (2019, 2021)** — "Making Carbon Taxation a Generational Win-Win" en "Can Today's and Tomorrow's World Uniformly Gain from Carbon Taxation?". Inspireren de OLG-koppeling economie-klimaat en de clean/dirty energiestructuur.

3. **Jansen (2020)** — Master thesis (Universiteit Gent). Clean/dirty intermediaire goederen en een Dynare-implementatie.

4. **Hector / Hartin et al. (2015)** en **Krusell & Smith (2022)** — Open-source vereenvoudigd klimaatmodel van JGCRI (https://jgcri.github.io/hector/) voor de koolstofcyclus, en de damage functie van de regionale temperatuur.

## Modelarchitectuur (v3, OLG met erfenismotief)

```
┌─────────────────────────────────────────────────────────────┐
│           HecDynMas Model (v3, OLG + erfenismotief)         │
├─────────────────────────────────────────────────────────────┤
│  HUISHOUDENS (12 generaties, OLG)                           │
│  ├── j=1..9 werken, j=10..12 gepensioneerd (leeftijd 65+)   │
│  ├── Nut: log-consumptie + CRRA-vrije tijd + vegetatie      │
│  ├── Erfenismotief: huishoudens laten erfenis b na          │
│  │   (b = nu_b·(1+τ_c)·c_12); de volgende generatie        │
│  │   erft dit als startvermogen (omega_0 = b(-1))          │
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

Het model telt **58 vergelijkingen** en **58 variabelen** (12 consumpties, 11 vermogens, 9 arbeidsaanbod, erfenis `b`, aggregaten, productie, overheid en klimaat).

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

Het model berekent de steady state numeriek met `fsolve` (in `hecdynmas_steadystate.m`, 58 vergelijkingen) en simuleert daarna de overgang naar een permanente koolstofbelasting van `tax = 0.05` over 200 perioden.

### Projectstructuur

```
HecDynMas/
├── README.md
├── model/
│   ├── hecdynmas.mod           # Hoofd Dynare modelbestand (v3, OLG + erfenismotief)
│   └── hecdynmas_steadystate.m # Numerieke steady-state solver (fsolve)
├── climate/
│   ├── hector_interface.py     # Python coupling met Hector (stub)
│   └── run_simulation.py       # Voorbeeld simulatie script
├── data/
│   └── belgium_calibration.csv # Kalibratieparameters
├── docs/
│   ├── model_description.md    # Gedetailleerde modeldocumentatie
│   └── HecDynMas_modelrapport.pdf # Gecompileerd modelrapport (v3)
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

**Kalibratie van het erfenismotief:** de parameter `nu_b = 3.70` is gekalibreerd op een neoklassieke **netto marginale product van kapitaal van 5%** (`R − δ_k = 0.05`, dus `R = 0.13` en `K/Y ≈ 2.54`). Zonder erfenismotief (`nu_b = 0`) heeft het OLG-model een structureel hoge rente (`R ≈ 0,245`, `K/Y ≈ 1,35`) doordat de steady-state rente wordt bepaald door levenscyclusbesparingen en PAYG-pensioenen in plaats van door `β` alleen. Het erfenismotief lost dit op: hogere `nu_b` → meer kapitaalaccumulatie → lagere rente.

| nu_b | R (bruto) | Netto MPK | K/Y |
|------|-----------|-----------|-----|
| 0 | 0,245 | 0,165 | 1,35 |
| 2 | 0,160 | 0,080 | 2,06 |
| **3,70** | **0,130** | **0,050** | **2,54** |
| 5 | 0,115 | 0,035 | 2,87 |
| 10 | 0,084 | 0,004 | 3,95 |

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

Grafieken: BBP (Y), aggregate consumptie (C), kapitaal (K), dirty energy (E_d), CO₂ in de atmosfeer (CO2_a), temperatuuranomalie (T_a), klimaatschade (D), vegetatie-koolstof (C_v), Consumptie van generatie 1 (c1) en 12 (c12) om de OLG-levensloop te tonen, het PAYG-pensioen (pp), de erfenis (b) en de rentevoet (R).

## Status

**v3 (huidige versie): OLG-model met erfenismotief**

- Volledige OLG-structuur: 12 lewensperioden, werk in j=1..9, pensionering in j=10..12
- **Erfenismotief**: huishoudens laten een erfenis `b` na (`b = nu_b·(1+τ_c)·c_12`); de volgende generatie erft dit als startvermogen
- **Gekalibreerd op netto MPK = 5%**: `nu_b = 3.70` geeft `R = 0.13`, `K/Y = 2.54`
- Begrotingsvergelijkingen per generatie, Euler-vergelijkingen over de levensloop (incl. aangepaste Euler j=11 voor het erfenismotief)
- CRRA-vrije tijd en vegetatie-welzijn in het nut (eq. 13)
- PAYG-pensioen (wage-geindexeerde vereenvoudiging van eq. 16)
- Vier belastingen (arbeid, kapitaal, consumptie, CO₂) en gebalanceerde begroting
- Productieve investeringen in clean tech en vegetatie (regrowth)
- Terrestrische koolstofcyclus (vegetatie, detritus, bodem) en Krusell-Smith damage
- Numerieke steady-state solver (fsolve, 58 vergelijkingen)

**v4 (gepland / volgende stappen):**

- Volledige lag-gebaseerde PAYG-pensioenen (eq. 16 dissertatie)
- Vier energy bronnen (clean, oil, gas, coal) met eindige reserves en extractiekosten (eq. 6 en 10) — vereist overgangsdynamiek i.p.v. steady-state analyse
- Endogene landallocatie tussen energy en ecologie (par. 3.3.2.4)
- 18 regio's/biomen zoals Kotlikoff et al. (2021)
- Directe Hector-koppeling (C++ via R-wrapper, zoals bijlage A van de dissertatie)
- Welfare analyse per generatie (zoals Kotlikoff et al.)

## Licentie

Dit project is open source. Zie de dissertatie van Van Lysebettens, de thesis van Jansen en de papers van Kotlikoff et al. voor de onderliggende modellen.

## Contact

Voor vragen over dit project: open een issue op GitHub.
