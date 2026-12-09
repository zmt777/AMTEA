function [P, iv, sv, mask, Dec] = Init_Main_Population1(N, D, S, test_adjacency, Task_Function)
    iv = zeros(1, D); 
    score = zeros(S, D); 
    
    % Step 1: 改进的重要性评估（增加区分度）
    for s = 1:S
        % 关键改进：离散变量随机化
        Dec = randi([0, 1], N, D);  % 改为0-1随机矩阵
        
        % 生成掩码
        mask = zeros(N, D);
        for n = 1:N
            active_vars = randperm(D, max(1, randi(round(D*0.3))));
            mask(n, active_vars) = 1;
        end
        
        P_temp = Dec .* mask;
        obj_values = Task_Function(P_temp, test_adjacency);
        
        % 改进的重要性计算：增加随机扰动避免相同评分
        for j = 1:D
            active_idx = find(mask(:, j));
            if ~isempty(active_idx)
                base_score = mean(obj_values(active_idx));
                % 添加小的随机扰动，确保重要性有区分度
                score(s, j) = base_score + rand() * 1e-10;
            else
                score(s, j) = -Inf; % 未激活变量给最低分
            end
        end
    end
    
    % 计算iv（保持确定性但确保有区分度）
    iv = sum(score, 1, 'omitnan');
    
    % 如果iv还有相同值，添加微小扰动
    if length(unique(iv)) < D
        iv = iv + (1:D) * 1e-12; % 确保每个维度都有微小差异
    end
    
    % Step 2: 保持排序选择（确保重要变量被选中）
    Dec = randi([0, 1], N, D); % 离散变量随机初始化
    
    mask = zeros(N, D);
    for n = 1:N
        % 自适应稀疏度
        base_sparsity = max(1, round(0.1 * D));
        sparsity_degree = base_sparsity + randi(round(0.05 * D)); % 5%的随机变化
        
        % 保持排序选择 - 确保选择最重要的变量
        [~, sorted_idx] = sort(iv, 'descend');
        mask(n, sorted_idx(1:sparsity_degree)) = 1;
        
        % 增加小范围随机扰动（保持核心重要变量的同时增加多样性）
        if rand() < 0.3  % 30%的概率进行微调
            % 只在后50%的变量中进行扰动，保护前50%的重要变量
            perturb_range = sorted_idx(round(sparsity_degree*0.5)+1:end);
            if ~isempty(perturb_range)
                flip_count = min(2, length(perturb_range));
                flip_pos = perturb_range(randperm(length(perturb_range), flip_count));
                mask(n, flip_pos) = ~mask(n, flip_pos);
            end
        end
    end
    
    P = Dec .* mask;
    sv = sum(mask, 2) / D;
    
    assert(size(P,1)==N && size(P,2)==D, '维度错误');
end