function urlin(k,G,U)
%display the urls that link to the k-th url %i.e. the in-links for the k-th link
fprintf('#################################################################\n');
fprintf('%s %s\n','In-links for ',U{k});
fprintf('#################################################################\n');
for n= find(G(k,:))
      disp(sprintf(' %4.0f  %s', ...
         n,U{n}))
end

