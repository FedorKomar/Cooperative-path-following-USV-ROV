function [x,y,T,phi,Rx] = cable_static(vx,Px,Py,p)
% CABLE_STATIC  Обёртка над cable_core: принимает структуру параметров p
% (см. cable_params.m) и возвращает массивы нужной длины (N+1 шарнир).
Rx = cable_Rx(vx,p);                  % сопротивление ТНПА (см. cable_Rx.m)
[x,y,T,phi] = cable_core(vx,Px,Py,p.Lk,p.N,p.dk,p.wk,p.cn,p.ct,p.rho,Rx,p.Wnpa);
n   = round(p.N);
x   = x(1:n+1);  y = y(1:n+1);  T = T(1:n+1);  phi = phi(1:n);
end
