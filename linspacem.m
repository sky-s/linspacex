function y = linspacem(a,b,varargin)
% linspacem  Version of linspace where start and end points can be arrays. The
% 'default' is a column vector, not a row vector.
% 
%   See also linspace, cosspace, sinspace, tanspace, linspace3.
% 
% Copyright Sky Sartorius. All rights reserved.
% Contact: www.mathworks.com/matlabcentral/fileexchange/authors/101715 


t = linspace(0,1,varargin{:});

a = shiftdim(a,-1);
b = shiftdim(b,-1);

y = a + t'.*(b-a);