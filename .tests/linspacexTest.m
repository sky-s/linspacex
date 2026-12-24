classdef linspacexTest < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSource(testCase)
            folder = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
        end
    end

    methods (Test)
        function dimensionalSpacing(testCase)
            expected = linspace(0,1,5);
            testCase.verifyEqual(linspaced(0,1),linspace(0,1),AbsTol=1e-14)
            testCase.verifyEqual(linspaced(0,1,5,1),expected.',AbsTol=1e-14)
            testCase.verifyEqual(linspaced(0,1,5,3),...
                reshape(expected,1,1,5),AbsTol=1e-14)
        end

        function dimensionalSpacingEmpty(testCase)
            testCase.verifySize(linspaced(0,1,0,1),[0 1])
            testCase.verifySize(linspaced(0,1,0,3),[1 1 0])
        end

        function smallTrigonometricCounts(testCase)
            testCase.verifyEqual(cosspace(0,3,1),3,AbsTol=1e-14)
            testCase.verifyEqual(cosspace(0,3,0,0.5),3,AbsTol=1e-14)
            testCase.verifyEqual(sinspace(0,3,-1),3,AbsTol=1e-14)
            testCase.verifyEqual(sinspace(0,3,1,0.5),3,AbsTol=1e-14)
        end
    end
end
