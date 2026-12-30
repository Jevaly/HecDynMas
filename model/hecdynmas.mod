/*
 * ============================================================================
 * HecDynMas — Geintegreerd Macro-Ecologisch Model (v2)
 * ============================================================================
 *
 * Combineert een Dynare DSGE-kern met een Hector-geinspireerde klimaatmodule,
 * volgens de structuur van de masterdissertatie van J. Van Lysebettens (UGent,
 * 2022-2023): "Macroeconomic and welfare effects of alternative policies to
 * reduce CO2 emissions in a quantitative macro model".
 *
 * Bronnen:
 *   - Van Lysebettens (2023), UGent: modelopzet, OLG-inspiratie, beleidsscenario's
 *   - Kotlikoff et al. (2019, 2021): clean/dirty energie, CO2-belasting, OLG
 *   - Jansen (2020), UGent: clean/dirty intermediaire goederen, Dynare-implementatie
 *   - Hector / Hartin et al. (2015): koolstofcyclus (atmosfeer, land, ocean)
 *   - Krusell & Smith (2022): damage functie van de regionale temperatuur
 *
 * Modeloverzicht:
 *   1. Huishoudens: log-consumptie, arbeidsofferte en vegetatie-welzijn
 *      (nu_veg * ln C_v, eq. 13 dissertatie)
 *   2. Belastingen: arbeid (tau_w), kapitaal (tau_k), consumptie (tau_c) en
 *      CO2/emissies (exo tax, eq. 14 en 19 dissertatie)
 *   3. Finale sector: Cobb-Douglas in K, L, Energy (eq. 2)
 *   4. Energy sector: clean energy gebruikt land H (eq. 7); dirty energy-aandeel
 *      daalt met de koolstofbelasting; landcompetitie met de ecologie
 *   5. Overheid: productieve investments in clean tech (G_y) en vegetatie
 *      (G_v, "regrowth"), consumptie (G_c) en lump-sum transfers z die de
 *      begroting sluiten (eq. 19-20)
 *   6. Klimaatmodule:
 *      - Atmosferische en oceanische koolstofcyclus
 *      - Terrestrische cyclus met drie pools: vegetatie (C_v), detritus (C_d)
 *        en bodem (C_s), incl. CO2-opname door land en landgebruik (eq. 1)
 *      - Tweeboks-temperatuursmodel
 *      - Krusell-Smith damage functie -> TFP (eq. 11-12)
 *
 * Beleidsscenario's (webapp): Growth (basis), Degrowth (hoge CO2-belasting),
 * Regrowth (hoge vegetatie-investering g_v).
 *
 * Alle variabelen in levels. Non-lineair model.
 * Draai met: dynare hecdynmas.mod
 *
 * ============================================================================
 */

// =============================================================================
// PREFERENTIE- EN TECHNOLOGIEPARAMETERS
// =============================================================================
parameters beta, capital_share, eta_e, delta_k, chi, phi, nu_veg,
    B_e, energy_capital_share, s_e, elasticity_e, phi_0,
    land_elast, h_e, H_bar,
    kappa, delta_a, delta_u, delta_l, phi_au, phi_ul,
    phi_aq, delta_v, delta_d, delta_s, phi_luc, conv_gv,
    eta_T, lambda_a, lambda_d, lambda_au, CO2_pre,
    nu_d, T_star, Z_ref, Z,
    tau_w, tau_k, tau_c, g_y, g_v, g_c;

beta = 0.95; // Discount factor (jaarlijks)
capital_share = 0.33; // Kapitaalaandeel in finale productie
eta_e = 0.05; // Energy-aandeel in finale productie
delta_k = 0.08; // Depreciatie rate kapitaal
chi = 2.0; // Leisure/arbeid parameter in utility
phi = 1.0; // Keer van de Frisch elasticiteit arbeid
nu_veg = 0.1; // Relatief preference voor vegetatie (eq. 13)

