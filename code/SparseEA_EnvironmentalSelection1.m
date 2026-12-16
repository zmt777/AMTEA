function [Population, FrontNo, CrowdDis] = SparseEA_EnvironmentalSelection1(Population, Objs, N)
    % 环境选择函数，Population为纯double数据矩阵
    % 假设Population的每一行是一个二进制掩码（0和1）
    
    %% 非支配排序（基于目标值）
    [FrontNo, MaxFNo] = NDSort(Objs, N);
    Next = FrontNo < MaxFNo;

    CrowdDis = zeros(size(FrontNo));
    
    for i = 1:MaxFNo
        currentFront = find(FrontNo == i);
        if isempty(currentFront), continue; end
        
        % 基础拥挤距离（目标空间）
        frontObjs = Objs(currentFront, :);
        objRange = max(frontObjs) - min(frontObjs);
        objRange(objRange==0) = 1;
        
        if size(frontObjs, 1) > 2
            [~, sortedIdx] = sortrows(frontObjs);
            
            CrowdDis(currentFront(sortedIdx(1))) = Inf;
            CrowdDis(currentFront(sortedIdx(end))) = Inf;
            
            for j = 2:length(currentFront)-1
                CrowdDis(currentFront(sortedIdx(j))) = ...
                    sum((frontObjs(sortedIdx(j+1),:) - frontObjs(sortedIdx(j-1),:)) ./ objRange);
            end
        else
            CrowdDis(currentFront) = 1;
        end
        
        % 计算稀疏性评分（假设Population是0-1矩阵）
        maskScores = sum(Population(currentFront, :), 2) ./ size(Population, 2);
        CrowdDis(currentFront) = 0.7*CrowdDis(currentFront) + 0.3*maskScores;
    end

    %% 最后一层筛选
    Last = find(FrontNo == MaxFNo);
    if ~isempty(Last) && (N - sum(Next)) > 0
        [~, rank] = sort(CrowdDis(Last), 'descend');
        selectCount = min(N - sum(Next), length(Last));
        Next(Last(rank(1:selectCount))) = true;
    end

    %% 输出筛选结果
    Population = Population(Next, :);
    FrontNo = FrontNo(Next);
    CrowdDis = CrowdDis(Next);
end