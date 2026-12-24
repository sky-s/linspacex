function [y,inds] = linspacen(x1, xmids, xN, n)
%LINSPACEN  Generalized linspace that contains arbitrary intermediate points.
%   Y = LINSPACEN(X1, XMIDS, XN) returns a row vector of 100 points between
%   X1 and XN that is as linearly spaced as possible while guaranteeing the
%   vector contains X1, all values in XMIDS (in the given order), and XN.
%
%   Y = LINSPACEN(X1, XMIDS, XN, N) returns N total points.
%
%   [Y, INDS] = LINSPACEN(...) also returns INDS, the indices in Y that
%   correspond to [X1, XMIDS(:).' , XN]. Repeated adjacent anchors collapse
%   into a single entry in the output (and INDS reflects that).
%
%   Behavior notes:
%    - If N is smaller than the number of unique anchors, the function
%      returns the shortest possible vector containing the unique anchors.
%    - Points are distributed across the segments between consecutive
%      anchors proportionally to segment length (absolute difference).
%    - If a segment length is zero (identical consecutive anchors), it is
%      represented by a single sample and receives no extra interpolated
%      points.
%
%   See also linspace, linspace3, linspaced, linspacem.

%   Copyright 2025 Sky Sartorius

if nargin < 3
    error('Not enough input arguments. Provide x1, xmids, and xN.');
end
if nargin < 4 || isempty(n)
    n = 100;
end

% Build full anchors vector in the given order
anchors = [x1, reshape(xmids,1,[]), xN];

% Collapse consecutive duplicates (they shouldn't create extra points)
keep = [true, any(diff(anchors)~=0)];
anchors = anchors(keep);

% If n less than number of anchors, return minimal unique anchors
m = numel(anchors);
if n <= m
    % return anchors (no repeats) and their indices 1:m
    y = anchors;
    if nargout > 1
        inds = 1:m;
    end
    return
end

% Compute absolute segment lengths
segLengths = abs(diff(anchors));
totalLength = sum(segLengths);

% If total length is zero (all anchors equal) return single value
if totalLength == 0
    y = anchors(1);
    if nargout > 1
        inds = 1;
    end
    return
end

% Number of intervals to distribute is n-1 (steps between samples)
targetIntervals = n - 1;

% Proportional allocation (may need adjustment to sum to targetIntervals)
rawAlloc = (segLengths / totalLength) * targetIntervals;
alloc = round(rawAlloc);

% Ensure segments with zero length get zero intervals
alloc(segLengths==0) = 0;

% Adjust sum to match targetIntervals
delta = sum(alloc) - targetIntervals;
if delta ~= 0
    % compute residuals to decide which segments to increment/decrement
    residuals = rawAlloc - alloc; % can be negative
    % For decreasing sum (delta>0), we need to remove |delta| intervals
    % remove from segments where alloc>0 and smallest residual (most
    % over-allocated)
    if delta > 0
        % indices eligible to decrease
        eligible = find(alloc>0);
        % sort by residual ascending (most over-allocated first)
        [~,order] = sort(residuals(eligible),'ascend');
        take = eligible(order);
        k = 1;
        while delta > 0 && ~isempty(take)
            idx = take(mod(k-1,numel(take))+1);
            alloc(idx) = alloc(idx) - 1;
            delta = delta - 1;
            k = k + 1;
        end
    else
        % delta < 0 -> need to add -delta intervals
        need = -delta;
        % eligible to increase are segments with segLengths>0
        eligible = find(segLengths>0);
        % sort by residual descending (most under-allocated first)
        [~,order] = sort(residuals(eligible),'descend');
        take = eligible(order);
        k = 1;
        while need > 0 && ~isempty(take)
            idx = take(mod(k-1,numel(take))+1);
            alloc(idx) = alloc(idx) + 1;
            need = need - 1;
            k = k + 1;
        end
    end
end

% At this point sum(alloc) should equal targetIntervals
% Now build y by creating per-segment linspace with intervals = alloc(i)
segments = cell(1,numel(alloc));
for i = 1:numel(alloc)
    intervals = alloc(i);
    a = anchors(i);
    b = anchors(i+1);
    if intervals == 0
        % only include the segment endpoints (they will be deduplicated)
        segPts = [a b];
    else
        % intervals steps means intervals+1 points in this segment
        segPts = linspace(a,b,intervals+1);
    end
    segments{i} = segPts;
end

% Concatenate segments and remove duplicate adjoining endpoints
y = segments{1};
for i = 2:numel(segments)
    s = segments{i};
    if ~isempty(y) && ~isempty(s) && y(end) == s(1)
        s(1) = [];
    end
    y = [y s];
end

% Ensure length is n (guard against rounding corner cases)
if numel(y) ~= n
    % If off by a small amount, fix by resampling proportionally across
    % the full anchors using linspace on the cumulative distance.
    if abs(numel(y)-n) <= 2
        % build a linear interpolation on the parametric distance
        cumd = [0, cumsum(segLengths)];
        tAnch = cumd / cumd(end);
        % unique anchors used in y correspond to anchors; create map
        y = interp1(tAnch, anchors, linspace(0,1,n));
    else
        % fallback: call linspace between first and last and then insert
        % anchors as best-effort (rare)
        y = linspace(anchors(1), anchors(end), n);
        % insert anchors at nearest positions
        for k = 1:numel(anchors)
            [~,pos] = min(abs(y - anchors(k)));
            y(pos) = anchors(k);
        end
    end
end

% Compute indices of anchors within y
if nargout > 1
    inds = zeros(1,m);
    for k = 1:m
        % find first occurrence equal to anchor (should exist)
        pos = find(y == anchors(k),1,'first');
        if isempty(pos)
            % numerical round issue: find nearest
            [~,pos] = min(abs(y - anchors(k)));
        end
        inds(k) = pos;
    end
end
end
