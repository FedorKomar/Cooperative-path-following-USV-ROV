function cable_draw(ax,x,y,p,vx,Px,Py,Rx)
% CABLE_DRAW: катер в начале координат,
% кабель из звеньев с шарнирами, ТНПА, силы Px, Py, Rx, W_НПА, набегающий поток.
% Ось x - вправо, ось y - ВНИЗ (глубина положительная).
cla(ax); hold(ax,'on');
n = numel(x)-1;
xm = min([x 0]);  xM = max([x 0]);  yM = max([y 0]);  ym = min([y 0]);
span = max([xM-xm, yM-ym, 1e-3*p.Lk, 1e-9]);
sc = 0.03*span;                                  % масштаб значков

% оси, поверхность воды
plot(ax,[xm-0.1*span, xM+0.2*span],[0 0],'-','Color',[0 .3 .8]);
% катер
sx = [-2 2 1.4 -1.4]*sc;  sy = [-0.2 -0.2 -1.1 -1.1]*sc;
fill(ax,sx,sy,[.3 .3 .3]);
fill(ax,[-0.5 0.5 0.5 -0.5]*sc,[-1.1 -1.1 -1.8 -1.8]*sc,[.3 .3 .3]);
text(ax,0,-2.3*sc,' 0','VerticalAlignment','bottom');
% кабель
plot(ax,x,y,'k-','LineWidth',1.2);
if n <= 60, plot(ax,x,y,'k.','MarkerSize',10); end        % шарниры
% пунктиры до осей
plot(ax,[x(1) x(1)],[0 y(1)],'k--','LineWidth',0.5);
plot(ax,[0 x(1)],[y(1) y(1)],'k--','LineWidth',0.5);
text(ax,x(1),-0.4*sc,'x_{НПА}','HorizontalAlignment','center','VerticalAlignment','bottom');
text(ax,0,y(1),'y_{НПА} ','HorizontalAlignment','right');
% ТНПА
rectangle(ax,'Position',[x(1)-1.5*sc y(1)-0.6*sc 3*sc 1.2*sc],'Curvature',[1 1], ...
          'FaceColor',[1 .85 .85],'EdgeColor','r');
% силы на аппарате (длина стрелки пропорциональна величине)
F = [Px, Py, Rx, p.Wnpa];
Fm = max(abs(F));
if Fm > 0
    k = 0.15*span/Fm;
    a = 1.5*sc;
    q = @(dx,dy) quiver(ax,x(1)+sign(dx)*a*(dx~=0),y(1)+sign(dy)*0.6*sc*(dy~=0), ...
                        dx*k,dy*k,0,'LineWidth',1.5,'MaxHeadSize',0.6);
    if Px~=0,  h=q(Px,0);   set(h,'Color','r'); text(ax,x(1)+a+Px*k,y(1),' P_x','Color','r'); end
    if Py~=0,  h=q(0,Py);   set(h,'Color','r'); text(ax,x(1),y(1)+0.6*sc+Py*k,'P_y','Color','r','VerticalAlignment','top'); end
    if Rx~=0,  h=q(-Rx,0);  set(h,'Color',[0 .5 0]); text(ax,x(1)-a-Rx*k,y(1),'R_x ','Color',[0 .5 0],'HorizontalAlignment','right'); end
    if p.Wnpa~=0, h=q(0,-p.Wnpa); set(h,'Color','b'); text(ax,x(1),y(1)-0.6*sc-p.Wnpa*k,'W_{НПА}','Color','b','HorizontalAlignment','center','VerticalAlignment','bottom'); end
end
% набегающий поток (против оси x)
if vx > 0
    for yy = linspace(0.1*yM,0.9*yM,5)
        quiver(ax,xM+0.18*span,yy,-0.08*span,0,0,'Color',[.4 .4 .4],'MaxHeadSize',0.8);
    end
    text(ax,xM+0.1*span,0.95*yM,'v_x','Color',[.4 .4 .4]);
end
set(ax,'YDir','reverse'); axis(ax,'equal'); grid(ax,'on'); box(ax,'on');
xlim(ax,[xm-0.1*span, xM+0.25*span]);
ylim(ax,[-3*sc, yM+0.1*span]);
xlabel(ax,'x, м'); ylabel(ax,'y, м  (глубина вниз)');
end
