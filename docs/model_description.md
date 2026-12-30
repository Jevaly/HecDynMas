# HecDynMas — Modeldocumentatie (v3, OLG)

## Overzicht

HecDynMas is een geïntegreerd macro-economisch/ecologisch model dat een Dynare DSGE-kern combineert met een Hector-geïnspireerde klimaatmodule. Versie **v3** implementeert de **overlapping-generations (OLG)**-structuur van de masterdissertatie van **J. Van Lysebettens (UGent, 2022–2023)**, die bouwt op Kotlikoff et al. (2019, 2021), Jansen (2020), Hector (Hartin et al. 2015) en Krusell & Smith (2022).

Het model telt **57 vergelijkingen** en **57 variabelen**: 12 generatie-consumpties, 11 vermogens, 9 arbeidsaanbod-variabelen, aggregaten, productie, overheid en de klimaatmodule.

## Demografie en huishoudens

### 1. Levensloop

Elk huishouden leeft **12 perioden** (j = 1..12), werkt in **j = 1..9** en is **gepensioneerd in j = 10..12** (pensionering na de 9e periode, leeftijd 65). Er zijn geen erfenissen:

```
omega_0 = 0   (instap zonder vermogen)
omega_12 = 0  (overlijden zonder vermogen)
```

### 2. Nut (eq. 13)

Het nut over de levensloop is:

```
U_t = sum_{i=1}^{12} beta^(i-1) * [ ln(c_{i,t+i-1}) + chi * (l_{i,t+i-1})^(1-theta)/(1-theta) + nu_veg * ln(C_v) ]
```

met vrije tijd `l = 1 - n` (tijdsbudget genormaliseerd op 1). De vegetatie-term (`nu_veg * ln(C_v)`) is een fysieke proxy voor milieuwelvaart. Omdat C_v exogeen is voor het huishouden, verandert deze term geen optimale beslissing, maar wel het welzijn.

### 3. Begrotingsvergelijking per generatie (eq. 14)

```
(1+tau_c)*c_{j,t} + omega_{j,t} = (1-tau_w)*W_t*n_{j,t} + pp_t*1_{j>=10} + z_t + pi_E,t/12 + gross_t * omega_{j-1,t-1}
```

met `gross_t = (1-delta_k) + R_t*(1-tau_k)` de bruto terugverdient op vermogen. De energiesectorwinst `pi_E/12` wordt gelijkelijk aan alle 12 cohorten uitgekeerd (dit houdt de goederenmarkt sluitend, zie "Walras" below).

### 4. Euler-vergelijkingen (consumptiesmoothing)

Voor j = 1..11:

```
1/c_{j,t} = beta * gross_{t+1} * 1/c_{j+1,t+1}
```

### 5. Arbeidsofferte werkenden (j = 1..9)

CRRA-vrije tijd:

```
chi * c_{j,t} * (1+tau_c) * (1-n_{j,t})^(-theta) = W_t * (1-tau_w)
```

### 6. PAYG-pensioen (eq. 16, vereenvoudigd)

```
pp_t = rho_a * (1-tau_w) * W_t * L_t / 9
```

Dit is een wage-geindexeerde vereenvoudiging: het pensioen is `rho_a` keer het gemiddelde netto arbeidsinkomen van werkenden. De dissertatie gebruikt een volledige lag-gebaseerde formule met eerdere verdiensten; die is toekomstige versie.

## Productie

### Finale sector (eq. 2)

```
Y_t = A_t * K_t^capital_share * L_t^(1-capital_share-eta_e) * E_t^eta_e
R_t = capital_share * Y_t / K_t
W_t = (1-capital_share-eta_e) * Y_t / L_t
```

### Energy sector (reduce-vorm)

```
E_t = B_e * (h_e*H_bar)^land_elast * (s_e*K_t)^energy_capital_share * (s_e*L_t)^(1-energy_capital_share)
E_d,t = phi_0 * (1+tax_t)^(-elasticity_e) * E_t
E_c,t = E_t - E_d,t
```

### Energiesectorwinst (Walras-sluiting)

```
pi_E,t = eta_e * Y_t - tax_t * E_d,t
```

