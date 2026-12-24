function [y,inds] = linspacen(x1,xmids,xN,n)
%LINSPACEN - Generate a linearly spaced vector containing intermediate points.
%   Y = LINSPACEN(X1,XMIDS,XN) returns 100 points between X1 and XN and
%   includes every value in XMIDS in the order it is specified.
%
%   Y = LINSPACEN(X1,XMIDS,XN,N) returns N points.
%
%   [Y,INDS] = LINSPACEN(...) also returns INDS, the indices of the original
%   anchors [X1,XMIDS(:).',XN] in Y. Adjacent repeated anchors share an index.
%
%   If N is smaller than the number of distinct adjacent anchors, Y contains
%   the shortest possible anchor vector instead of N points.
%
%   See also linspace, linspace3, linspaced, linspacem.

%   Copyright 2026 Sky Sartorius

arguments
    x1 (1,1)
    xmids
    xN (1,1)
    n (1,1) double = 100
end

if ismissing(n) || ~isreal(n) || ~isfinite(n) || n < 0 || n ~= floor(n)
    error("linspacen:nMustBeNonnegativeInteger", ...
        "N must be a nonnegative integer.");
end

anchors = [x1 reshape(xmids,1,[]) xN];
if isempty(anchors)
    y = [];
    inds = [];
    return
end

keep = [true, anchors(2:end) ~= anchors(1:end-1)];
coreAnchors = anchors(keep);
nCore = numel(coreAnchors);

if n == 0
    y = [];
    inds = [];
    return
elseif numel(unique(coreAnchors)) == 1
    y = coreAnchors(1);
    corePositions = 1;
elseif n < nCore
    y = coreAnchors;
    corePositions = 1:nCore;
else
    segmentLengths = abs(diff(coreAnchors));
    nSegments = numel(segmentLengths);
    nIntervals = n - 1;

    intervals = ones(1,nSegments);
    remaining = nIntervals - nSegments;
    if remaining > 0
        scaledLengths = segmentLengths / max(segmentLengths);
        extras = scaledLengths / sum(scaledLengths) * remaining;
        extraIntervals = floor(extras);
        intervals = intervals + extraIntervals;

        deficit = remaining - sum(extraIntervals);
        if deficit > 0
            fractions = extras - extraIntervals;
            [~,order] = sort(fractions,"descend");
            intervals(order(1:deficit)) = ...
                intervals(order(1:deficit)) + 1;
        end
    end

    y = linspace(coreAnchors(1),coreAnchors(2),intervals(1)+1);
    for k = 2:nSegments
        segment = linspace(coreAnchors(k),coreAnchors(k+1),intervals(k)+1);
        y = [y segment(2:end)];
    end
end

if numel(y) > 0
    corePositions = zeros(1,nCore);
    for k = 1:nCore
        matches = find(y == coreAnchors(k));
        occurrence = sum(coreAnchors(1:k) == coreAnchors(k));
        if ~isempty(matches) && occurrence <= numel(matches)
            position = matches(occurrence);
        else
            [~,position] = min(abs(y-coreAnchors(k)));
        end
        corePositions(k) = position;
    end
end

if nargout > 1
    inds = zeros(1,numel(anchors));
    coreIndex = 1;
    for k = 1:numel(anchors)
        if k > 1 && anchors(k) ~= anchors(k-1)
            coreIndex = coreIndex + 1;
        end
        inds(k) = corePositions(coreIndex);
    end
end
end
