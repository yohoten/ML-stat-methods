function x = pagerank(U,G,w,p)
% PAGERANK  Google's PageRank
% pagerank(U,G,p) uses the URLs and adjacency matrix produced by SURFER,
% together with a damping factory p, (default is .85), to compute and plot
% a bar graph of page rank, and print the dominant URLs in page rank order.
% x = pagerank(U,G,p) returns the page ranks instead of printing.
% See also SURFER, SPY.

if nargin < 4, p = .85; end

% Eliminate any self-referential links

G = G - diag(diag(G));
  
% c = out-degree, r = in-degree

[n,n] = size(G);
c = sum(G,1);
r = sum(G,2);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  naive method  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Scale column sums to be 1 (or 0 where there are no out links).
% 
% k = find(c~=0);
% D = sparse(k,k,1./c(k),n,n);
% 
% % Solve (I - p*G*D)*x = e
% 
% e = ones(n,1);
% I = speye(n,n);
% x = (I - p*G*D)\e;
% 
% % Normalize so that sum(x) == 1.
% 
% x = x/sum(x);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  Inverse iteration method  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %Scale column sums to be 1 (or 0 where there are no out links).
% 
% k = find(c~=0);
% D = sparse(k,k,1./c(k),n,n);
% 
% % Solve (I - A)*x = e
% 
% e = ones(n,1);
% A = p*G*D + (1-p)/n;
% I = speye(n,n);
% x = (I - A)\e;
% 
% % Normalize so that sum(x) == 1.
% 
% x = x/sum(x);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  Power method  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[x,cnt] = pagerankpow(G);


% Bar graph of page rank.

shg
bar(x)
title('Page Rank')
figure

% Print URLs in page rank order.

if nargout < 1
   [ignore,q] = sort(-x);
   disp('  Rank   No.    PR     in   out  url')
   k = 1;
   while (k <= w)
      j = q(k);
      disp(sprintf(' %4.0f  %4.0f %8.4f %4.0f %4.0f  %s', ...
         k,j,x(j),full(r(j)),full(c(j)),U{j}))
      k = k+1;
   end
end
