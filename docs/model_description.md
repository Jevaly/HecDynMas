# HecDynMas — Modeldocumentatie

## Overzicht

HecDynMas is een geïntegreerd macro-economisch/ecologisch model dat een Dynare DSGE-kern combineert met een Hector-geïnspireerde klimaatmodule.

## Modelstructuur

### 1. Huishoudens

Representatieve agent met log-utiliteit:

```
U = Σ beta^t * [ln(C_t) + chi * leisure_t]
```

- Euler vergelijking: `1/C_t = beta * (1+R_{t+1}) * 1/C_{t+1}`
- Arbeidsofferte: `W_t = chi * L_t^phi * C_t`

### 2. Finale Sector

Cobb-Douglas productie met energy als input:

```
Y_t = A_t * K_t^capital_share * L_t^(1-capital_share-eta_e) * E_t^eta_e
```

Factor vraag:
- Kapitaal: `R_t = capital_share * Y_t / K_t`
- Arbeid: `W_t = (1-capital_share-eta_e) * Y_t / L_t`

Kapitaalaccumulatie:

```
K_t = (1-delta_k)*K_{t-1} + I_{t-1}
```

### 3. Energy Sector

Total energy productie:

```
E_t = B_e * (s_e*K_t)^energy_capital_share * (s_e*L_t)^(1-energy_capital_share)
```

Clean/dirty split (door koolstofbelasting beïnvloed):

```
E_d,t = phi_0 * (1+tax_t)^(-elasticity_e) * E_t
E_c,t = E_t - E_d,t
```

### 4. Klimaatmodule

#### 4.1 Koolstofcyclus (driedelig)

CO2_a, CO2_u en CO2_l zijn afwijkingen ten opzichte van het pre-industriële niveau.

```
CO2_a,t = CO2_a,t-1 + kappa*E_d,t - phi_au*(CO2_a,t-1 - CO2_u,t-1) - delta_a*CO2_a,t-1
CO2_u,t = CO2_u,t-1 + phi_au*(CO2_a,t-1 - CO2_u,t-1) - phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_u*CO2_u,t-1
CO2_l,t = CO2_l,t-1 + phi_ul*(CO2_u,t-1 - CO2_l,t-1) - delta_l*CO2_l,t-1
```

#### 4.2 Temperatuur (tweeboks)

```
T_a,t = T_a,t-1 + eta_T*ln(1+CO2_a,t/CO2_pre) - lambda_a*T_a,t-1 + lambda_au*(T_d,t-1 - T_a,t-1)
T_d,t = T_d,t-1 + lambda_au*(T_a,t-1 - T_d,t-1) - lambda_d*T_d,t-1
```

#### 4.3 Damage Functie (Nordhaus DICE-stijl)

```
D_t = pi1*T_a,t^2 + pi2*T_a,t^4
A_t = (1 - D_t) * Z_t
```

### 5. Overheid

Gebalanceerde begroting met koolstofbelasting:

```
G_t = tax_t * E_d,t
```

## Koppeling Economie-Klimaat

De koppeling verloopt via drie kanalen:

1. **Emissies → CO2**: Dirty energy productie genereert emissies (`kappa*E_d`)
2. **CO2 → Temperatuur**: Hogere CO2-concentratie → hogere temperatuur
3. **Temperatuur → Damage → TFP**: Hogere temperatuur → hogere damage → lagere TFP → lagere output

De koolstofbelasting (`tax`) beïnvloedt de economie via:
- Direct: vermindert dirty energy share (`E_d` daalt)
- Indirect: lagere emissies → lagere CO2 → lagere temperatuur → lagere damage → hogere TFP

## Kalibratie

De parameters zijn gekalibreerd op:
- **Belgische data** (1995-2007) voor de economische parameters (analoog aan Jansen 2020)
- **DICE-2016R** voor de klimaatparameters (Nordhaus)
- **Hector/JGCRI** voor de koolstofcyclus structuur

Zie `data/belgium_calibration.csv` voor de volledige parameterlijst.

## Gebruik

### Dynare simulatie

```bash
cd model
octave --no-gui --eval "dynare('hecdynmas.mod')"
```

De steady state wordt stap voor stap berekend door `hecdynmas_steadystate.m`. Het script lost eerst de economische vergelijkingen op bij een gegeven TFP, daarna de lineaire koolstof- en temperatuurvergelijkingen, en itereert tot TFP en alle variabelen consistent zijn.

### Perfect foresight simulatie

Het model berekent een initiële steady state bij `tax=0` en een terminale steady state bij `tax=0.05`. Daarna wordt een perfect foresight simulatie over 200 perioden uitgevoerd met `perfect_foresight_setup` en `perfect_foresight_solver`. De koolstofbelasting is permanent 0.05 vanaf periode 1.

## Beperkingen (v1)

1. **Representatieve agent**: Geen OLG-structuur (in v2 toe te voegen)
2. **Vereenvoudigde energy sector**: Clean/dirty split is reduce-vorm, geen volwaardige factor allocatie
3. **Geen heterogene abilities**: Jansen's model heeft high/medium/low ability huishoudens
4. **Geen Hector-koppeling**: De klimaatmodule is Hector-geïnspireerd maar niet direct gekoppeld aan de Hector code

## Toekomstige verbeteringen (v2)

- [ ] Volledige OLG-structuur met 55 generaties (Kotlikoff-stijl)
- [ ] Heterogene abilities (high/medium/low) zoals Jansen (2020)
- [ ] Endogene factor allocatie in energy sector
- [ ] Directe Hector-koppeling via Python interface
- [ ] Kalibratie op Belgische macro-data
- [ ] Welfare analyse per generatie (zoals Kotlikoff et al.)
