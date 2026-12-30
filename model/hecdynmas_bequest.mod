/*
 * ============================================================================
 * HecDynMas — OLG-model MET ERFENISMOTIEF (bequest variant)
 * ============================================================================
 *
 * Variant van hecdynmas.mod (v3) met een erfenismotief (bequest motive).
 * Huishoudens waarderen een erfenis b bij overlijden; de erfenis gaat naar de
 * volgende generatie als startvermogen (intergenerationele koppeling).
 *
 * Doel: de structurele lage kapitaalaccumulatie en hoge rente van v3 te
 * herstellen (zie structuuronderzoek). Het erfenismotief verhoogt sparen,
 * waardoor K toeneemt en de steady-state rente daalt.
 *
 * Modelverschillen t.o.v. v3:
 *   - Extra variabele b (erfenis), met erfenis-FOC: b = nu_b*(1+tau_c)*c_12
 *   - omega_0 = b (startvermogen = erfenis van de vorige generatie)
 *   - omega_12 = b (overlijden mét erfenis i.p.v. omega_12 = 0)
 *   - Euler j=11 aangepast voor het erfenismotief
 *   - Kapitaalaggregatie K inclusief de erfenis b(-1)
 *
 * 58 vergelijkingen, 58 variabelen. Draai met: dynare hecdynmas_bequest.mod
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
nu_b = 2.0; // Erfenisgewicht in het nut (bequest motive)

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
    // waar W12 het vermogen in periode 12 is (vóór de splitsing c_12/b).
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
    // Begroting j=12 — overlijden MET erfenis b (i.p.v. omega_12 = 0)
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
// INITIONELE WAARDEN (steady state bij tax = 0, nu_b = 2, computed with fsolve)
// =============================================================================
initval;
    c1  = 0.123441382557;  c2  = 0.124812065912;  c3  = 0.126197969226;
    c4  = 0.127599261501;  c5  = 0.129016113615;  c6  = 0.130448698343;
    c7  = 0.131897190378;  c8  = 0.133361766354;  c9  = 0.134842604867;
    c10 = 0.136339886493;  c11 = 0.137853793816;  c12 = 0.139384511446;
    om1 = 0.318464545248;  om2 = 0.342473976130;  om3 = 0.364596497521;
    om4 = 0.384683644787;  om5 = 0.402577164068;  om6 = 0.418108380304;
    om7 = 0.431097524599;  om8 = 0.441353018285;  om9 = 0.448670710919;
    om10 = 0.401417047914; om11 = 0.349534430547;
    n1 = 0.269638693877;  n2 = 0.265594951131;  n3 = 0.261528819664;
    n4 = 0.257440175518;  n5 = 0.253328894048;  n6 = 0.249194849921;
    n7 = 0.245037917107;  n8 = 0.240857968881;  n9 = 0.236654877814;
    L = 2.279277147960;  C = 1.575195244507;  K = 4.595684414358;
    W = 0.607455644296;  R = 0.160355463107;  Y = 2.233160916845;
    A = 0.869140717803;  E = 0.244569697411;  E_c = 0.122284848706;
    E_d = 0.122284848706; pi_E = 0.111658045842; I = 0.367654753149;
    G = 0.290310919190;  G_v = 0.022331609168; z = -0.003796071845;
    pp = 0.061535989709;
    CO2_a = 265.896839767737; CO2_u = 218.118501371972; CO2_l = 207.731906068544;
    C_v = 201.096105229519; C_d = 502.740263073796; C_s = 2010.961052295186;
    T_a = 1.693089801141; T_d = 1.410908167618; D = 0.130859282197;
    b = 0.292707474036;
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
 * NOTITIES (bequest variant)
 * ============================================================================
 * 1. nu_b = 0 reproduceert exact het basis-model v3 (geen erfenismotief).
 * 2. Higher nu_b -> hoger kapitaal en lagere steady-state rente:
 *      nu_b=2:  R ~ 0.16, K/Y ~ 2.06
 *      nu_b=5:  R ~ 0.12, K/Y ~ 2.87
 *      nu_b=10: R ~ 0.08, K/Y ~ 3.95
 * 3. De erfenis b wordt overgedragen aan de volgende generatie als
 *    startvermogen (intergenerationele koppeling, b(-1) in de j=1-begroting
 *    en in de kapitaalaggregatie).
 * 4. Dit is een MODELVARIANT die afwijkt van de dissertatie-specificatie
 *    (die geen erfenismotief heeft: omega_0 = omega_12 = 0).
 *
 * ============================================================================
 */
