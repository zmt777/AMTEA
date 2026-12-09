function [functionvalue1, Functionvalue1, calnum] = Task_Function41(pop, CCC2)
    Functionvalue1 = zeros(size(pop, 1), 4); % 4 columns: gene count, edge entropy, critical centrality entropy, combined
    functionvalue1 = zeros(size(pop, 1), 3); % edge, critical_centrality, average
    calnum = 0;
    
    for j = 1:size(pop, 1)
        try
            a = find(pop(j, :) == 1);
            if isempty(a)
                % 处理空选择的情况
                Functionvalue1(j, 1) = 0;
                functionvalue1(j, :) = [0, 0, 0];
                Functionvalue1(j, 2:4) = [0, 0, 0];
                continue;
            end
            
            matrix = CCC2(a, :);
            inmatrix = matrix(:, a);
            genin = nonzeros(inmatrix);
            Functionvalue1(j, 1) = length(a);
            
            % 初始化
            entropy_history = 0;  % 边熵
            critical_entropy = 0; % 关键节点集中度熵
            
            if ~isempty(genin)
                % 边熵计算（保持不变）
                WK = genin; 
                WKK = sum(genin, 'all');
                
                if WKK > 0
                    p = WK / WKK;
                    % 确保p是列向量
                    if size(p, 1) == 1
                        p = p';
                    end
                    
                    % 限制最大300个元素
                    if length(p) > 300
                        p = p(1:300);
                    end
                    
                    % 计算边熵
                    p_nonzero = p(p > 0);
                    if ~isempty(p_nonzero)
                        entropy_history = -sum(p_nonzero .* log10(p_nonzero + eps));
                        % 标准化
                        max_entropy = log10(length(p_nonzero) + eps);
                        if max_entropy > 0
                            entropy_history = entropy_history / max_entropy;
                        end
                    end
                end
                
                % ========== 关键节点集中度熵计算 ==========
                critical_entropy = calculate_critical_centrality_entropy(a, CCC2);
                
            end
            
            % Store results for each j
            functionvalue1(j, 1) = entropy_history;
            functionvalue1(j, 2) = critical_entropy;
            functionvalue1(j, 3) = mean([entropy_history, critical_entropy]);
            
            Functionvalue1(j, 2) = -entropy_history;
            Functionvalue1(j, 3) = -critical_entropy;
            Functionvalue1(j, 4) = mean([entropy_history, critical_entropy]);
            
        catch ME
            % 处理任何未预期的错误
            fprintf('警告: 个体 %d 计算出错: %s\n', j, ME.message);
            Functionvalue1(j, 1) = length(a);
            functionvalue1(j, :) = [0, 0, 0];
            Functionvalue1(j, 2:4) = [0, 0, 0];
        end
        
        calnum = j; % 记录当前计算的行数
    end
    
    Functionvalue1 = [Functionvalue1(:,1), Functionvalue1(:,4)];
end

%% 关键节点集中度熵计算函数
function centrality_entropy = calculate_critical_centrality_entropy(selected_nodes, CCC2)
    % 临界状态：少数节点连接异常增强
    
    subgraph = CCC2(selected_nodes, selected_nodes);
    
    if isempty(subgraph) || length(selected_nodes) <= 1
        centrality_entropy = 0;
        return;
    end
    
    % 计算节点连接强度（加权度）
    node_strengths = sum(subgraph, 2);
    
    % 如果所有节点强度为0，返回0
    if all(node_strengths == 0)
        centrality_entropy = 0;
        return;
    end
    
    % 计算节点强度的基尼系数（衡量不平等性）
    sorted_strengths = sort(node_strengths);
    n = length(sorted_strengths);
    cumulative = cumsum(sorted_strengths);
    total = cumulative(end);
    
    if total == 0
        centrality_entropy = 0;
        return;
    end
    
    % 基尼系数计算公式
    gini = (n + 1 - 2 * sum(cumulative) / total) / n;
    
    % 基尼系数越大（越不平等），越接近临界状态
    % 直接使用基尼系数作为关键节点集中度熵
    centrality_entropy = gini;
    
    % 确保在合理范围内
    centrality_entropy = max(0, min(1, centrality_entropy));
end