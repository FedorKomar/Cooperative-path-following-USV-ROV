function Rx = cable_Rx(vx,p)
% Лобовое сопротивление аппарата, Н.
% Если задано p.Rx_fixed - берётся оно. Иначе R_x = cx*S*rho/2*v^2, где v - скорость
% аппарата p.va (если задана), иначе скорость системы vx.
if isfield(p,'Rx_fixed') && ~isempty(p.Rx_fixed)
    Rx = p.Rx_fixed;
else
    v = vx;
    if isfield(p,'va') && ~isempty(p.va), v = p.va; end
    Rx = p.cxS*p.rho/2*v^2;
end
end
