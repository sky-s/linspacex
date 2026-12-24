function [y,inds] = linspacen(x1,xmids,xN,n)
%LINSPACEN - Generate a linearly spaced vector containing intermediate points.
%   Y = LINSPACEN(X1,XMIDS,XN) returns 100 points between X1 and XN and
%   includes every value in XMIDS. XMIDS must be unique, strictly between
%   X1 and XN, and ordered from X1 toward XN.
%
%   Y = LINSPACEN(X1,XMIDS,XN,N) returns N points.
%
%   [Y,INDS] = LINSPACEN(...) also returns the indices of the anchors
%   [X1,XMIDS(:).',XN] in Y.
%
%   If N is smaller than the number of anchors, Y contains all anchors.
%   X1 and XN must be finite real scalars. If X1 and XN are equal, Y
%   contains N copies of X1, analogous to LINSPACE.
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

if ~isnumeric(x1) || ~isreal(x1) || ~isfinite(x1)
    error("linspacen:invalidEndpoints", ...
        "X1 and XN must be finite real scalars.");
end

if ~isnumeric(xN) || ~isreal(xN) || ~isfinite(xN)
    error("linspacen:invalidEndpoints", ...
        "X1 and XN must be finite real scalars.");
end

if ~isnumeric(xmids) || ~isreal(xmids) || ~all(isfinite(xmids(:)))
    error("linspacen:invalidIntermediatePoints", ...
        "XMIDS must contain finite real values.");
end

anchors = [x1 reshape(xmids,1,[]) xN];
nAnchors = numel(anchors);

if ~isempty(xmids) && ...
        ~((x1 < xN && all(anchors(1:end-1) < anchors(2:end))) || ...
          (x1 > xN && all(anchors(1:end-1) > anchors(2:end))))
    error("linspacen:invalidIntermediatePoints", ...
        "XMIDS must be unique, strictly between the endpoints, and ordered from X1 to XN.");
end

if n == 0
    y = [];
    inds = [];
    return
elseif x1 == xN
    y = linspace(x1,xN,n);
    if n == 0
        inds = [];
    elseif n == 1
        inds = [1 1];
    else
        inds = [1 n];
    end
    return
elseif n < nAnchors
    y = anchors;
    intervals = ones(1,nAnchors-1);
else
    segmentLengths = abs(diff(anchors));
    if all(isfinite(anchors)) && any(isinf(segmentLengths))
        anchorScale = max([abs(real(anchors)) abs(imag(anchors))]);
        segmentLengths = abs(diff(anchors / anchorScale));
    end
    nSegments = numel(segmentLengths);

    intervals = ones(1,nSegments);
    remaining = n - nAnchors;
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

    y = linspace(anchors(1),anchors(2),intervals(1)+1);
    for k = 2:nSegments
        segment = linspace(anchors(k),anchors(k+1),intervals(k)+1);
        y = [y segment(2:end)];
    end
end

if nargout > 1
    inds = [1, 1 + cumsum(intervals)];
end
end
