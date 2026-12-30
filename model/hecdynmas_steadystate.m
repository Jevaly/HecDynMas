function [ys,out2,out3] = hecdynmas_steadystate(ys,exo,M_input,options_input)
global M_
ys = ys(:);
if nargin >= 3 && ~isempty(M_input)
  M = M_input;
else
  M = M_;
end
NumberOfParameters = M.param_nbr;
for ii = 1:NumberOfParameters
  if iscell(M.param_names)
    paramname = M.param_names{ii};
  else
    paramname = deblank(M.param_names(ii,:));
  end
  eval([paramname ' = M.params(' int2str(ii) ');']);
end
params = M.params;
check = 0;
tax = exo(1);
tfp = ys(10);
for iter = 1:1000
  [output,consumption,capital,labor,wage,rental,investment,government,government_v,energy,energy_clean,energy_dirty,transfer] = economic_steady_state(tfp,tax,beta,capital_share,eta_e,delta_k,chi,phi,B_e,energy_capital_share,s_e,phi_0,elasticity_e,land_elast,h_e,H_bar,tau_w,tau_k,tau_c,g_y,g_v,g_c);
  [co2_atm,co2_upper,co2_lower,temp_atm,temp_deep,damage,tfp_new,veg,detritus,soil] = climate_steady_state(energy_dirty,government_v,kappa,phi_au,phi_ul,delta_a,delta_u,delta_l,phi_aq,delta_v,delta_d,delta_s,phi_luc,conv_gv,h_e,H_bar,eta_T,lambda_a,lambda_d,lambda_au,CO2_pre,nu_d,T_star,Z_ref,Z);
  utility = log(consumption)-chi*labor^(1+phi)/(1+phi)+nu_veg*log(veg);
  ys_new = [output;consumption;capital;labor;wage;rental;investment;government;government_v;tfp_new;energy;energy_clean;energy_dirty;co2_atm;co2_upper;co2_lower;temp_atm;temp_deep;damage;veg;detritus;soil;utility;transfer];
  if any(~isfinite(ys_new)) || output <= 0 || consumption <= 0 || capital <= 0 || labor <= 0 || energy <= 0 || energy_clean < 0 || tfp_new <= 0 || veg <= 0
    check = 1;
    break;
  end
  fprintf('Steady-state iteratie %d: A = %.12f\n',iter,tfp_new);
  if max(abs(ys_new-ys)) < 1e-10
    ys = ys_new;
    break;
  end
  ys = ys_new;
  tfp = tfp_new;
  if iter == 1000
    check = 1;
  end
end
if nargout >= 3
  out2 = params;
  out3 = check;
elseif nargout == 2
  out2 = check;
end
end

function [output,consumption,capital,labor,wage,rental,investment,government,government_v,energy,energy_clean,energy_dirty,transfer] = economic_steady_state(tfp,tax,beta,capital_share,eta_e,delta_k,chi,phi,B_e,energy_capital_share,s_e,phi_0,elasticity_e,land_elast,h_e,H_bar,tau_w,tau_k,tau_c,g_y,g_v,g_c)
rental = (1/beta-1)/(1-tau_k);
capital_over_output = capital_share/rental;
alpha_k = capital_share+energy_capital_share*eta_e;
H_e = h_e*H_bar;
y_per_labor = (tfp*B_e^eta_e*H_e^(land_elast*eta_e)*s_e^eta_e*capital_over_output^alpha_k)^(1/(1-alpha_k));
g_total = g_y+g_v+g_c;
c_share = (1-g_total)-delta_k*capital_over_output;
labor_power = (1-capital_share-eta_e)*(1-tau_w)/(chi*(1+tau_c)*c_share);
if ~isfinite(labor_power) || labor_power <= 0 || c_share <= 0
  output = NaN;
  consumption = NaN;
  capital = NaN;
  labor = NaN;
  wage = NaN;
  rental = NaN;
  investment = NaN;
  government = NaN;
  government_v = NaN;
  energy = NaN;
  energy_clean = NaN;
  energy_dirty = NaN;
  transfer = NaN;
  return;
end
labor = labor_power^(1/(phi+1));
output = y_per_labor*labor;
capital = capital_over_output*output;
consumption = c_share*output;
investment = delta_k*capital;
government = g_total*output;
government_v = g_v*output;
wage = (1-capital_share-eta_e)*output/labor;
energy = B_e*H_e^land_elast*(s_e*capital)^energy_capital_share*(s_e*labor)^(1-energy_capital_share);
energy_dirty = phi_0*(1+tax)^(-elasticity_e)*energy;
energy_clean = energy-energy_dirty;
transfer = tau_w*wage*labor+tau_k*rental*capital+tau_c*consumption+tax*energy_dirty-government;
end

function [co2_atm,co2_upper,co2_lower,temp_atm,temp_deep,damage,tfp_new,veg,detritus,soil] = climate_steady_state(energy_dirty,government_v,kappa,phi_au,phi_ul,delta_a,delta_u,delta_l,phi_aq,delta_v,delta_d,delta_s,phi_luc,conv_gv,h_e,H_bar,eta_T,lambda_a,lambda_d,lambda_au,CO2_pre,nu_d,T_star,Z_ref,Z)
emissions = kappa*energy_dirty;
H_v = (1-h_e)*H_bar;
carbon_matrix = [phi_aq*H_v+phi_au+delta_a,-phi_au,0,0,0,0;
                 -phi_au,phi_au+phi_ul+delta_u,-phi_ul,0,0,0;
                 0,-phi_ul,phi_ul+delta_l,0,0,0;
                 -phi_aq*H_v,0,0,delta_v+phi_luc*h_e*H_bar,0,0;
                 0,0,0,-delta_v,delta_d,0;
                 0,0,0,0,-delta_d,delta_s];
carbon_rhs = [emissions;0;0;conv_gv*government_v;0;0];
carbon = carbon_matrix\carbon_rhs;
co2_atm = carbon(1);
co2_upper = carbon(2);
co2_lower = carbon(3);
veg = carbon(4);
detritus = carbon(5);
soil = carbon(6);
forcing = eta_T*log(1+co2_atm/CO2_pre);
temperature_matrix = [lambda_a+lambda_au,-lambda_au;
                      -lambda_au,lambda_au+lambda_d];
temperature = temperature_matrix\[forcing;0];
temp_atm = temperature(1);
temp_deep = temperature(2);
Z_current = 0.02+0.98*exp(-nu_d*(temp_atm-T_star)^2);
damage = 1-Z_current/Z_ref;
tfp_new = (1-damage)*Z;
end
