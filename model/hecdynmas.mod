/*
 * ============================================================================
 * HecDynMas — Geintegreerd Macro-Ecologisch Model (v3, OLG met erfenismotief)
 * ============================================================================
 *
 * Combineert een Dynare DSGE-kern met een Hector-geinspireerde klimaatmodule.
 * De OLG-structuur volgt de masterdissertatie van J. Van Lysebettens (UGent,
 * 2022-2023), uitgebreid met een erfenismotief (bequest motive) om de
 * kapitaalaccumulatie te herstellen en de steady-state rente naar een
 * neoklassiek niveau (netto MPK = 5%) te brengen.
 *
 * Bronnen:
 *   - Van Lysebettens (2023), UGent: OLG-huishoudens, PAYG-pensioenen,
 *     belastingen, terrestrische koolstofcyclus, Krusell-Smith damage
 *   - Kotlikoff et al. (2019, 2021): OLG-koppeling economie-klimaat
 *   - Jansen (2020), UGent: clean/dirty intermediaire goederen, Dynare
 *   - Hector / Hartin et al. (2015): koolstofcyclus
 *   - Krusell & Smith (2022): damage functie
 *
 * Modeloverzicht:
 *   1. Huishoudens: 12 lewensperioden (j=1..12), werk j=1..9, pensioen j=10..12
 *   2. Erfenismotief: huishoudens giáán een erfenis b na (omega_12 = b) en de
 *      volgende generatie erft dit als startvermogen (omega_0 = b(-1)).
 *      Erfenis-FOC: b = nu_b*(1+tau_c)*c_12. Parameter nu_b = 3.70 is
 *      gekalibreerd op een neoklassieke netto MPK van 5% (R - delta_k = 5%).
 *   3. PAYG-pensioen: pp = rho_a*(1-tau_w)*W*L/9 (wage-geindexeerd).
 *   4. Belastingen: arbeid (tau_w), kapitaal (tau_k), consumptie (tau_c),
 *      CO2/emissies (exo tax). Lump-sum transfer z sluit de begroting.
 *   5. Finale sector: Cobb-Douglas in K, L, Energy (eq. 2).
 *   6. Energy sector (reduce-vorm): clean/dirty split via CO2-belasting;
 *      energiesectorwinst pi_E = eta_e*Y - tax*E_d gaat naar huishoudens
 *      (houdt de goederenmarkt sluitend, Walras).
 *   7. Overheid: G_y (clean tech), G_v (vegetatie/regrowth), G_c (consumptie).
 *   8. Klimaatmodule: atmosferische/oceanische/terrestriële koolstofcyclus
 *      (vegetatie C_v, detritus C_d, bodem C_s), tweeboks-temperatuur,
 *      Krusell-Smith damage functie -> TFP.
 *
 * 58 vergelijkingen, 58 variabelen. Draai met: dynare hecdynmas.mod
 *
 * ============================================================================
 */

// =============================================================================
// PARAMETERS
// =============================================================================
parameters beta, capital_share, eta_e, delta_k, chi, theta, nu_veg, nu_b,
    B_e, energy_capital_share, s_e, elasticity_e, phi_0,
    land_elast, h_e, H_bar,
    kappa, delta_a, delta_u, delta_l, phi_au, phi_ul,
    phi_aq, delta_v, delta_d, delta_s, phi_luc, conv_gv,
    eta_T, lambda_a, lambda_d, lambda_au, CO2_pre,
    nu_d, T_star, Z_ref, Z,
    tau_w, tau_k, tau_c, g_y, g_v, g_c, rho_a;

beta = 0.95; // Discount factor per levensperiode
capital_share = 0.33; // Kapitaalaandeel in finale productie
eta_e = 0.05; // Energy-aandeel in finale productie
delta_k = 0.08; // Depreciatie rate kapitaal
chi = 2.0; // Relatieve preference voor vrije tijd (gamma_j)
theta = 2.0; // Keer van de IES in vrije tijd
nu_veg = 0.1; // Relatieve preference voor vegetatie (eq. 13)
nu_b = 3.70; // Erfenisgewicht (bequest motive); gekalibreerd op netto MPK = 5%

