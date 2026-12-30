# HecDynMas — Modeldocumentatie (v2)

## Overzicht

HecDynMas is een geïntegreerd macro-economisch/ecologisch model dat een Dynare DSGE-kern combineert met een Hector-geïnspireerde klimaatmodule. De structuur volgt de masterdissertatie van **J. Van Lysebettens (UGent, 2022–2023)**, die zelf bouwt op Kotlikoff et al. (2019, 2021), Jansen (2020), Hector (Hartin et al. 2015) en Krusell & Smith (2022).

Versie v2 breidt de klimaat- en overheidsmodules uit volgens de dissertatie, terwijl de economische kern een representatieve agent blijft. De volledige OLG-structuur is een volgende stap (zie "Toekomstige verbeteringen").

## Modelstructuur

### 1. Huishoudens

Het huishouden maximaliseert het nut over consumptie, arbeid en vegetatie:

```
U_t = ln(C_t) - chi * L_t^(1+phi)/(1+phi) + nu_veg * ln(C_v,t)
```

De vegetatie-term (`nu_veg * ln(C_v)`) volgt eq. 13 uit de dissertatie: het nut hangt af van de vegetatievoorraad in de regio als fysieke proxy voor milieuwelvaart. Omdat C_v exogeen is voor het huishouden, verandert deze term geen optimale beslissing, maar wel het welzijn.

Optimale voorwaarden met belastingen:

```
// Euler vergelijking (kapitaalbelasting tau_k)
1/C_t = beta * (1 + R_{t+1}*(1-tau_k)) * 1/C_{t+1}

// Arbeidsofferte (loonbelasting tau_w, consumptiebelasting tau_c)
W_t*(1-tau_w) = chi * L_t^phi * C_t * (1+tau_c)
```

### 2. Finale Sector (eq. 2)

Cobb-Douglas productie met energy als input:

```
Y_t = A_t * K_t^capital_share * L_t^(1-capital_share-eta_e) * E_t^eta_e
```

Factor vraag:

```
R_t = capital_share * Y_t / K_t          (bruto huurprijs)
W_t = (1-capital_share-eta_e) * Y_t / L_t (loon)
```

Kapitaalaccumulatie:

```
K_t = (1-delta_k)*K_{t-1} + I_{t-1}
```

### 3. Energy Sector en Land (eq. 6–7, reduce-vorm)

Total energy productie uit kapitaal, arbeid en energy-land `H_e = h_e * H_bar`:

```
E_t = B_e * (h_e*H_bar)^land_elast * (s_e*K_t)^energy_capital_share * (s_e*L_t)^(1-energy_capital_share)
```

Clean/dirty split (door koolstofbelasting beïnvloed):

```
E_d,t = phi_0 * (1+tax_t)^(-elasticity_e) * E_t
E_c,t = E_t - E_d,t
```

**Landcompetitie:** de totale landvoorraad `H_bar` is vast. Het aandeel `h_e` gaat naar energy productie; de rest `(1-h_e)*H_bar` blijft beschikbaar voor vegetatie. Energy-land veroorzaakt landgebruikswijziging (LUC) die de vegetatievoorraad vermindert (par. 3.2.2 en 3.3.2.4 dissertatie). De dissertatie werkt de endogene landallocatie nog uit; v2 gebruikt daarom een exogeen landaandeel.

### 4. Overheid (eq. 19–20)

Gebalanceerde begroting, geen publieke schuld. Bestedingen:

```
G_t   = (g_y + g_v + g_c) * Y_t   (clean tech + vegetatie + consumptie)
G_v,t = g_v * Y_t                  (investering in vegetatie: "regrowth")
```

Lump-sum transfer `z_t` sluit de begroting:

```
z_t = tau_w*W_t*L_t + tau_k*R_t*K_t + tau_c*C_t + tax_t*E_d,t - G_t
```

De inkomsten bevatten de loonbelasting (werknemer), kapitaalbelasting, consumptiebelasting en de CO₂-belasting op dirty energy. De dissertatie kent ook een werkgevers loonbelasting (τ_p) en pensioenen (PAYG); die volgen in de OLG-versie.

Hulpbronbeperking:

```
Y_t = C_t + I_t + G_t
```

### 5. Klimaatmodule

