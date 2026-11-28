function urlout(k,G,U)
%display the urls that are linked to from the k-th url %i.e. the out-links for the k-th link
fprintf('#################################################################\n');
fprintf('%s %s\n','Out-links for ',U{k});
fprintf('#################################################################\n');
for n= find(G(:,k))'
      disp(sprintf(' %4.0f  %s', ...
         n,U{n}))
end