// =============================================================================
// ENERGY SECTOR EN LAND PARAMETERS
// =============================================================================
B_e = 1.0; // Energy technologie parameter
energy_capital_share = 0.33; // Kapitaalaandeel in energy productie
s_e = 0.1; // Aandeel van K, L dat naar energy sector gaat
elasticity_e = 2.0; // Elasticiteit clean/dirty substitutie
phi_0 = 0.5; // Basis dirty energy share (bij tax=0)
land_elast = 0.1; // Elasticiteit van energy productie t.o.v. land
h_e = 0.2; // Aandeel van het land dat naar energy productie gaat
H_bar = 1.0; // Totale landvoorraad (genormaliseerd)

// =============================================================================
// EMISSIE- EN KOOLSTOFCYCUS PARAMETERS
// =============================================================================
kappa = 150; // Emissie coëfficient (GtC per eenheid dirty energy)
delta_a = 0.02; // Atmosferisch CO2 decay
delta_u = 0.01; // Upper ocean CO2 decay
delta_l = 0.001; // Lower ocean CO2 decay
phi_au = 0.05; // Uitwisseling atmosfeer <-> upper ocean
phi_ul = 0.02; // Uitwisseling upper <-> lower ocean

// Terrestrische koolstofcyclus (Hector-achtige landpools, eq. 1)
phi_aq = 0.05; // CO2-opname door vegetatie per eenheid atmosferisch CO2
delta_v = 0.05; // Afbraak vegetatie-koolstof
delta_d = 0.02; // Afbraak detritus-koolstof
delta_s = 0.005; // Afbraak bodem-koolstof
phi_luc = 0.02; // Landgebruikswijziging door energy-land (LUC)
conv_gv = 10; // Omrekening overheidsinvestering vegetatie naar koolstof

// =============================================================================
// TEMPERATUUR PARAMETERS
// =============================================================================
eta_T = 0.5; // Radiative forcing coëfficient
lambda_a = 0.1; // Atmosferisch temperatuur decay
lambda_d = 0.01; // Diepe ocean temperatuur decay
lambda_au = 0.05; // Warmte-uitwisseling atmosfeer <-> diep ocean
CO2_pre = 600.0; // Pre-industriële CO2 (GtC)

// =============================================================================
// DAMAGE FUNCTIE (Krusell & Smith 2022, eq. 11-12)
// =============================================================================
nu_d = 0.05; // Damage parameter: Z = 0.02 + 0.98*exp(-nu_d*(T-T_star)^2)
T_star = 0.0; // Optimale temperatuuranomalie
Z_ref = 0.02+0.98*exp(-nu_d*T_star^2); // Z bij de referentietemperatuur (1900)
Z = 1.0; // Exogene TFP-trend

// =============================================================================
// OVERHEIDSPARAMETERS (eq. 19-20)
// =============================================================================
tau_w = 0.20; // Loonbelasting (werknemer)
tau_k = 0.10; // Kapitaalbelasting
tau_c = 0.05; // Consumptiebelasting
g_y = 0.02; // Productieve investment in clean tech (aandeel van Y)
g_v = 0.01; // Productieve investment in vegetatie ("regrowth", aandeel van Y)
g_c = 0.10; // Overheidsconsumptie (aandeel van Y)

// =============================================================================
// VARIABELEN DECLARATIE
// =============================================================================
var Y C K L W R I G G_v A E E_c E_d CO2_a CO2_u CO2_l T_a T_d D C_v C_d C_s U z;
varexo tax;

