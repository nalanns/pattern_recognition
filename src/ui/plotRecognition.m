function plotRecognition(axAcc, axTime, rec)
    names = {rec.name};
    n = numel(rec);
    bar(axAcc, [rec.testAcc]);
    set(axAcc, 'XTick', 1:n, 'XTickLabel', names, 'XTickLabelRotation', 30, 'XLim', [0.4 n + 0.6]);
    ylabel(axAcc, 'Test accuracy');
    ylim(axAcc, [0 1]);
    title(axAcc, 'Task 6: accuracy');
    grid(axAcc, 'on');
    t = max([[rec.trainTime]' [rec.predictTime]'], 1e-4);
    plot(axTime, 1:n, t(:, 1), 'o', 1:n, t(:, 2), 's', 'MarkerSize', 9, 'LineWidth', 1.5);
    set(axTime, 'XTick', 1:n, 'XTickLabel', names, 'XTickLabelRotation', 30, 'YScale', 'log', 'XLim', [0.4 n + 0.6]);
    ylabel(axTime, 'Time (s)');
    legend(axTime, 'Training', 'Prediction', 'Location', 'northwest');
    title(axTime, 'Task 6: time');
    grid(axTime, 'on');
end
