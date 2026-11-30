function t = appFlatten(t)
%APPFLATTEN  Split the 3-column IDColour of the leaf table into R, G, B columns.
    if ismember('IDColour', t.Properties.VariableNames)
        c = t.IDColour;
        t.IDColour = [];
        t.ColourR = c(:, 1);
        t.ColourG = c(:, 2);
        t.ColourB = c(:, 3);
    end
end