De energiesectorwinst gaat naar de huishoudens (`pi_E/12` per cohort). Dit is nodig omdat de energiesector reduce-vorm is: zonder deze winstinkomsten in de huishoudbegrotingen sluit de goederenmarkt niet (Walras' wet). Met deze sluiting geldt `Y = C + I + G` als gevolg van de overige vergelijkingen.

### Aggregatie en kapitaal

```
L_t = sum_{j=1}^{9} n_{j,t}          (aggregate arbeid)
C_t = sum_{j=1}^{12} c_{j,t}         (aggregate consumptie)
K_t = sum_{j=1}^{11} omega_{j,t-1}   (aggregate kapitaal = vorig periode vermogen)
I_t = K_{t+1} - (1-delta_k)*K_t      (investering)
```

## Overheid (eq. 19–20)

Gebalanceerde begroting, geen publieke schuld:

```
G_t   = (g_y + g_v + g_c) * Y_t     (clean tech + vegetatie + consumptie)
G_v,t = g_v * Y_t                    (investering in vegetatie: "regrowth")
pp_t  = rho_a * (1-tau_w) * W_t * L_t / 9   (PAYG-pensioen per gepensioneerde)
z_t   = (tau_w*W_t*L_t + tau_k*R_t*K_t + tau_c*C_t + tax_t*E_d,t - G_t - 3*pp_t) / 12
```

Er zijn 3 gepensioneerde cohorten (j=10..12), daarom `3*pp_t` in de begroting, en 12 cohorten die elk `z_t` ontvangen.

## Klimaatmodule

### Atmosferische en oceanische koolstofcyclus

```
CO2_a,t = CO2_a,t-1 + kappa*E_d,t - phi_aq*(1-h_e)*H_bar*CO2_a,t-1 - phi_au*(CO2_a,t-1 - CO2_u,t-1) - delta_a*CO2_a,t-1
CO2_u,t = CO2_u,t-1 + phi_au*(CO2_a,t-1 - CO2_u,t-1) - phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_u*CO2_u,t-1
CO2_l,t = CO2_l,t-1 + phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_l*CO2_l,t-1
```

### Terrestrische koolstofcyclus (eq. 1)

Drie pools: vegetatie `C_v`, detritus `C_d` en bodem `C_s`:

```
C_v,t = C_v,t-1 + phi_aq*(1-h_e)*H_bar*CO2_a,t-1 - delta_v*C_v,t-1 - phi_luc*h_e*H_bar*C_v,t-1 + conv_gv*G_v,t
C_d,t = C_d,t-1 + delta_v*C_v,t-1 - delta_d*C_d,t-1
C_s,t = C_s,t-1 + delta_d*C_d,t-1 - delta_s*C_s,t-1
```

### Temperatuur (tweeboks) en damage (Krusell & Smith, eq. 11–12)

```
T_a,t = T_a,t-1 + eta_T*ln(1+CO2_a,t/CO2_pre) - lambda_a*T_a,t-1 + lambda_au*(T_d,t-1 - T_a,t-1)
T_d,t = T_d,t-1 + lambda_au*(T_a,t-1 - T_d,t-1) - lambda_d*T_d,t-1
D_t   = 1 - (0.02 + 0.98*exp(-nu_d*(T_a,t - T_star)^2)) / Z_ref
A_t   = (1 - D_t) * Z
```

## Steady state en simulatie

### Numerieke steady state

De steady state wordt **numeriek** berekend met `fsolve` in `hecdynmas_steadystate.m` (57 vergelijkingen, 57 onbekenden). De initiële waarden in het `.mod`-bestand zijn de steady state bij `tax = 0`; `fsolve` convergeert vanuit daar naar de steady state bij elke parameterwaarde.

### Perfect foresight simulatie

Het model berekent een initiële steady state bij `tax = 0` en een terminale steady state bij `tax = 0.05`, en simuleert daarna de overgang over 200 perioden.

### Steady-state karakteristiek (tax = 0)

| Variabele | Waarde |
|-----------|--------|
| Y (output) | 1.94 |
| K (kapitaal) | 2.61 |
| R (rente) | 0.245 |
| C (consumptie) | 1.48 |
| CO2_a | 225 GtC |
| T_a | 1.47 °C |
| D (klimaatschade) | 10.1% van TFP |
| pp (pensioen) | 0.053 per gepensioneerde |

**Let op:** de rente is hoog (R ≈ 0,24) en de kapitaalvoorraad laag. In een OLG-model wordt de steady-state rente bepaald door de levenscyclusbesparingen (PAYG-pensioenen, depreciatie, voorkeuren) in plaats van door β alleen. Herkalibratie van `beta`, `delta_k`, `rho_a`, `chi` en `theta` is nodig voor realistischere waarden.

## Beleidsscenario's (par. 6 dissertatie)

| Scenario | Instrumente | Effect in het model |
|----------|-------------|---------------------|
| **Growth** (basis) | Puur fiscale instrumenten | Lage koolstofbelasting, basis investments |
| **Degrowth** | CO₂-reductie | Hoge koolstofbelasting (`tax`) verlaagt de uitstoot via het dirty energy-aandeel |
| **Regrowth** | Investering in vegetatie | Hogere `g_v` bouwt `C_v` op: koolstofvastlegging + nut |

De webapp implementeert deze scenario's als preset-knoppen en toont ook de consumptie van generatie 1 en 12 (levensloop) en het pensioen.

## Beperkingen (v3)

1. **Vereenvoudigd PAYG-pensioen**: wage-geindexeerd i.p.v. de volledige lag-gebaseerde formule (eq. 16).
2. **Reduce-vorm energiesector**: clean/dirty split is exogeen via de elasticiteit; de vier bronnen (clean, oil, gas, coal, eq. 6) en eindige reserves met extractiekosten (eq. 10) ontbreken. Eindige reserves vereisen overgangsdynamiek i.p.v. steady-state analyse.
3. **Exogeen landaandeel**: endogene landallocatie (par. 3.3.2.4) ontbreekt.
4. **Eén regio**: geen 18-regio/biomen structuur.
5. **Geen directe Hector-koppeling**: de klimaatmodule is Hector-geïnspireerd maar niet gekoppeld aan de Hector C++ code (bijlage A).
6. **Kalibratie**: de steady-state rente is hoog; herkalibratie is toekomstig werk.

## Toekomstige verbeteringen (v4)

- [ ] Volledige lag-gebaseerde PAYG-pensioenen (eq. 16)
- [ ] Vier energy bronnen met eindige reserves en extractiekosten (overgangsdynamiek)
- [ ] Endogene landallocatie tussen energy en ecologie
- [ ] 18 regio's/biomen zoals Kotlikoff et al. (2021)
- [ ] Directe Hector-koppeling via Python/R interface (bijlage A)
- [ ] Welfare analyse per generatie (zoals Kotlikoff et al.)
- [ ] Herkalibratie voor een realistische steady-state rente
