# linspacex

[![View linspacex on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/185620)

MATLAB functions for generating evenly and unevenly spaced samples.

- `linspaced` uses MATLAB's `linspace` and selects the output dimension.
- `linspacem` generates samples between array-valued endpoints.
- `linspacen` includes specified intermediate points.
- `linspace3` generates linearly spaced samples containing a specified intermediate point.
- `cosspace`, `sinspace`, and `tanspace` generate nonuniform spacing.

The figure compares the sample distributions produced by `cosspace` and
`sinspace`.

![Sample distributions from cosspace and sinspace](images/sinspace-cosspace.png)

Add this folder to the MATLAB path and use `help` on each function for its
interface. 

Earlier individual publications: [cosspace](https://www.mathworks.com/matlabcentral/fileexchange/28337),
[sinspace](https://www.mathworks.com/matlabcentral/fileexchange/28358),
and [linspace3](https://www.mathworks.com/matlabcentral/fileexchange/28553).

The functions are distributed under the BSD 2-Clause license in `license.txt`.