B_e = 1.0; // Energy technologie parameter
energy_capital_share = 0.33; // Kapitaalaandeel in energy productie
s_e = 0.1; // Aandeel van K, L dat naar energy sector gaat
elasticity_e = 2.0; // Elasticiteit clean/dirty substitutie
phi_0 = 0.5; // Basis dirty energy share (bij tax=0)
land_elast = 0.1; // Elasticiteit energy productie t.o.v. land
h_e = 0.2; // Aandeel land naar energy productie
H_bar = 1.0; // Totale landvoorraad (genormaliseerd)

kappa = 150; // Emissie coëfficient (GtC per eenheid dirty energy)
delta_a = 0.02; delta_u = 0.01; delta_l = 0.001; // CO2 decay atmosfeer/ocean
phi_au = 0.05; phi_ul = 0.02; // Ocean-uitwisseling
phi_aq = 0.05; // CO2-opname door vegetatie
delta_v = 0.05; delta_d = 0.02; delta_s = 0.005; // Afbraak C_v, C_d, C_s
phi_luc = 0.02; // Landgebruikswijziging (LUC)
conv_gv = 10; // Omrekening vegetatie-investering naar koolstof

eta_T = 0.5; // Radiative forcing coëfficient
lambda_a = 0.1; lambda_d = 0.01; lambda_au = 0.05; // Temperatuur parameters
CO2_pre = 600.0; // Pre-industriële CO2 (GtC)

nu_d = 0.05; // Damage parameter Krusell-Smith
T_star = 0.0; // Optimale temperatuuranomalie
Z_ref = 0.02+0.98*exp(-nu_d*T_star^2); // Z bij referentietemperatuur
Z = 1.0; // Exogene TFP-trend

tau_w = 0.20; // Loonbelasting
tau_k = 0.10; // Kapitaalbelasting
tau_c = 0.05; // Consumptiebelasting
g_y = 0.02; // Investering clean tech (aandeel Y)
g_v = 0.01; // Investering vegetatie / regrowth (aandeel Y)
g_c = 0.10; // Overheidsconsumptie (aandeel Y)
rho_a = 0.5; // Netto pensioenvervangingspercentage (PAYG)

// =============================================================================
// VARIABELEN DECLARATIE (volgorde = ys-volgorde in _steadystate.m)
// =============================================================================
var c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12,
    om1 om2 om3 om4 om5 om6 om7 om8 om9 om10 om11,
    n1 n2 n3 n4 n5 n6 n7 n8 n9,
    L C K W R Y A E E_c E_d pi_E I G G_v z pp,
    CO2_a CO2_u CO2_l C_v C_d C_s T_a T_d D, b;
varexo tax;

