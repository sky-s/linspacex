function y = tanspace(d1, d2, n, factor)
%TANSPACE tangent spaced vector.
%   TANSPACE(X1, X2) generates a row vector of 100 tangent spaced points
%   between X1 and X2. 
%
%   A tangent spaced vector clusters the elements in the center:
%    X1 |     |    |   |  | | | | | |  |   |    |     | X2
% 
%   TANSPACE(X1, X2, N) generates N points between X1 and X2. For N < 2,
%   TANSPACE returns NaN.
% 
%   TANSPACE(X1, X2, N, BF) uses bunching factor 0 <= BF <= 1 to determine
%   to what degree vector points should be clustered toward the center.
%   Default BF = 0.7.
%
%   See also cosspace, sinspace, linspace, logspace.

% Copyright Sky Sartorius. All rights reserved.
% Contact: www.mathworks.com/matlabcentral/fileexchange/authors/101715 

if nargin<4
    factor = 0.7;
    if nargin == 2
        n = 100;
    end
end

if factor == 0
    y = [d1+(0:n-2)*(d2-d1)/(floor(n)-1) d2];
else
    factor = min(sqrt(abs(factor))*pi/2,pi/2);
    n = double(n);
    a = tan([-factor+(0:n-2)*(2*factor)/(floor(n)-1) factor]);
    y = ((a-a(1))./(a(end)-a(1)))*(d2-d1)+d1;
end