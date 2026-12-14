function plot_histogram(Y, LSL, USL, ttl, xlab, file)
%PLOT_HISTOGRAM Histogram of KC values with specification limits (red)
%   and the mean (black). Pass LSL = USL = NaN to omit the limits.
f = figure('visible', 'off');
[counts, centres] = hist(Y, 60);
w = centres(2) - centres(1);
edges = [centres - w / 2, centres(end) + w / 2];
yl = [0 1.08 * max(counts)];
stairs(edges, [counts counts(end)], 'Color', [0.25 0.30 0.45], 'LineWidth', 1.3);
hold on;
lims = [LSL USL];
lims = lims(~isnan(lims));
for L = lims
    plot([L L], yl, 'Color', [0.85 0.1 0.1], 'LineWidth', 2.5);
end
plot(mean(Y) * [1 1], yl, 'k', 'LineWidth', 2);
hold off;
span = [min([Y(:); lims(:)]) max([Y(:); lims(:)])];
pad = 0.05 * diff(span);
xlim(span + [-pad pad]);
ylim(yl);
xlabel(xlab); ylabel('Frequency');
title(ttl);
print(f, file, '-dpng', '-r120');
close(f);
end
