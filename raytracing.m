function raytracing()
    T = readtable('refractionindices.txt', 'Format', '%s%f', 'ReadVariableNames', false);
    materials = T.Var1;
    allindices = T.Var2;
    f = uifigure('Name','Refraction UI', 'Position', [200 20 600 350]);
    uilabel(f, 'Text', 'Number of Mediums', 'Position', [20, 325, 180, 22]);
    dd0 = uidropdown(f, 'Items', {'2','3','4','5','6'}, 'Position', [20, 300, 150 22]);
    dd = gobjects(1, 6);
    for i = 1:6
        dd(i) = uidropdown(f, 'Items', materials, 'Position', [20 240-40*(i-1) 150 22]); % fix locations
    end
    ax = uiaxes(f, 'Position', [170 18 250 250]);
    title(ax, 'Ray Refraction');
    xlabel(ax, 'x');
    ylabel(ax, 'y');
    axis(ax, [0 60 0 60]);
    hold(ax, 'on');
    uibutton(f, 'Text', 'Update Ray', 'Position', [450 150 100 22], 'ButtonPushedFcn', @(src, event) updateRay(ax)); %also fix location 
    
    function updateRay(ax)
        cla(ax);
        n = str2double(dd0.Value);
        indices = cell(1,n);
        for j = 1:n-1
            indices{j} = allindices(strcmp(dd(j).Value, materials));
            plot(ax, [j*60/n j*60/n], [0 60], "b--")
        end
        indices{n} = allindices(strcmp(dd(n).Value, materials));
        inx = linspace(0, 60/n, 2);
        iny = linspace(0 + 60*rand(1,1), 0 + 60*rand(1,1), 2);
        plot(ax, inx, iny, "y");
        for j = 1:n-1
             dx = inx(end) - inx(1);
             dy = iny(end) - iny(1);
             thetain = atand(abs(dy/dx)); 
             ratio = (indices{j} * sind(thetain))/indices{j+1};
             if ratio > 1
                 outx = inx;
                 thetaout = thetain;
                 if iny(end) > iny(1)
                     outy = linspace(iny(end) + dx * tand(thetaout), iny(end), 2);
                 else 
                     outy = linspace(iny(end) - dx * tand(thetaout), iny(end), 2);
                 end
                 plot(ax, outx, outy, "y");
                 break
             else 
                 outx = linspace(j*(60/n), (j+1)*60/n, 2);
                 thetaout = asind(ratio);
             end 
             if iny(end) > iny(1)
                 outy = linspace(iny(end), iny(end) + dx * tand(thetaout), 2);
             else 
                 outy = linspace(iny(end), iny(end) - dx * tand(thetaout), 2);
             end
             plot(ax, outx, outy, "y");
             inx = outx;
             iny = outy;
        end
    end 
end