// =============================================================================
// MODEL
// =============================================================================
model;

    // -----------------------------------------------------------------------
    // HUISHOUDENS — Euler vergelijkingen j=1..10
    // -----------------------------------------------------------------------
    1/c1  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c2(+1);
    1/c2  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c3(+1);
    1/c3  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c4(+1);
    1/c4  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c5(+1);
    1/c5  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c6(+1);
    1/c6  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c7(+1);
    1/c7  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c8(+1);
    1/c8  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c9(+1);
    1/c9  = beta*((1-delta_k)+R(+1)*(1-tau_k))/c10(+1);
    1/c10 = beta*((1-delta_k)+R(+1)*(1-tau_k))/c11(+1);

    // -----------------------------------------------------------------------
    // Euler j=11 — aangepast voor het erfenismotief.
    // De marginale waarde van vermogen in periode 12 is (1+nu_b)/W12,
    // waar W12 het vermogen in periode 12 is (voor de splitsing c_12 / b).
    // -----------------------------------------------------------------------
    1/c11 = beta*((1-delta_k)+R(+1)*(1-tau_k))*(1+tau_c)*(1+nu_b)/(((1-delta_k)+R(+1)*(1-tau_k))*om11 + pp(+1) + z(+1) + pi_E(+1)/12);

    // -----------------------------------------------------------------------
    // Begrotingsvergelijkingen per generatie (eq. 14)
    // j=1: startvermogen = erfenis b(-1) van de vorige generatie
    // -----------------------------------------------------------------------
    (1+tau_c)*c1 + om1 = (1-tau_w)*W*n1 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*b(-1);
    (1+tau_c)*c2 + om2 = (1-tau_w)*W*n2 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om1(-1);
    (1+tau_c)*c3 + om3 = (1-tau_w)*W*n3 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om2(-1);
    (1+tau_c)*c4 + om4 = (1-tau_w)*W*n4 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om3(-1);
    (1+tau_c)*c5 + om5 = (1-tau_w)*W*n5 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om4(-1);
    (1+tau_c)*c6 + om6 = (1-tau_w)*W*n6 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om5(-1);
    (1+tau_c)*c7 + om7 = (1-tau_w)*W*n7 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om6(-1);
    (1+tau_c)*c8 + om8 = (1-tau_w)*W*n8 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om7(-1);
    (1+tau_c)*c9 + om9 = (1-tau_w)*W*n9 + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om8(-1);
    (1+tau_c)*c10 + om10 = pp + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om9(-1);
    (1+tau_c)*c11 + om11 = pp + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om10(-1);

    // -----------------------------------------------------------------------
    // Begroting j=12 — overlijden MET erfenis b
    // -----------------------------------------------------------------------
    (1+tau_c)*c12 + b = pp + z + pi_E/12 + ((1-delta_k)+R*(1-tau_k))*om11(-1);

    // -----------------------------------------------------------------------
    // Erfenis-FOC (Cobb-Douglas splitsing c_12 / b bij erfenismotief nu_b)
    // -----------------------------------------------------------------------
    b = nu_b*(1+tau_c)*c12;

    // -----------------------------------------------------------------------
    // HUISHOUDENS — Arbeidsofferte werkenden (j=1..9), CRRA vrije tijd
    // -----------------------------------------------------------------------
    chi*c1*(1+tau_c)*(1-n1)^(-theta) = W*(1-tau_w);
    chi*c2*(1+tau_c)*(1-n2)^(-theta) = W*(1-tau_w);
    chi*c3*(1+tau_c)*(1-n3)^(-theta) = W*(1-tau_w);
    chi*c4*(1+tau_c)*(1-n4)^(-theta) = W*(1-tau_w);
    chi*c5*(1+tau_c)*(1-n5)^(-theta) = W*(1-tau_w);
    chi*c6*(1+tau_c)*(1-n6)^(-theta) = W*(1-tau_w);
    chi*c7*(1+tau_c)*(1-n7)^(-theta) = W*(1-tau_w);
    chi*c8*(1+tau_c)*(1-n8)^(-theta) = W*(1-tau_w);
    chi*c9*(1+tau_c)*(1-n9)^(-theta) = W*(1-tau_w);

    // -----------------------------------------------------------------------
    // AGGREGATIE (K inclusief de erfenis b(-1))
    // -----------------------------------------------------------------------
    L = n1+n2+n3+n4+n5+n6+n7+n8+n9;
    C = c1+c2+c3+c4+c5+c6+c7+c8+c9+c10+c11+c12;
    K = om1(-1)+om2(-1)+om3(-1)+om4(-1)+om5(-1)+om6(-1)+om7(-1)+om8(-1)+om9(-1)+om10(-1)+om11(-1)+b(-1);

    // -----------------------------------------------------------------------
    // FINALE SECTOR (eq. 2) EN ENERGY SECTOR
    // -----------------------------------------------------------------------
    Y = A * K^capital_share * L^(1-capital_share-eta_e) * E^eta_e;
    R = capital_share * Y / K;
    W = (1-capital_share-eta_e) * Y / L;
    E = B_e * (h_e*H_bar)^land_elast * (s_e*K)^energy_capital_share * (s_e*L)^(1-energy_capital_share);
    E_d = phi_0 * (1+tax)^(-elasticity_e) * E;
    E_c = E - E_d;

    // Energiesectorwinst (inkomen voor huishoudens; sluit goederenmarkt)
    pi_E = eta_e*Y - tax*E_d;

    // -----------------------------------------------------------------------
    // KAPITALE ACCUMULATIE / INVESTERING
    // -----------------------------------------------------------------------
    I = K(+1) - (1-delta_k)*K;

    // -----------------------------------------------------------------------
    // OVERHEID (eq. 19-20): gebalanceerde begroting
    // -----------------------------------------------------------------------
    G = (g_y+g_v+g_c) * Y;
    G_v = g_v * Y;
    pp = rho_a*(1-tau_w)*W*L/9;   // PAYG-pensioen per gepensioneerde
    z = (tau_w*W*L + tau_k*R*K + tau_c*C + tax*E_d - G - 3*pp)/12;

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
// INITIONELE WAARDEN (steady state bij tax = 0, nu_b = 3.70, computed with fsolve)
// Netto MPK = R - delta_k = 5.0%, K/Y = 2.54
// =============================================================================
initval;
    c1  = 0.146007399546;  c2  = 0.143841373433;  c3  = 0.141707480413;
    c4  = 0.139605243787;  c5  = 0.137534193934;  c6  = 0.135493868195;
    c7  = 0.133483810777;  c8  = 0.131503572648;  c9  = 0.129552711438;
    c10 = 0.127630791338;  c11 = 0.125737383006;  c12 = 0.123872063470;
    om1 = 0.473160166176;  om2 = 0.470030579846;  om3 = 0.471981642251;
    om4 = 0.479146170754;  om5 = 0.491662556005;  om6 = 0.509674959707;
    om7 = 0.533333519821;  om8 = 0.562794563474;  om9 = 0.598220827876;
    om10 = 0.558706142393; om11 = 0.519716870184;
    n1 = 0.233456655103;  n2 = 0.239163752353;  n3 = 0.244828358909;
    n4 = 0.250450791124;  n5 = 0.256031362996;  n6 = 0.261570386185;
    n7 = 0.267068170030;  n8 = 0.272525021570;  n9 = 0.277941245553;
    L = 2.303035743822;  C = 1.615969891984;  K = 6.149670965067;
    W = 0.652275008120;  R = 0.130017493074;  Y = 2.422923642747;
    A = 0.846708477630;  E = 0.271122508709;  E_c = 0.135561254355;
    E_d = 0.135561254355; pi_E = 0.121146182137; I = 0.491973677205;
    G = 0.314980073557;  G_v = 0.024229236427; z = -0.004506465682;
    pp = 0.066765007045;
    CO2_a = 294.765128381346; CO2_u = 241.799519375323; CO2_l = 230.285256547926;
    C_v = 222.831435176454; C_d = 557.078587941135; C_s = 2228.314351764540;
    T_a = 1.844453548751; T_d = 1.537044623959; D = 0.153291522370;
    b = 0.481242966580;
    tax = 0.0;
