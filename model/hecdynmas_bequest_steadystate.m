function [ys,out2,out3] = hecdynmas_bequest_steadystate(ys,exo,M_input,options_input)
global M_
ys = ys(:);
if nargin >= 3 && ~isempty(M_input)
  M = M_input;
else
  M = M_;
end
NumberOfParameters = M.param_nbr;
P = struct;
for ii = 1:NumberOfParameters
  if iscell(M.param_names)
    paramname = M.param_names{ii};
  else
    paramname = deblank(M.param_names(ii,:));
  end
  P.(paramname) = M.params(ii);
end
params = M.params;
check = 0;
tax = exo(1);
P.Z_ref = 0.02+0.98*exp(-P.nu_d*P.T_star^2);

% fsolve met restarts; Octave-options met fallback voor MATLAB
x = ys;
fval = ones(58,1)*Inf;
for restart=1:10
  try
    options.MaxIter = 3000;
    options.TolFun = 1e-12;
    options.TolX = 1e-12;
    [x,fval] = fsolve(@(xx) bequest_residual(xx,P,tax), x, options);
  catch
    [x,fval] = fsolve(@(xx) bequest_residual(xx,P,tax), x);
  end
  if norm(fval) < 1e-8
    break;
  end
end
ys = x;
if norm(fval) > 1e-6 || any(~isfinite(ys))
  check = 1;
  fprintf('Steady-state fsolve niet geconvergeerd: residual = %.3e\n',norm(fval));
else
  fprintf('Steady-state fsolve geconvergeerd: residual = %.3e\n',norm(fval));
end
if nargout >= 3
  out2 = params;
  out3 = check;
elseif nargout == 2
  out2 = check;
end
end

function res = bequest_residual(x,P,tax)
c=x(1:12); omega=x(13:23); n=x(24:32);
L=x(33);C=x(34);K=x(35);W=x(36);R=x(37);Y=x(38);A=x(39);E=x(40);E_c=x(41);E_d=x(42);pi_E=x(43);I=x(44);G=x(45);G_v=x(46);z=x(47);pp=x(48);
CO2_a=x(49);CO2_u=x(50);CO2_l=x(51);C_v=x(52);C_d=x(53);C_s=x(54);T_a=x(55);T_d=x(56);D=x(57);b=x(58);
res = zeros(58,1); k=0;
gross = (1-P.delta_k)+R*(1-P.tau_k);
W12 = pp + z + pi_E/12 + gross*omega(11);
% Euler j=1..10
for j=1:10
  k=k+1; res(k) = 1/c(j) - P.beta*gross/c(j+1);
end
% Euler j=11 (met erfenismotief)
k=k+1; res(k) = 1/c(11) - P.beta*gross*(1+P.tau_c)*(1+P.nu_b)/W12;
% Begroting j=1 (startvermogen = erfenis b)
k=k+1; res(k) = (1+P.tau_c)*c(1) + omega(1) - (1-P.tau_w)*W*n(1) - z - pi_E/12 - gross*b;
% Begroting j=2..9
for j=2:9
  k=k+1; res(k) = (1+P.tau_c)*c(j) + omega(j) - (1-P.tau_w)*W*n(j) - z - pi_E/12 - gross*omega(j-1);
end
% Begroting j=10,11
for j=10:11
  k=k+1; res(k) = (1+P.tau_c)*c(j) + omega(j) - pp - z - pi_E/12 - gross*omega(j-1);
end
% Begroting j=12 (overlijden met erfenis b)
k=k+1; res(k) = (1+P.tau_c)*c(12) + b - pp - z - pi_E/12 - gross*omega(11);
% Erfenis-FOC
k=k+1; res(k) = b - P.nu_b*(1+P.tau_c)*c(12);
% Arbeidsofferte j=1..9
for j=1:9
  k=k+1; res(k) = P.chi*c(j)*(1+P.tau_c)*(1-n(j))^(-P.theta) - W*(1-P.tau_w);
end
% Aggregatie (K inclusief erfenis b)
k=k+1; res(k) = L - sum(n);
k=k+1; res(k) = C - sum(c);
k=k+1; res(k) = K - (sum(omega) + b);
% Finale sector en energy
k=k+1; res(k) = Y - A*K^P.capital_share*L^(1-P.capital_share-P.eta_e)*E^P.eta_e;
k=k+1; res(k) = R - P.capital_share*Y/K;
k=k+1; res(k) = W - (1-P.capital_share-P.eta_e)*Y/L;
k=k+1; res(k) = E - P.B_e*(P.h_e*P.H_bar)^P.land_elast*(P.s_e*K)^P.energy_capital_share*(P.s_e*L)^(1-P.energy_capital_share);
k=k+1; res(k) = E_d - P.phi_0*(1+tax)^(-P.elasticity_e)*E;
k=k+1; res(k) = E_c - (E-E_d);
% Energiesectorwinst
k=k+1; res(k) = pi_E - (P.eta_e*Y - tax*E_d);
% Investering (steady state: I = delta_k*K)
k=k+1; res(k) = I - P.delta_k*K;
% Overheid
k=k+1; res(k) = G - (P.g_y+P.g_v+P.g_c)*Y;
k=k+1; res(k) = G_v - P.g_v*Y;
k=k+1; res(k) = pp - P.rho_a*(1-P.tau_w)*W*L/9;
k=k+1; res(k) = z - (P.tau_w*W*L + P.tau_k*R*K + P.tau_c*C + tax*E_d - G - 3*pp)/12;
% Koolstofcyclus
emissions = P.kappa*E_d; H_v=(1-P.h_e)*P.H_bar;
k=k+1; res(k) = P.phi_aq*H_v*CO2_a + P.phi_au*(CO2_a-CO2_u) + P.delta_a*CO2_a - emissions;
k=k+1; res(k) = -P.phi_au*(CO2_a-CO2_u) + P.phi_ul*(CO2_u-CO2_l) + P.delta_u*CO2_u;
k=k+1; res(k) = -P.phi_ul*(CO2_u-CO2_l) + P.delta_l*CO2_l;
k=k+1; res(k) = -P.phi_aq*H_v*CO2_a + (P.delta_v+P.phi_luc*P.h_e*P.H_bar)*C_v - P.conv_gv*G_v;
k=k+1; res(k) = -P.delta_v*C_v + P.delta_d*C_d;
k=k+1; res(k) = -P.delta_d*C_d + P.delta_s*C_s;
% Temperatuur
forcing = P.eta_T*log(1+CO2_a/P.CO2_pre);
k=k+1; res(k) = (P.lambda_a+P.lambda_au)*T_a - P.lambda_au*T_d - forcing;
k=k+1; res(k) = -P.lambda_au*T_a + (P.lambda_au+P.lambda_d)*T_d;
% Damage en TFP
k=k+1; res(k) = D - (1-(0.02+0.98*exp(-P.nu_d*(T_a-P.T_star)^2))/P.Z_ref);
k=k+1; res(k) = A - (1-D)*P.Z;
end
