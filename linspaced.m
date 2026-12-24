function y = linspaced(varargin)
%LINSPACED - Generate linearly spaced samples along a dimension.
%   Usage is identical to LINSPACE, except that the output is reshaped to place
%   the samples along the specified dimension, if provided.
%
%   Y = LINSPACED(X1,X2) or Y = LINSPACED(X1,X2,N) returns same as linspace. 
%
%   Y = LINSPACED(___,DIM) places the samples along dimension DIM.
%
%   Example: Generate a column vector
%       y = linspaced(0,1,5,1)
%
%   See also linspace, linspacem, linspacen, linspace3.

%   Copyright 2025 Sky Sartorius

y = linspace(varargin{1:min(3,nargin)});

if nargin >= 4 && (varargin{4} ~= 2)
    y = shiftdim(y, 2 - varargin{4})
end
end
