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

        function linspacenDefaultCount(testCase)
            [y,inds] = linspacen(0,[1 2],3);
            testCase.verifySize(y,[1 100])
            testCase.verifyEqual(y([inds(1) inds(end)]),[0 3],AbsTol=1e-14)
        end

        function linspacenEvenSegments(testCase)
            [y,inds] = linspacen(0,[1 2],3,7);
            testCase.verifyEqual(y,linspace(0,3,7),AbsTol=1e-14)
            testCase.verifyEqual(inds,[1 3 5 7])
        end

        function linspacenUnequalSegments(testCase)
            [y,inds] = linspacen(0,[0.001 100],100.001,6);
            testCase.verifySize(y,[1 6])
            testCase.verifyEqual(y(inds),[0 0.001 100 100.001],AbsTol=1e-14)
            testCase.verifyEqual(inds,[1 2 5 6])
        end

        function linspacenDescending(testCase)
            [y,inds] = linspacen(3,[2 1],0,7);
            testCase.verifyEqual(y,linspace(3,0,7),AbsTol=1e-14)
            testCase.verifyEqual(inds,[1 3 5 7])
        end

        function linspacenNoMiddlePoints(testCase)
            [y,inds] = linspacen(0,[],3,5);
            testCase.verifyEqual(y,linspace(0,3,5),AbsTol=1e-14)
            testCase.verifyEqual(inds,[1 5])
        end

        function linspacenInsufficientCount(testCase)
            [y,inds] = linspacen(0,[0.5 1],2,2);
            testCase.verifyEqual(y,[0 0.5 1 2],AbsTol=1e-14)
            testCase.verifyEqual(inds,[1 2 3 4])
        end

        function linspacenEqualEndpoints(testCase)
            [y,inds] = linspacen(2,[],2,10);
            testCase.verifyEqual(y,linspace(2,2,10))
            testCase.verifyEqual(inds,[1 10])

            [y,inds] = linspacen(2,[],2,1);
            testCase.verifyEqual(y,linspace(2,2,1))
            testCase.verifyEqual(inds,[1 1])

            [y,inds] = linspacen(2,[],2,0);
            testCase.verifyEmpty(y)
            testCase.verifyEmpty(inds)
        end

        function linspacenSegmentLengthSumOverflow(testCase)
            [y,inds] = linspacen(-1e308,0,1e308,6);
            testCase.verifyTrue(all(isfinite(y)))
            testCase.verifyEqual(y(inds),[-1e308 0 1e308])
            testCase.verifyEqual(inds,[1 4 6])
        end

        function linspacenAnchorSubtractionOverflow(testCase)
            [y,inds] = linspacen(-1e308,[],1e308,5);
            testCase.verifyTrue(all(isfinite(y)))
            testCase.verifyEqual(y(1),-1e308)
            testCase.verifyEqual(y(5),1e308)
            testCase.verifyEqual(inds,[1 5])
        end

        function linspacenZeroCount(testCase)
            [y,inds] = linspacen(0,[1],2,0);
            testCase.verifyEmpty(y)
            testCase.verifyEmpty(inds)
        end

        function linspacenInvalidIntermediatePoints(testCase)
            id = "linspacen:invalidIntermediatePoints";
            testCase.verifyError(@() linspacen(0,[1 1],3,5),id)
            testCase.verifyError(@() linspacen(0,[1 2 1],3,5),id)
            testCase.verifyError(@() linspacen(0,[2 1],3,5),id)
            testCase.verifyError(@() linspacen(3,[1 2],0,5),id)
            testCase.verifyError(@() linspacen(0,0,3,5),id)
            testCase.verifyError(@() linspacen(0,3,3,5),id)
            testCase.verifyError(@() linspacen(0,-1,3,5),id)
            testCase.verifyError(@() linspacen(3,4,0,5),id)
            testCase.verifyError(@() linspacen(2,2,2,5),id)
            testCase.verifyError(@() linspacen(0,NaN,3,5),id)
            testCase.verifyError(@() linspacen(0,4,3,0),id)
            testCase.verifyError(@() linspacen(0,[2 1],3,1),id)
        end

        function linspacenInvalidEndpoints(testCase)
            id = "linspacen:invalidEndpoints";
            testCase.verifyError(@() linspacen(NaN,[],1,5),id)
            testCase.verifyError(@() linspacen(0,[],Inf,5),id)
            testCase.verifyError(@() linspacen(-Inf,[],1,5),id)
            testCase.verifyError(@() linspacen("0",[],1,5),id)
            testCase.verifyError(@() linspacen(0,[],1+1i,5),id)
        end

        function linspacenInvalidCount(testCase)
            testCase.verifyError(@() linspacen(0,1,2,-1),...
                "linspacen:nMustBeNonnegativeInteger")
            testCase.verifyError(@() linspacen(0,1,2,2.5),...
                "linspacen:nMustBeNonnegativeInteger")
            testCase.verifyError(@() linspacen(0,1,2,missing),...
                "linspacen:nMustBeNonnegativeInteger")
        end

        function smallTrigonometricCounts(testCase)
            testCase.verifyEqual(cosspace(0,3,1),3,AbsTol=1e-14)
            testCase.verifyEqual(cosspace(0,3,0,0.5),3,AbsTol=1e-14)
            testCase.verifyEqual(sinspace(0,3,-1),3,AbsTol=1e-14)
            testCase.verifyEqual(sinspace(0,3,1,0.5),3,AbsTol=1e-14)
        end
    end
end