#### 5.1 Atmosferische en oceanische koolstofcyclus

```
CO2_a,t = CO2_a,t-1 + kappa*E_d,t - phi_aq*(1-h_e)*H_bar*CO2_a,t-1
          - phi_au*(CO2_a,t-1 - CO2_u,t-1) - delta_a*CO2_a,t-1
CO2_u,t = CO2_u,t-1 + phi_au*(CO2_a,t-1 - CO2_u,t-1)
          - phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_u*CO2_u,t-1
CO2_l,t = CO2_l,t-1 + phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_l*CO2_l,t-1
```

Emissies (`kappa*E_d`) komen in de atmosfeer; vegetatie neemt CO₂ op (`phi_aq`); de oceanen volgen via twee boxen.

#### 5.2 Terrestrische koolstofcyclus (eq. 1)

Drie pools naar Hector: vegetatie `C_v`, detritus `C_d` en bodem `C_s`:

```
C_v,t = C_v,t-1 + phi_aq*(1-h_e)*H_bar*CO2_a,t-1     (CO2-opname / NPP)
        - delta_v*C_v,t-1                              (afbraak)
        - phi_luc*h_e*H_bar*C_v,t-1                    (landgebruik, LUC)
        + conv_gv*G_v,t                                (regrowth-investering)
C_d,t = C_d,t-1 + delta_v*C_v,t-1 - delta_d*C_d,t-1
C_s,t = C_s,t-1 + delta_d*C_d,t-1 - delta_s*C_s,t-1
```

Dit is de reduce-vorm van eq. 1 (`F_L = Σ(NPP_i - RH_i) - LUC`): CO₂-opname door vegetatie is de netto landflux, LUC daalt de vegetatie vanwege energy-land, en de regrowth-investering `G_v` legt extra koolstof vast in vegetatie.

#### 5.3 Temperatuur (tweeboks)

```
T_a,t = T_a,t-1 + eta_T*ln(1+CO2_a,t/CO2_pre) - lambda_a*T_a,t-1 + lambda_au*(T_d,t-1 - T_a,t-1)
T_d,t = T_d,t-1 + lambda_au*(T_a,t-1 - T_d,t-1) - lambda_d*T_d,t-1
```

#### 5.4 Damage Functie (Krusell & Smith 2022, eq. 11–12)

In plaats van de DICE-vierdegraadsfunctie gebruikt v2 de Gaussische damage functie:

```
Z(T)   = 0.02 + 0.98 * exp(-nu_d * (T_a - T_star)^2)
D_t    = 1 - Z(T_a,t) / Z_ref,   met Z_ref = Z(T_star)  (referentie 1900)
A_t    = (1 - D_t) * Z                              (TFP)
```

Met `T_star = 0` is de pre-industriële temperatuur optimaal en neemt de schade monotoon toe met opwarming. De asymmetrische versie met `nu+` en `nu-` (eq. 11) is toekomstige versie.

## Koppeling Economie-Klimaat

De koppeling verloopt via drie kanalen (par. 3.1 dissertatie):

1. **Emissies → CO₂**: dirty energy productie genereert emissies (`kappa*E_d`)
2. **CO₂ → Temperatuur**: hoge CO2-concentratie → hogere temperatuur
3. **Temperatuur → Damage → TFP**: hogere temperatuur → hogere damage → lagere TFP → lagere output

Daarnaast loopt een vierde kanaal via **land**:

4. **Land → Ecologie → Welvaart**: energy-land (`h_e`) veroorzaakt LUC en vermindert vegetatie; vegetatie verhoogt het huishoudelijk nut (`nu_veg*ln(C_v)`) en neemt CO₂ op. De regrowth-politiek (`g_v`) bouwt vegetatie op als koolstofvastlegging en welvaartsinstrument.

De koolstofbelasting (`tax`) beïnvloedt de economie via:

- Direct: vermindert dirty energy share (`E_d` daalt)
- Indirect: lagere emissies → lagere CO₂ → lagere temperatuur → lagere damage → hogere TFP

## Beleidsscenario's (par. 6 dissertatie)