// =============================================================================
// MODEL
// =============================================================================
model;

    // -----------------------------------------------------------------------
    // HUISHOUDENS
    // -----------------------------------------------------------------------
    // Euler vergelijking met kapitaalbelasting (log utility)
    1/C = beta * (1 + R(+1)*(1-tau_k)) * (1/C(+1));

    // Arbeidsofferte met loon- en consumptiebelasting
    W*(1-tau_w) = chi * L^phi * C * (1+tau_c);

    // Periode-nut inclusief vegetatie-welzijn (eq. 13, representative agent)
    U = log(C) - chi*L^(1+phi)/(1+phi) + nu_veg*log(C_v);

    // -----------------------------------------------------------------------
    // FINALE SECTOR (eq. 2)
    // -----------------------------------------------------------------------
    Y = A * K^capital_share * L^(1-capital_share-eta_e) * E^eta_e;

    // Kapitaal vraag (bruto huurprijs = marginale product)
    R = capital_share * Y / K;

    // Arbeid vraag (loon = marginale product)
    W = (1-capital_share-eta_e) * Y / L;

    // -----------------------------------------------------------------------
    // ENERGY SECTOR EN LAND (eq. 6-7, reduce-vorm)
    // -----------------------------------------------------------------------
    // Total energy productie uit K, L en energy-land H_e = h_e*H_bar
    E = B_e * (h_e*H_bar)^land_elast * (s_e*K)^energy_capital_share * (s_e*L)^(1-energy_capital_share);

    // Dirty energy share: daalt met koolstofbelasting
    E_d = phi_0 * (1+tax)^(-elasticity_e) * E;

    // Clean energy = total energy - dirty energy
    E_c = E - E_d;

    // -----------------------------------------------------------------------
    // KAPITAAL ACCUMULATIE EN HULDBRONBEPERKING
    // -----------------------------------------------------------------------
    K = (1-delta_k) * K(-1) + I(-1);
    Y = C + I + G;

    // -----------------------------------------------------------------------
    // OVERHEID (gebalanceerde begroting, eq. 19-20)
    // -----------------------------------------------------------------------
    // Totale overheids-bestedingen: clean tech + vegetatie + consumptie
    G = (g_y+g_v+g_c) * Y;

    // Investering in vegetatie ("regrowth" instrument)
    G_v = g_v * Y;

    // Lump-sum transfer sluit de begroting: inkomsten - bestedingen
    z = tau_w*W*L + tau_k*R*K + tau_c*C + tax*E_d - G;

    // -----------------------------------------------------------------------
    // KLIMAATMODULE — Atmosferische en oceanische koolstofcyclus
    // -----------------------------------------------------------------------
    CO2_a = CO2_a(-1) + kappa*E_d - phi_aq*(1-h_e)*H_bar*CO2_a(-1) - phi_au*(CO2_a(-1) - CO2_u(-1)) - delta_a*CO2_a(-1);
    CO2_u = CO2_u(-1) + phi_au*(CO2_a(-1) - CO2_u(-1)) - phi_ul*(CO2_u(-1) - CO2_l(-1)) - delta_u*CO2_u(-1);
    CO2_l = CO2_l(-1) + phi_ul*(CO2_u(-1) - CO2_l(-1)) - delta_l*CO2_l(-1);

    // -----------------------------------------------------------------------
    // KLIMAATMODULE — Terrestrische cyclus: vegetatie, detritus, bodem (eq. 1)
    // -----------------------------------------------------------------------
    C_v = C_v(-1) + phi_aq*(1-h_e)*H_bar*CO2_a(-1) - delta_v*C_v(-1) - phi_luc*h_e*H_bar*C_v(-1) + conv_gv*G_v;
    C_d = C_d(-1) + delta_v*C_v(-1) - delta_d*C_d(-1);
    C_s = C_s(-1) + delta_d*C_d(-1) - delta_s*C_s(-1);

    // -----------------------------------------------------------------------
    // KLIMAATMODULE — Temperatuur (tweeboks)
    // -----------------------------------------------------------------------
    T_a = T_a(-1) + eta_T*log(1+CO2_a/CO2_pre) - lambda_a*T_a(-1) + lambda_au*(T_d(-1) - T_a(-1));
    T_d = T_d(-1) + lambda_au*(T_a(-1) - T_d(-1)) - lambda_d*T_d(-1);

    // -----------------------------------------------------------------------
    // DAMAGE FUNCTIE EN TFP (Krusell & Smith, eq. 11-12)
    // -----------------------------------------------------------------------
    D = 1 - (0.02 + 0.98*exp(-nu_d*(T_a-T_star)^2)) / Z_ref;
    A = (1 - D) * Z;

