/*
 * ============================================================================
 * HecDynMas — Geintegreerd Macro-Ecologisch Model (v1)
 * ============================================================================
 *
 * Combineert een Dynare DSGE-kern met een Hector-geinspireerde klimaatmodule.
 *
 * Bronnen:
 *   - Jansen (2020), UGent: clean/dirty intermediaire goederen, Dynare-implementatie
 *   - Kotlikoff et al. (2021): OLG-koppeling economie-klimaat, carbon tax
 *   - Hector (JGCRI): vereenvoudigde koolstofcyclus en temperatuursmodel
 *
 * Modeloverzicht:
 *   1. Huishoudens: representatieve agent, log-utiliteit, arbeid offering
 *   2. Finale sector: Cobb-Douglas in K, L, Energy
 *   3. Energy sector: produceert E uit K, L; clean/dirty split via koolstofbelasting
 *   4. Klimaatmodule:
 *      - Driedelige koolstofcyclus (atmosfeer, upper ocean, lower ocean)
 *      - Tweeboks-temperatuursmodel
 *      - Nordhaus DICE-achtige damage functie -> TFP
 *   5. Overheid: koolstofbelasting per eenheid dirty energy, gebalanceerde begroting
 *
 * Alle variabelen in levels. Non-lineair model.
 * Draai met: dynare hecdynmas.mod
 *
 * ============================================================================
 */

// =============================================================================
// PREFERENTIE- EN TECHNOLOGIEPARAMETERS
// =============================================================================
parameters beta, alpha, eta_e, delta_k, chi, phi,
    B_e, alpha_i, s_e, elasticity_e, phi_0,
    kappa, delta_a, delta_u, delta_l, phi_au, phi_ul,
    eta_T, lambda_a, lambda_d, lambda_au, CO2_pre,
    pi1, pi2, Z;

beta        = 0.99      // Discount factor (jaarlijks)
alpha       = 0.33      // Kapitaalaandeel in finale productie
eta_e       = 0.05      // Energy-aandeel in finale productie
delta_k     = 0.08      // Depreciatie rate kapitaal
chi         = 2.0       // Leisure parameter in utility
phi         = 1.0       // Frisch elasticiteit arbeid

// =============================================================================
// ENERGY SECTOR PARAMETERS
// =============================================================================
B_e         = 1.0       // Energy technologie parameter
alpha_i     = 0.33      // Kapitaalaandeel in energy productie
s_e         = 0.1       // Aandeel van K, L dat naar energy sector gaat
elasticity_e     = 2.0       // Elasticiteit clean/dirty substitutie
phi_0       = 0.5       // Basis dirty energy share (bij tax=0)

// =============================================================================
// EMISSIE- EN KOOLSTOFCYCUS PARAMETERS
// =============================================================================
kappa       = 0.02      // Emissie coëfficient (GtC per eenheid dirty energy)
delta_a     = 0.02      // Atmosferisch CO2 decay
delta_u     = 0.01      // Upper ocean CO2 decay
delta_l     = 0.001     // Lower ocean CO2 decay
phi_au      = 0.05      // Uitwisseling atmosfeer <-> upper ocean
phi_ul      = 0.02      // Uitwisseling upper <-> lower ocean

// =============================================================================
// TEMPERATUUR PARAMETERS
// =============================================================================
eta_T       = 0.5       // Radiative forcing coëfficient
lambda_a    = 0.1       // Atmosferisch temperatuur decay
lambda_d    = 0.01      // Diepe ocean temperatuur decay
lambda_au   = 0.05      // Warmte-uitwisseling atmosfeer <-> diep ocean
CO2_pre     = 600.0     // Pre-industriële CO2 (GtC)

// =============================================================================
// DAMAGE FUNCTIE PARAMETERS (Nordhaus DICE-stijl)
// =============================================================================
pi1         = 0.0       // Lineaire damage term
pi2         = 0.00236   // Kwadratische damage term
Z           = 1.0       // Exogene TFP

// =============================================================================
// VARIABELEN DECLARATIE
// =============================================================================
var Y C K L W R I G A E E_c E_d CO2_a CO2_u CO2_l T_a T_d D;
varexo tax;