| Scenario | Instrumente | Effect in het model |
|----------|-------------|---------------------|
| **Growth** (basis) | Puur fiscale instrumenten | Lage koolstofbelasting, basis investments |
| **Degrowth** | Legislatieve CO₂-reductie | Hoge koolstofbelasting (`tax`) verlaagt de uitstoot via het dirty energy-aandeel |
| **Regrowth** | Investering in vegetatie | Hogere `g_v` bouwt `C_v` op: koolstofvastlegging + nut |

De webapp implementeert deze scenario's als preset-knoppen.

## Kalibratie

De parameters zijn gekalibreerd op:

- **Macro-data** (World Bank Development Indicators, basisjaar 2017) voor de economische parameters
- **IEA/EIA energiedata** voor de emissiecoëfficient: `kappa = 150` levert ~10 GtC/jaar steady-state emissies op
- **Hector (Hartin et al. 2015)** voor de koolstofcyclus structuur en landpools
- **Krusell & Smith (2022)** voor de damage functie

De kalibratie levert een realistische steady state op bij `tax = 0`:

| Variabele | Steady state |
|-----------|--------------|
| Y (output) | 1.435 |
| CO2_a (atmosferisch CO₂, GtC anomaly) | 152.4 |
| T_a (temperatuuranomalie) | 1.04 °C |
| D (klimaatschade) | 5.2% van TFP |
| C_v (vegetatie-koolstof) | 115.5 GtC |

Zie `data/belgium_calibration.csv` voor de volledige parameterlijst (42 parameters) met bronnen.

## Gebruik

### Dynare simulatie

```bash
cd model
octave --no-gui --eval "dynare('hecdynmas.mod')"
```

De steady state wordt stap voor stap berekend door `hecdynmas_steadystate.m`. Het script lost eerst de economische vergelijkingen analytisch op bij een gegeven TFP, daarna het lineaire koolstof- en temperatuur systeem (6×6 respectievelijk 2×2 matrix), en itereert tot TFP en alle variabelen consistent zijn.

### Perfect foresight simulatie

Het model berekent een initiële steady state bij `tax=0` en een terminale steady state bij `tax=0.05`. Daarna wordt een perfect foresight simulatie over 200 perioden uitgevoerd met `perfect_foresight_setup` en `perfect_foresight_solver`. De koolstofbelasting is permanent 0.05 vanaf periode 1.

### Webapp

```bash
python web/server.py
```

De webapp rendert het model met aangepaste parameters, draait Dynare via Octave en toont de transitiepaden van Y, C, E_d, CO2_a, T_a, D, C_v en U. Scenario-knoppen zetten combinaties van koolstofbelasting en vegetatie-investering.

## Beperkingen (v2)

1. **Representatieve agent**: geen OLG-structuur. De dissertatie gebruikt 12 levensperioden met pensionering na periode 9 en PAYG-pensioenen (eq. 15–18).
2. **Vereenvoudigde energy sector**: clean/dirty split is reduce-vorm; de vier bronnen (clean, oil, gas, coal, eq. 6) en eindige reserves met extractiekosten (eq. 10) ontbreken. Eindige reserves hebben alleen een steady state met nul extractie en vereisen daarom overgangsdynamiek.
3. **Exogeen landaandeel**: de endogene landallocatie (par. 3.3.2.4) is in de dissertatie nog niet uitgewerkt.
4. **Symmetrische damage functie**: `nu+` en `nu-` (eq. 11) zijn nog niet apart geimplementeerd.
5. **Geen Hector-koppeling**: de klimaatmodule is Hector-geïnspireerd maar niet direct gekoppeld aan de Hector C++ code (in de dissertatie via R-wrapper, bijlage A).
6. **Eén regio**: geen 18-regio/biomen structuur zoals Kotlikoff et al. (2021).

## Toekomstige verbeteringen (v3)

- [ ] Volledige OLG-structuur met 12 generaties, pensionering en PAYG-pensioenen
- [ ] Vier energy bronnen met eindige reserves en extractiekosten (overgangsdynamiek)
- [ ] Endogene landallocatie tussen energy en ecologie
- [ ] Asymmetrische damage functie (nu+, nu-)
- [ ] 18 regio's/biomen zoals Kotlikoff et al. (2021)
- [ ] Directe Hector-koppeling via Python/R interface
- [ ] Kalibratie op Belgische macro-data (World Bank WDI 2017)
- [ ] Welfare analyse per generatie (zoals Kotlikoff et al.)
