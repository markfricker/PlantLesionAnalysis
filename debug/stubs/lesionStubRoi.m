classdef lesionStubRoi < handle
%LESIONSTUBROI  Stand-in for imrect / imline / impoly in headless legacy runs.
%   Holds a scripted position; wait() returns it immediately, resume()
%   does nothing. Created by the imrect / imline / impoly stubs.

    properties
        Position
    end

    methods
        function obj = lesionStubRoi(pos)
            obj.Position = pos;
        end

        function pos = wait(obj)
            pos = obj.Position;
        end

        function resume(~)
        end

        function pos = getPosition(obj)
            pos = obj.Position;
        end
    end
end
