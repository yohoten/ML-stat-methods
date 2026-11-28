% function [U,G] = surfer(root,n)
% SURFER  Create the adjacency graph of a portion of the Web.
%    [U,G] = surfer(root,n) starts at the URL root and follows
%    Web links until it forms an adjacency graph with n nodes.
%    U = a cell array of n strings, the URLs of the nodes.
%    G = an n-by-n sparse matrix with G(i,j)=1 if node j is linked to node i.
%
%    Example:  [U,G] = surfer('http://www.harvard.edu',500);
%    See also PAGERANK.
%
%    This function currently has two defects.  (1) The algorithm for
%    finding links is naive.  We just look for the string 'http:'.
%    (2) An attempt to read from a URL that is accessible, but very slow,
%    might take an unacceptably long time to complete.  In some cases,
%    it may be necessary to have the operating system terminate MATLAB.
%    Key words from such URLs can be added to the skip list in surfer.m.


root='http://www.scut.edu.cn';
n=10000;
sitefeature='.';
% sitefeature='scut.edu.cn';
startover=0;

% Initialize


if(startover)
    U = cell(n,1);
    hash = zeros(n,1);
    G = logical(sparse(n,n));
    m = 1;
    U{m} = root;
    hash(m) = hashfun(root);%simple hash
    j = 1;%j is pointer to incoming url
else
    load context;
end

while j < n
    
    % Try to open a page.
    
    try
                page = urlread(U{j});
%         page = urlread(U{j},'Timeout',.5);
    catch
        fprintf(' fail: %6.0f %s\n',j,U{j});
        j = j+1;%yet dead links count
        continue
    end
    
    %///////////////// Follow the links from the open page./////////////////
    www = strfind(page,'http://');% all the candidate urls in page j
	if(isempty(www))
	    fprintf(' dangling: %6.0f %s\n',j,U{j});
		continue;
	end
    for f = www
        
        %////////// A link starts with 'http:' and ends with the next strange character /////////////////
        
        w=min(f+50,length(page));%to confine search depth, candidate urls shouldn't be overlong
        e = min([      strfind(page(f:w),'"')    strfind(page(f:w),'''')     strfind(page(f:w),'<')     strfind(page(f:w),'>')     strfind(page(f:w),'&')    strfind(page(f:w),' ')  ...
            strfind(page(f:w),'#')      strfind(page(f:w),'\')    strfind(page(f:w),',')     strfind(page(f:w),'-->')      strfind(page(f:w),'target=')      strfind(page(f:w),'class=')       ]);
        if isempty(e), continue, end%not a valid url, so skip
        url = deblank(page(f:f+e-2));%f+e-2=f-1+e-1 due to matlab indexing convention
        url(url<' ') = '!';   % Nonprintable characters with ascii<32
        while url(end) == '/', url(end) = []; end %there forms a complete url
        
        % ////////////////////only include site range matches////////////
        skip = isempty(strfind(url,sitefeature));
        if skip
            continue;%skip this url
        end
        
        % ////////////////////Exclude the following EXACT matches////////////
        skip = skip | strcmp(url,'http:') | strcmp(url,'http:/') | strcmp(url,'http://') | strcmp(url,'http://www') | strcmp(url,'http://www.');
        
        %////////////// Look for links that should be skipped.///////////////
        
        skips = {'.gif','.jpg','.jpeg','.pdf','.css','.asp','.mwc','.ram', ...
            '.cgi','lmscadsi','cybernet','w3.org','google','yahoo', ...
            'scripts','netscape','shockwave','webex','fansonly',...
            '.JPG','.png','.js','.php','.kss','.ico','.rar','.zip','.swf','.exe','.doc','.wmv','.xml','.asp','.aspx','ow.ly','macromedia','twitter','facebook','youtube','adobe'};%new skip list
        skip = skip | any(url=='!') | any(url=='?') | any(url>126);%skip non-ascii or non-printable ascii characters
        
        k = 0;
        while ~skip && (k < length(skips))%the first condition is loop dependent
            k = k+1;
            skip = ~isempty(strfind(url,skips{k}));%no found no skip
        end
        
        if skip
            continue;%skip this url
        end
        
        %///////////// Check if page is already in url list./////////////////
        
        i = 0;
        htemp = hashfun(url);
        for k = find(hash(1:m) == htemp)';%hash match   % could be time consuming %transpose to form a row vector
            if strcmp(U{k},url)%check for url match
                i = k;% index of current url in buffer
                break%skip hash matching
            end
        end
        
        %////////// Add a new url to the graph if there are fewer than n. /////////////
        
        if (~i) && (m < n)% no hash match / buffer not full
            m = m+1;% # of existing urls
            U{m} = url;
            hash(m) = htemp;
            i = m;
        end
        
        % /////////////////Add a new link.////////////////////////////
        
        if i > 0
            G(i,j) = 1;
            fprintf(' %6.0f --> %6.0f   ',j,i);
            fprintf(' %-50s --> %s\n',U{j},U{i});
        end
    end
    
    j = j+1;
end

