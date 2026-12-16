function [m, n] = selectImportantVariables(iv, mask)
    % 选择重要变量的函数
    % 输入：
    %   iv - 重要性向量 (D×1)
    %   mask - 当前掩码 (1×D 或 D×1)
    % 输出：
    %   m, n - 选择的两个变量索引
    
    % 找到当前未被选择的变量（mask中为0的位置）
    unselected = find(mask == 0);
    
    if isempty(unselected)
        % 如果所有变量都被选择了，随机选择两个
        D = length(mask);
        candidates = 1:D;
        idx = randperm(D, 2);
        m = candidates(idx(1));
        n = candidates(idx(2));
        return;
    end
    
    % 获取未被选择变量的重要性值
    iv_unselected = iv(unselected);
    
    % 根据重要性值排序
    [~, sorted_idx] = sort(iv_unselected, 'ascend');
    
    % 确保至少有两个可选变量
    if length(unselected) >= 2
        m = unselected(sorted_idx(1));  % 重要性最小的
        n = unselected(sorted_idx(2));  % 重要性次小的
    else
        % 如果只有一个可选变量，随机选择另一个已选变量
        m = unselected(1);
        selected = find(mask == 1);
        if ~isempty(selected)
            n = selected(randi(length(selected)));
        else
            % 如果没有已选变量（理论上不应该发生）
            n = randi(length(iv));
        end
    end
end