// =============================================================================
// MODEL
// =============================================================================
model;

    // -----------------------------------------------------------------------
    // HUISHOUDENS
    // -----------------------------------------------------------------------
    // Euler vergelijking (log utility)
    1/C = beta * (1 + R(+1)) * (1/C(+1));

    // Arbeidsofferte: MRS(leisure, consumption) = reëel loon
    W = chi * L^phi * C;

    // -----------------------------------------------------------------------
    // FINALE SECTOR
    // -----------------------------------------------------------------------
    // Cobb-Douglas productie: Y = A * K^alpha * L^(1-alpha-eta_e) * E^eta_e
    Y = A * K^alpha * L^(1-alpha-eta_e) * E^eta_e;

    // Kapitaal vraag (marginal product = rental rate)
    R = alpha * Y / K;

    // Arbeid vraag (marginal product = loon)
    W = (1-alpha-eta_e) * Y / L;

    // -----------------------------------------------------------------------
    // ENERGY SECTOR
    // -----------------------------------------------------------------------
    // Total energy productie uit K en L
    E = B_e * (s_e*K)^alpha_i * (s_e*L)^(1-alpha_i);

    // Dirty energy share: daalt met koolstofbelasting
    E_d = phi_0 * (1+tax)^(-elasticity_e) * E;

    // Clean energy = total energy - dirty energy
    E_c = E - E_d;

    // -----------------------------------------------------------------------
    // KAPITAAL ACCUMULATIE EN HULDBRONBEPERKING
    // -----------------------------------------------------------------------
    K(+1) = (1-delta_k) * K + I;
    Y = C + I + G;

    // -----------------------------------------------------------------------
    // OVERHEID (gebalanceerde begroting)
    // -----------------------------------------------------------------------
    // Koolstofbelasting inkomsten = overheidsconsumptie
    G = tax * E_d;

    // -----------------------------------------------------------------------
    // KLIMAATMODULE — Koolstofcyclus (driedelig)
    // -----------------------------------------------------------------------
    CO2_a = CO2_a(-1) + kappa*E_d - phi_au*(CO2_a(-1) - CO2_u(-1)) - delta_a*CO2_a(-1);
    CO2_u = CO2_u(-1) + phi_au*(CO2_a(-1) - CO2_u(-1)) - phi_ul*(CO2_u(-1) - CO2_l(-1)) - delta_u*CO2_u(-1);
    CO2_l = CO2_l(-1) + phi_ul*(CO2_u(-1) - CO2_l(-1)) - delta_l*CO2_l(-1);

    // -----------------------------------------------------------------------
    // KLIMAATMODULE — Temperatuur (tweeboks)
    // -----------------------------------------------------------------------
    T_a = T_a(-1) + eta_T * log(CO2_a/CO2_pre) - lambda_a*T_a(-1) + lambda_au*(T_d(-1) - T_a(-1));
    T_d = T_d(-1) + lambda_au*(T_a(-1) - T_d(-1)) - lambda_d*T_d(-1);

    // -----------------------------------------------------------------------
    // DAMAGE FUNCTIE EN TFP
    // -----------------------------------------------------------------------
    D = pi1 * T_a^2 + pi2 * T_a^4;
    A = (1 - D) * Z;

end;

// =============================================================================
// INITIONELE WAARDEN (startpunt voor steady state berekening)
// =============================================================================
initval;
    Y   = 1.0;
    C   = 0.75;
    I   = 0.15;
    G   = 0.10;
    K   = 3.0;
    L   = 1.0;
    W   = 0.62;
    R   = 0.05;
    A   = 1.0;
    E   = 0.1;
    E_c = 0.05;
    E_d = 0.05;
    CO2_a   = 600.0;
    CO2_u   = 300.0;
    CO2_l   = 1200.0;
    T_a     = 0.0;
    T_d     = 0.0;
    D       = 0.0;
    tax = 0.0;
end;

// =============================================================================
// STEADY STATE BEREKENING EN CONTROLE
// =============================================================================
steady;
check;

// =============================================================================
// PERFECT FORESIGHT SIMULATIE (optioneel)
// =============================================================================
// Om een koolstofbelasting shock te simuleren:
// 1. Definieer het exogene pad van `tax` (bv. via een aside bestand)
// 2. Gebruik: simul(periods=200);
//
// Voorbeeld: permanente shock van tax=0 naar tax=0.05 bij t=1
// simul(periods=200);

// =============================================================================
// CALIBRATIE (optioneel)
// =============================================================================
// estimated_params;
//     alpha, 0.33;
//     beta, 0.99;
//     delta_k, 0.08;
//     kappa, 0.02;
//     pi2, 0.00236;
// end;
// estimated_params_bounds;
//     alpha, [0.2, 0.5];
//     beta, [0.95, 0.999];
//     delta_k, [0.05, 0.15];
//     kappa, [0.001, 0.1];
//     pi2, [0.001, 0.005];
// end;

/*
 * ============================================================================
 * NOTITIES VOOR GEBRUIKERS
 * ============================================================================
 *
 * 1. DIT IS EEN VEREENVOUDIGD MODEL (v1). Het is een startpunt.
 *
 * 2. VERBOETERINGEN VOOR V2:
 *    - Endogeniseer clean/dirty split via volwaardige energy sector
 *      met factor allocatie (K_c, K_d, L_c, L_d)
 *    - Voeg OLG-structuur toe (meerdere generaties) analoog aan Jansen (2020)
 *    - Koppel aan Hector via Python interface voor volledige klimaatdynamic
 *    - Voeg heterogene abilities toe (high/medium/low) zoals in Jansen
 *
 * 3. KOOLSTOFCYCUS EN TEMPERATUUR ZIJN IN LEVELS (niet log-linearized),
 *    omdat het near-unit-root processen zijn. Consistent met DICE-achtige modellen.
 *
 * 4. DE STEADY STATE HEEFT POSITIEVE EMISSIES, DAARMEE POSITIEVE CO2-EN
 *    TEMPERATUURWAARDEN. Dit is intentional.
 *
 * 5. OM EEN KOOLSTOFBELASTING SHOCK TE SIMULEREN:
 *    - Definieer het pad van `tax` als exogeen proces
 *    - Gebruik `simul` met het gewenste pad
 *
 * ============================================================================
 */
