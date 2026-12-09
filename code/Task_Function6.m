function [functionvalue1, Functionvalue1_col3, calnum] = Task_Function6(pop, CCC2)
    Functionvalue1 = zeros(size(pop, 1), 4);
    functionvalue1 = zeros(size(pop, 1), 3);
    calnum = 0;
    
    num_nodes = size(CCC2, 1);
    
    % 每次调用都重新计算邻居信息（更安全但稍慢）
    node_neighbors = cell(num_nodes, 1);
    for node_i = 1:num_nodes
        neighbors = find(CCC2(node_i, :) > 0);
        node_neighbors{node_i} = neighbors;
    end
    
    for j = 1:size(pop, 1)
        a = find(pop(j, :) == 1);
        
        % 安全检查：过滤无效节点索引
        valid_nodes = a(a >= 1 & a <= num_nodes);
        if isempty(valid_nodes)
            % 处理无效情况
            Functionvalue1(j, :) = [sum(pop(j, :)), -eps, -eps, eps];
            functionvalue1(j, :) = [eps, eps, eps];
            continue;
        end
        a = valid_nodes;
        
        matrix = CCC2(a, :);
        inmatrix = matrix(:, a);
        genin = nonzeros(inmatrix);
        Functionvalue1(j, 1) = sum(pop(j, :));
        
        entropy_history = eps;
        V = eps;
        
%         if ~isempty(genin)
%             % 边熵计算（保持不变）
%             WK = genin; 
%             WKK = sum(genin, 'all');
% 
%             if WKK > 0
%                 p = WK / WKK;
%                 if size(p, 1) == 1
%                     p = p';
%                 end
% 
%                 if length(p) > 300
%                     p = p(1:300);
%                 end
% 
%                 p_nonzero = p(p > 0);
%                 if ~isempty(p_nonzero)
%                     entropy_history = -sum(p_nonzero .* log10(p_nonzero + eps));
%                     entropy_history = entropy_history / log10(length(p_nonzero) + eps);
%                 end
%             end
% 
%            % 节点熵计算（最简版）
% selected_nodes = a;
% node_entropies = zeros(length(selected_nodes), 1);
% 
% for node_idx = 1:length(selected_nodes)
%     current_node = selected_nodes(node_idx);
% 
%     % 直接获取所有连接权重
%     node_weights = CCC2(current_node, :);
%     node_weights = node_weights(node_weights > 0);
% 
%     % 计算熵值
%     total_weight = sum(node_weights) + eps;  % 防止除零
%     p = node_weights / total_weight;
%     entropy_val = -sum(p .* log10(p + eps));
% 
%     % 直接赋值，不检查条件
%     node_entropies(node_idx) = max(entropy_val, eps);
% end
% 
% % 计算平均值
% V = mean(node_entropies);
if ~isempty(genin)
    WKK = sum(genin, 'all');
    p = genin / WKK;
    p_nonzero = p(p > 0);
    
    if ~isempty(p_nonzero)
        % 基础熵
        base_entropy = -sum(p_nonzero .* log10(p_nonzero + eps));
        base_entropy = base_entropy / log10(length(p_nonzero) + eps);
        
        % 增加权重变异系数作为调节因子
        weight_std = std(genin);
        weight_mean = mean(genin);
        if weight_mean > 0
            cv = weight_std / weight_mean;  % 变异系数
        else
            cv = 0;
        end
        
        % 结合变异系数的熵值
        enhanced_entropy = base_entropy * (1 + cv);
        
        entropy_history = enhanced_entropy;
    end
end
            
%           % 节点熵计算（最简版）
% % 节点熵计算（修正版）- 在选中子网内计算
% selected_nodes = a;
% node_entropies = zeros(length(selected_nodes), 1);
% 
% for node_idx = 1:length(selected_nodes)
%     current_node = selected_nodes(node_idx);
% 
%     % 只计算当前节点与选中子网内其他节点的连接
%     node_weights = CCC2(current_node, selected_nodes);
%     node_weights = node_weights(node_weights > 0);
% 
%     if length(node_weights) >= 2  % 至少需要2个有效连接
%         total_weight = sum(node_weights) + eps;
%         p = node_weights / total_weight;
%         entropy_val = -sum(p .* log10(p + eps));
% 
%         % 归一化
%         entropy_val = entropy_val / log10(length(node_weights) + eps);
%         node_entropies(node_idx) = max(entropy_val, eps);
%     else
%         node_entropies(node_idx) = eps;
%     end
% end
% 
% V = mean(node_entropies);
% 节点熵计算（标准修正版）
% selected_nodes = a;
% node_entropies = zeros(length(selected_nodes), 1);
% 
% % 关键：在选中子网内计算
% sub_net = CCC2(selected_nodes, selected_nodes);
% 
% for node_idx = 1:length(selected_nodes)
%     % 只考虑与子网内其他节点的连接
%     node_weights = sub_net(node_idx, :);
%     node_weights(node_idx) = 0;  % 移除自连接
%     valid_weights = node_weights(node_weights > 0);
% 
%     if length(valid_weights) >= 2
%         total_weight = sum(valid_weights) + eps;
%         p = valid_weights / total_weight;
% 
%         % 节点熵计算
%         entropy_val = -sum(p .* log10(p + eps));
%         entropy_val = entropy_val / log10(length(valid_weights) + eps);
% 
%         node_entropies(node_idx) = entropy_val;
%     else
%         node_entropies(node_idx) = eps;
%     end
% end
% 
% % 计算平均节点熵
% V = mean(node_entropies);
     % 节点熵也应该基于全局视角
selected_nodes = a;
sub_net = CCC2(selected_nodes, selected_nodes);

if length(selected_nodes) >= 3
    % 方法1: 基于节点在子网内的重要性分布计算熵
    node_centralities = zeros(length(selected_nodes), 1);
    
    % 计算每个节点的特征向量中心性（近似）
    for i = 1:length(selected_nodes)
        % 节点强度（加权度）
        strength = sum(sub_net(i, :));
        % 邻居强度
        neighbors = find(sub_net(i, :) > 0);
        neighbor_strength = sum(sum(sub_net(neighbors, :)));
        node_centralities(i) = strength * (1 + neighbor_strength / (length(neighbors) + eps));
    end
    
    % 基于节点重要性分布计算熵
    total_centrality = sum(node_centralities);
    if total_centrality > 0
        p_nodes = node_centralities / total_centrality;
        p_nonzero = p_nodes(p_nodes > 0);
        if length(p_nonzero) >= 2
            V = -sum(p_nonzero .* log10(p_nonzero + eps));
            V = V / log10(length(p_nonzero) + eps);
        else
            V = eps;
        end
    else
        V = eps;
    end
else
    V = eps;
end   
        % 存储结果
        functionvalue1(j, 1) = entropy_history;
        functionvalue1(j, 2) = V;
        functionvalue1(j, 3) = mean([entropy_history, V]);
        
        Functionvalue1(j, 2) = -entropy_history;
        Functionvalue1(j, 3) = -round(V * 100) / 100;
        Functionvalue1(j, 4)=entropy_history * V; 
        
        calnum = j;
    end
     Functionvalue1_col3 = Functionvalue1(:, 3);
end
