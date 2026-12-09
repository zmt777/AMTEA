function [FrontNo, CrowdDis] = m_non_domination_scd_sort3(obj)
% 纯三目标非支配排序（无 Hamming）
[N, M] = size(obj); % M 是目标数
FrontNo = zeros(N,1);
CrowdDis = zeros(N,1);

% 1. 非支配排序（三目标）
dominatedCount = zeros(N,1);
rank = zeros(N,1);
for i = 1:N
    for j = 1:N
        if i ~= j
            if all(obj(j,:) >= obj(i,:)) && any(obj(j,:) > obj(i,:))
                dominatedCount(i) = dominatedCount(i) + 1;
            end
        end
    end
    if dominatedCount(i) == 0
        rank(i) = 1;
        FrontNo(i) = 1;
    end
end

% 逐层提取前沿
currentFront = find(FrontNo == 1);
while ~isempty(currentFront)
    nextFront = [];
    for i = currentFront.'
        for j = 1:N
            if i ~= j
                if all(obj(i,:) >= obj(j,:)) && any(obj(i,:) > obj(j,:)) && rank(j) == 0
                    rank(j) = rank(i) + 1;
                    nextFront = [nextFront; j];
                end
            end
        end
    end
    currentFront = nextFront;
    FrontNo(currentFront) = rank(currentFront);
end

% 2. 纯目标空间拥挤距离（无 Hamming）
maxFront = max(FrontNo);
for f = 1:maxFront
    frontIdx = find(FrontNo == f);
    numFront = numel(frontIdx);
    if numFront < 3
        CrowdDis(frontIdx) = inf;
        continue;
    end
    frontObj = obj(frontIdx,:);
    CrowdDisFront = zeros(numFront, 1);
    for m = 1:M % 对每个目标分别计算
        [~, ord] = sort(frontObj(:,m));
        CrowdDisFront(ord(1)) = inf;
        CrowdDisFront(ord(end)) = inf;
        for i = 2:numFront-1
            if isinf(CrowdDisFront(ord(i)))
                continue;
            end
            range = max(frontObj(:,m)) - min(frontObj(:,m));
            if range < eps
                continue;
            end
            CrowdDisFront(ord(i)) = CrowdDisFront(ord(i)) + ...
                (frontObj(ord(i+1),m) - frontObj(ord(i-1),m)) / range;
        end
    end
    CrowdDis(frontIdx) = CrowdDisFront;
end
end