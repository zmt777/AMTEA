function [P, iv, sv, mask, Dec] = Init_Main_Population(N, D, S, test_adjacency, Task_Function1)
    % 初始化变量 - 仅支持离散变量
    iv = zeros(1, D); 
    score = zeros(S, D); 
    
    % Step 1: 计算变量重要性 (iv)
    for s = 1:S
        % 离散变量：生成全1矩阵（论文Algorithm 3第10行）
        Dec = ones(N, D);
        
        % 生成随机掩码（强制至少激活1个变量）
        mask = zeros(N, D);
        for n = 1:N
            active_vars = randperm(D, max(1, randi(D))); 
            mask(n, active_vars) = 1;
        end
        
        % 调用目标函数
        P_temp = Dec .* mask;
        try
            [~, obj_values, ~] = Task_Function1(P_temp, test_adjacency);
            if size(obj_values, 1) < N
                obj_values(end+1:N, :) = mean(obj_values, 1);
            end
        catch
            obj_values = zeros(N, 1);
        end
        
        % 更新变量重要性得分
        for j = 1:D
            active_idx = find(mask(:, j));
            if ~isempty(active_idx)
                score(s, j) = mean(obj_values(active_idx));
            else
                score(s, j) = Inf; 
            end
        end
    end
    
    % 计算最终重要性
    iv = sum(score, 1, 'omitnan');
    if all(isinf(iv)) || isempty(iv)
        iv = rand(1, D);
    end
    
    % Step 2: 生成主种群 - 离散变量
    % 离散变量：使用全1矩阵（论文Algorithm 3第10行）
    Dec = ones(N, D);
    
    % 生成掩码 - 根据变量重要性选择激活的变量
    mask = zeros(N, D);
    for n = 1:N
        % 确定稀疏度（激活变量数量）
        sparsity_degree = max(1, round(0.1 * D * rand() + 0.05 * D)); % 5%-15%的变量激活
        
        % 选择最重要的变量激活（论文思想）
        [~, sorted_idx] = sort(iv, 'descend');
        mask(n, sorted_idx(1:sparsity_degree)) = 1;
        
        % 添加随机扰动增强多样性
        if rand() < 0.05
            flip_pos = randi(D);
            mask(n, flip_pos) = ~mask(n, flip_pos);
        end
    end
    
    % 确保种群维度
    P = Dec .* mask;
    sv = sum(mask, 2) / D;  % 稀疏度向量
    
    % 最终验证
    assert(size(P,1)==N && size(P,2)==D, '种群维度错误: 应为%d×%d, 实际为%d×%d', N,D,size(P,1),size(P,2));
end