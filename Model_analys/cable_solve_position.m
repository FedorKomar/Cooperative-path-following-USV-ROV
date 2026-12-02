function [Px,Py,err] = cable_solve_position(vx,xT,yT,p)
% CABLE_SOLVE_POSITION  Обратная задача: подобрать силы ДК (Px,Py), при которых
% аппарат окажется в точке (xT,yT) относительно катера (yT>0 - вниз).
% Это "метод подбора значений сил Px и Py" из учебника (с. 43); перебор
% начальных приближений + fminsearch (только базовый MATLAB).
Rx  = cable_Rx(vx,p);
fun = @(q) miss(q,vx,xT,yT,p);
best = inf;  Px = NaN;  Py = NaN;
for gx = linspace(-p.Pxmax,p.Pxmax,5)
    for gy = linspace(-p.Pymax,p.Pymax,5)
        q0 = [gx+Rx, gy];
        [q,f] = fminsearch(fun,q0,optimset('TolX',1e-6,'TolFun',1e-10,'MaxIter',1500,'Display','off'));
        if f < best, best = f; Px = q(1); Py = q(2); end
        if best < 1e-6, break; end
    end
    if best < 1e-6, break; end
end
err = sqrt(best);                       % промах по положению, м
end

function f = miss(q,vx,xT,yT,p)
[x,y] = cable_static(vx,q(1),q(2),p);
f = (x(1)-xT)^2 + (y(1)-yT)^2;
end