end;

// =============================================================================
// INITIONELE WAARDEN (steady state bij tax = 0, berekend met
// hecdynmas_steadystate.m)
// =============================================================================
initval;
    Y   = 1.4350025994;
    C   = 0.6006346880;
    K   = 8.0977196684;
    L   = 0.7511943793;
    W   = 1.1843826793;
    R   = 0.0584795322;
    I   = 0.6478175735;
    G   = 0.1865503379;
    G_v = 0.0143500260;
    A   = 0.9479724184;
    E   = 0.1401576361;
    E_c = 0.0700788180;
    E_d = 0.0700788180;
    CO2_a = 152.3797629036;
    CO2_u = 124.9990242568;
    CO2_l = 119.0466897684;
    T_a   = 1.0445148236;
    T_d   = 0.8704290197;
    D     = 0.0520275816;
    C_v   = 115.5313106682;
    C_d   = 288.8282766705;
    C_s   = 1155.3131066818;
    U     = -0.5991072069;
    z     = 0.0687768046;
    tax   = 0.0;
end;

// =============================================================================
// STEADY STATE BEREKENING EN CONTROLE
// =============================================================================
steady;
check;

// =============================================================================
// PERFECT FORESIGHT SIMULATIE
// =============================================================================
endval;
    tax = 0.05;
end;
steady;
perfect_foresight_setup(periods=200);
perfect_foresight_solver;

// =============================================================================
// CALIBRATIE (optioneel)
// =============================================================================
// estimated_params;
//     capital_share, 0.33;
//     beta, 0.95;
//     delta_k, 0.08;
//     kappa, 150;
//     nu_d, 0.05;
// end;
// estimated_params_bounds;
//     capital_share, [0.2, 0.5];
//     beta, [0.95, 0.999];
//     delta_k, [0.05, 0.15];
//     kappa, [10, 300];
//     nu_d, [0.001, 0.2];
// end;

/*
 * ============================================================================
 * NOTITIES VOOR GEBRUIKERS
 * ============================================================================
 *
 * 1. DIT IS VERSIE v2. De economische kern blijft een representatieve agent;
 *    de klimaaten overheidsmodules zijn uitgebreid volgens de dissertatie.
 *
 * 2. VERDER UITTEBREIDING (volgens dissertatie):
 *    - Volledige OLG-structuur: 12 levensperioden, pensionering na periode 9
 *      (leeftijd 65), PAYG-pensioenen (eq. 15-18)
 *    - Vier energy bronnen: clean S, oil O, gas G en coal C (eq. 6), met
 *      eindige reserves en stijgende extractiekosten (eq. 10). Let op: eindige
 *      reserves hebben alleen een steady state met nul dirty extractie, dus
 *      dit vraagt overgangsdynamiek i.p.v. steady-state analyse.
 *    - Endogene landallocatie tussen energy en ecologie (par. 3.3.2.4)
 *    - Asymmetrische damage functie met nu+ en nu- (eq. 11)
 *    - 18 regio's/biomen zoals Kotlikoff et al. (2021)
 *    - Directe Hector-koppeling (C++ via R-wrapper, zoals bijlage A)
 *
 * 3. KOOLSTOFCYCUS, LANDPOOLS EN TEMPERATUUR ZIJN IN LEVELS (niet
 *    log-linearized), omdat het near-unit-root processen zijn.
 *
 * 4. DE STEADY STATE HEEFT POSITIEVE EMISSIES, DAARMEE POSITIEVE CO2-EN
 *    TEMPERATUURWAARDEN EN KLIMAATSCHADE (D > 0). Dit is intentional.
 *
 * 5. OM EEN KOOLSTOFBELASTING OF REGROWTH-SCHOK TE SIMULEREN:
 *    - Koolstofbelasting: pad van exogene variabele `tax`
 *    - Regrowth: hoger parameter g_v (investering in vegetatie)
 *
 * ============================================================================
 */
