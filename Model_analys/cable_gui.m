function cable_gui
% CABLE_GUI  Окно для ввода ЛЮБЫХ параметров кабеля, ТНПА и режима движения.
% "Рассчитать" - рисунок  + график натяжения.
% "Подобрать P_x, P_y" - ищет силы ДК под заданное положение ТНПА.
% Скорости: v_x - катера/системы относительно воды (нагрузка на кабель),
%           v_a - аппарата относительно воды (лобовое сопротивление R_x по формуле).
% Запуск: >> cable_gui
fig = figure('Name','Положение кабеля и ТНПА','NumberTitle','off','Color','w', ...
             'Units','normalized','Position',[0.02 0.05 0.96 0.86]);
% {подпись, тег, значение по умолчанию}
F = { 'Скорость катера (кабеля) v_x, м/с',   'vx',  '0.5'
      'Скорость аппарата v_a, м/с',          'va',  '0.5'
      'Сила ДК P_x, Н (вперёд >0)',          'Px',  '598.3'
      'Сила ДК P_y, Н (вниз >0)',            'Py',  '118.3'
      'Плавучесть аппарата W_НПА, Н (вверх>0)','Wn','0'
      'Лобовое сопротивление R_x, Н',        'Rx',  '200'
      'c_x (для R_x по формуле)',            'cx',  '0.4'
      'Площадь S, м^2 (для R_x по формуле)', 'S',   '0.1'
      'Длина кабеля L_k, м',                 'Lk',  '1000'
      'Число звеньев N (1...2000)',          'N',   '1000'
      'Диаметр кабеля d_k, м',               'dk',  '0.01'
      'Погонная плавучесть w_k, Н/м (вверх>0)','wk','0'
      'Коэфф. нормальный c_n',               'cn',  '1.2'
      'Коэфф. касательный c_t',              'ct',  '0.02'
      'Плотность воды ρ, кг/м^3',            'rho', '1000'
      'Допустимое натяжение, Н (0 - нет)',   'Tmax','0'
      'Цель: x_НПА, м',                      'xT',  '0'
      'Цель: y_НПА, м (вниз >0)',            'yT',  '500' };
nF = size(F,1);
h = struct();
pan = uipanel(fig,'Units','normalized','Position',[0 0 0.30 1],'BackgroundColor','w','BorderType','none');
step = 0.036;  y0 = 0.955;
uicontrol(pan,'Style','text','String','ВВОДНЫЕ ДАННЫЕ','FontWeight','bold','Units','normalized', ...
          'Position',[0.03 0.965 0.9 0.03],'BackgroundColor','w','HorizontalAlignment','left');
for k = 1:nF
    yy = y0 - k*step;
    uicontrol(pan,'Style','text','String',F{k,1},'Units','normalized','FontSize',8.5, ...
              'Position',[0.02 yy 0.64 0.030],'BackgroundColor','w','HorizontalAlignment','left');
    h.(F{k,2}) = uicontrol(pan,'Style','edit','String',F{k,3},'Units','normalized', ...
              'Position',[0.68 yy+0.002 0.28 0.030]);
end
yy = y0 - (nF+1)*step;
h.mode = uicontrol(pan,'Style','popupmenu','Units','normalized','Position',[0.02 yy 0.94 0.03], ...
    'String',{'R_x задан напрямую','R_x = c_x*S*ρ/2*v_a^2'});
uicontrol(pan,'Style','pushbutton','String','Рассчитать','FontWeight','bold','Units','normalized', ...
    'Position',[0.02 yy-0.05 0.46 0.04],'Callback',@(~,~) calc(false));
uicontrol(pan,'Style','pushbutton','String','Подобрать P_x, P_y','Units','normalized', ...
    'Position',[0.50 yy-0.05 0.46 0.04],'Callback',@(~,~) calc(true));
h.msg = uicontrol(pan,'Style','text','Units','normalized','Position',[0.02 0.01 0.94 yy-0.07], ...
    'BackgroundColor','w','HorizontalAlignment','left','FontSize',9);
h.ax1 = axes('Parent',fig,'Units','normalized','Position',[0.37 0.33 0.60 0.60]);
h.ax2 = axes('Parent',fig,'Units','normalized','Position',[0.37 0.07 0.60 0.18]);
calc(false);

    function v = num(tag)
        v = str2double(strrep(get(h.(tag),'String'),',','.'));
    end
    function calc(solve)
        tags = F(:,2)';
        val = struct();
        for i = 1:numel(tags), val.(tags{i}) = num(tags{i}); end
        if any(structfun(@isnan,val)), set(h.msg,'String','Ошибка: во всех полях должны быть числа.'); return; end
        if val.vx < 0 || val.va < 0 || val.Lk <= 0 || val.N < 1 || val.dk <= 0 || val.rho <= 0
            set(h.msg,'String','Ошибка: v_x, v_a >= 0, L_k > 0, N >= 1, d_k > 0, ρ > 0.'); return;
        end
        p = struct('Lk',val.Lk,'N',min(round(val.N),2000),'dk',val.dk,'wk',val.wk,'cn',val.cn, ...
                   'ct',val.ct,'rho',val.rho,'cxS',val.cx*val.S,'Rx_fixed',[],'Wnpa',val.Wn, ...
                   'Tmax',Inf,'Pxmax',1,'Pymax',1,'va',val.va);
        if val.Tmax > 0, p.Tmax = val.Tmax; end
        if get(h.mode,'Value') == 1, p.Rx_fixed = val.Rx; end
        Rx0 = cable_Rx(val.vx,p);
        p.Pxmax = max(5*Rx0,500);  p.Pymax = max(2*Rx0,200);
        Px = val.Px;  Py = val.Py;  note = '';
        if solve
            set(h.msg,'String','Подбор сил...'); drawnow;
            [Px,Py,err] = cable_solve_position(val.vx,val.xT,val.yT,p);
            set(h.Px,'String',sprintf('%.4g',Px));  set(h.Py,'String',sprintf('%.4g',Py));
            note = sprintf('Подбор: промах по положению %.2g м.\n',err);
            if err > 0.5, note = [note 'Точка недостижима или поиск не сошёлся.' newline]; end
        end
        [x,y,T,~,Rx] = cable_static(val.vx,Px,Py,p);
        cable_draw(h.ax1,x,y,p,val.vx,Px,Py,Rx);
        title(h.ax1,sprintf('v_x = %.3g м/с, v_a = %.3g м/с, P_x = %.4g Н, P_y = %.4g Н, R_x = %.4g Н', ...
              val.vx,val.va,Px,Py,Rx));
        n = numel(x)-1;  s = (0:n)*(p.Lk/n);
        cla(h.ax2); hold(h.ax2,'on'); grid(h.ax2,'on');
        plot(h.ax2,s,T,'LineWidth',1.5);
        if isfinite(p.Tmax), plot(h.ax2,[0 p.Lk],[p.Tmax p.Tmax],'r--'); end
        xlabel(h.ax2,'расстояние от аппарата вдоль кабеля, м'); ylabel(h.ax2,'натяжение, Н');
        txt = sprintf('%sТНПА: x = %.1f м, y = %.1f м\nR_x = %.4g Н\nНатяжение: макс. %.4g Н, на барабане %.4g Н\n', ...
                      note,x(1),y(1),Rx,max(T),T(end));
        if min(y) < -1e-6, txt = [txt 'ВНИМАНИЕ: кабель выходит из воды (y<0).' newline]; end
        if max(T) > p.Tmax, txt = [txt 'ВНИМАНИЕ: натяжение выше допустимого.' newline]; end
        set(h.msg,'String',txt);
    end
end
