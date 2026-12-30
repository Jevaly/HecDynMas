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
r_over_share = (1/beta-1)/capital_share;
if tax ~= 0 || r_over_share <= delta_k
  check = 1;
else
  tfp = ys(9);
  for iter = 1:1000
    [output,consumption,capital,labor,wage,rental,investment,government,energy,energy_clean,energy_dirty] = economic_steady_state(tfp,beta,capital_share,eta_e,delta_k,chi,phi,B_e,energy_capital_share,s_e,phi_0);
    [co2_atm,co2_upper,co2_lower,temp_atm,temp_deep,damage,tfp_new] = climate_steady_state(energy_dirty,kappa,phi_au,phi_ul,delta_a,delta_u,delta_l,eta_T,lambda_a,lambda_d,lambda_au,CO2_pre,pi1,pi2,Z);
    ys_new = [output;consumption;capital;labor;wage;rental;investment;government;tfp_new;energy;energy_clean;energy_dirty;co2_atm;co2_upper;co2_lower;temp_atm;temp_deep;damage];
    if any(~isfinite(ys_new)) || output <= 0 || consumption <= 0 || capital <= 0 || labor <= 0 || energy <= 0 || tfp_new <= 0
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
end
if nargout >= 3
  out2 = params;
  out3 = check;
elseif nargout == 2
  out2 = check;
end
end

function [output,consumption,capital,labor,wage,rental,investment,government,energy,energy_clean,energy_dirty] = economic_steady_state(tfp,beta,capital_share,eta_e,delta_k,chi,phi,B_e,energy_capital_share,s_e,phi_0)
rental = 1/beta-1;
r_over_share = rental/capital_share;
labor_power = (1-capital_share-eta_e)*r_over_share/(chi*(r_over_share-delta_k));
labor = labor_power^(1/(phi+1));
a = 1-capital_share-energy_capital_share*eta_e;
kappa_k = (tfp*capital_share/rental*(B_e*s_e)^eta_e)^(1/a);
capital = kappa_k*labor;
output = r_over_share*capital;
investment = delta_k*capital;
government = 0;
consumption = output-investment-government;
wage = (1-capital_share-eta_e)*output/labor;
energy = B_e*s_e*capital^energy_capital_share*labor^(1-energy_capital_share);
energy_dirty = phi_0*energy;
energy_clean = energy-energy_dirty;
end

function [co2_atm,co2_upper,co2_lower,temp_atm,temp_deep,damage,tfp_new] = climate_steady_state(energy_dirty,kappa,phi_au,phi_ul,delta_a,delta_u,delta_l,eta_T,lambda_a,lambda_d,lambda_au,CO2_pre,pi1,pi2,Z)
emissions = kappa*energy_dirty;
carbon_matrix = [phi_au+delta_a,-phi_au,0;
                 phi_au,-(phi_au+phi_ul+delta_u),phi_ul;
                 0,phi_ul,-(phi_ul+delta_l)];
co2 = carbon_matrix\[emissions;0;0];
co2_atm = co2(1);
co2_upper = co2(2);
co2_lower = co2(3);
forcing = eta_T*log(1+co2_atm/CO2_pre);
temperature_matrix = [lambda_a+lambda_au,-lambda_au;
                      -lambda_au,lambda_au+lambda_d];
temperature = temperature_matrix\[forcing;0];
temp_atm = temperature(1);
temp_deep = temperature(2);
damage = pi1*temp_atm^2+pi2*temp_atm^4;
tfp_new = (1-damage)*Z;
end
