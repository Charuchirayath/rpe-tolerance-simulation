function plot_sensitivity(S, ttl, file)
%PLOT_SENSITIVITY Horizontal bar chart of variance shares, largest in red.
f = figure('visible', 'off');
n = numel(S);
S = S(:)';
top = S .* (S == max(S));                    % only the dominant bar
rest = S .* (S ~= max(S));
barh(1:n, rest, 0.6, 'FaceColor', [0.40 0.47 0.62]);
hold on;
barh(1:n, top, 0.6, 'FaceColor', [0.85 0.15 0.15]);
hold off;
labels = cell(1, n);
for k = 1:n, labels{k} = sprintf('X%d', k); end
set(gca, 'YTick', 1:n, 'YTickLabel', labels);
xlabel('Share of KC variance');
ylabel('Dimension');
title(ttl);
xlim([0 1]); ylim([0.4 n + 0.6]);
grid on;
print(f, file, '-dpng', '-r120');
close(f);
end
