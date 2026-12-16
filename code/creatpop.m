  function pop=creatpop(popnum,D,D_score,g)
        %% 选择两个一定相连的基因
        pop=zeros(popnum,D);
        rows = numel(g);  % 获取 g 中元素的个数
nCols = 2;  % 假设我们要拼接成每行 2 个数据（因为大部分是 1x2）
gg = zeros(rows, nCols);  % 初始化一个矩阵，大小为 rows x nCols

for i = 1:rows
    if numel(g{i}) == 1  % 如果是 1x1 数组
        gg(i,:) = [g{i}, g{i}];  % 将其扩展为 1x2
    else
        gg(i,:) = g{i};  % 如果已经是 1x2，直接赋值
    end
end
%         gg = cell2mat(g);
        %% 剩下的随机选择
        for h=1:popnum
            mustselectnum_position=randperm(size(gg,1),1);  %% 选择两个一定相连的基因置为1
            mustselectnum=gg(mustselectnum_position,:);
            pop(h,mustselectnum)=1;
            D_score(mustselectnum)=0;
            canditateD=find(D_score~=0);
            min_D_score=D_score;
            gennum=round(0.9*rand*size(canditateD,1));
            for j=1:gennum
                canditateD=find(min_D_score~=0);   %% 使之前选过的基因不在参与选择
                variables=randperm(size(canditateD,1),2);
                if D_score(canditateD(variables(1)))>D_score(canditateD(variables(2)))
                    pop(h,canditateD(variables(1)))=1;
                    min_D_score(canditateD(variables(1)))=0;
                else
                    pop(h,canditateD(variables(2)))=1;
                    min_D_score(canditateD(variables(2)))=0;
                end
            end
        end