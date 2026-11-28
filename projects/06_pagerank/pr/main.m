close all;clc

if(~exist('G','var') && ~exist('U','var'))
    load hg5000;
end

% pagerank(U,G,length(U));
pagerank(U,G,500);
spy(G);