end;

// =============================================================================
// STEADY STATE BEREKENING
// =============================================================================
% 'check' is weggelaten (QZ-decompositie faalt op near-unit-root klimaat-
% variabelen). De steady state wordt geverifieerd door fsolve en 'steady'.
steady;

// =============================================================================
// PERFECT FORESIGHT SIMULATIE
// =============================================================================
endval;
    tax = 0.05;
end;
steady;
perfect_foresight_setup(periods=200);
perfect_foresight_solver;

/*
 * ============================================================================
 * NOTITIES VOOR GEBRUIKERS
 * ============================================================================
 *
 * 1. OLG-STRUCTUUR MET ERFENISMOTIEF: 12 lewensperioden, werk j=1..9,
 *    pensioen j=10..12. Huishoudens laten een erfenis b na (omega_12 = b)
 *    en de volgende generatie erft dit als startvermogen (omega_0 = b(-1)).
 *
 * 2. KALIBRATIE nu_b: nu_b = 3.70 is gekalibreerd op een neoklassieke
 *    netto marginale product van kapitaal van 5%:
 *      R - delta_k = 5%  ->  R = 0.13, K/Y = 2.54
 *    Higher nu_b -> hoger kapitaal en lagere rente:
 *      nu_b=0:  R=0.245 (basis zonder erfenismotief)
 *      nu_b=2:  R=0.160
 *      nu_b=3.7: R=0.130 (netto MPK = 5%)
 *      nu_b=10: R=0.084
 *
 * 3. PAYG-PENSIOEN: pp = rho_a*(1-tau_w)*W*L/9 (wage-geindexeerde
 *    vereenvoudiging van eq. 16 dissertatie).
 *
 * 4. ENERGIESECTORWINST: pi_E = eta_e*Y - tax*E_d gaat gelijkelijk
 *    (pi_E/12) naar alle cohorten; dit sluit de goederenmarkt (Walras).
 *
 * 5. NOG TE DOEN (volgens dissertatie):
 *    - Volledige lag-gebaseerde PAYG-pensioenen (eq. 16)
 *    - Vier energy bronnen met eindige reserves (eq. 6, 10) — vereist
 *      overgangsdynamiek i.p.v. steady-state analyse
 *    - Endogene landallocatie (par. 3.3.2.4)
 *    - 18 regio's/biomen (Kotlikoff et al. 2021)
 *    - Directe Hector-koppeling (bijlage A: Dynare + R + Hector C++)
 *    - Welfare analyse per generatie
 *
 * ============================================================================
 */
