 function CVvalue = Calcons(popnum, Cnum, g, Dimension)
    cv = zeros(Cnum, 1);
    CVvalue = zeros(popnum, 1);
    
    for i = 1:popnum
        ind = Dimension(i,:);  % 获取当前个体的维度
        % 提前计算 g{j} 索引的子集（如果g{j}的维度较大）
        indSubsets = cellfun(@(idx) ind(idx), g, 'UniformOutput', false); % 缓存g{j}的计算
        % 对每个约束条件进行计算
        for j = 1:Cnum
            cv(j) = max(1 - sum(indSubsets{j}), 0);
        end
        % 总约束违反度
        CVvalue(i) = sum(cv);
    end
end