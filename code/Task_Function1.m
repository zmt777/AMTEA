function [functionvalue, Functionvalue, calnum] = Task_Function1(Population, test_adjacency)
    N = size(Population, 1);
    Functionvalue = zeros(N, 2);  % [节点数, 预警分数]
    functionvalue = zeros(N, 7);  % 增加一列存储中间值
    calnum = 0;
    
    for i = 1:N
        % 1. 计算选中节点数（第一列）
        selected_nodes = sum(Population(i, :));
        Functionvalue(i, 1) = selected_nodes;
        functionvalue(i, 1) = selected_nodes;  % 节点数存储在functionvalue第1列
        
        % 2. 提取子矩阵
        a = find(Population(i, :) == 1);
        if isempty(a)
            % 处理没有选中节点的情况
            Functionvalue(i, 2) = 0;
            continue;
        end
        
        matrix = test_adjacency(a, :);
        inmatrix = matrix(:, a);
        genin = nonzeros(inmatrix);
        
        % 3. 计算内部边统计量
        if ~isempty(genin)
            functionvalue(i, 2) = abs(mean(genin));    % 内部边均值
            functionvalue(i, 3) = std(genin);          % 内部边标准差
        else
            functionvalue(i, 2) = 0;
            functionvalue(i, 3) = 0;
        end
        
        % 4. 计算外部边统计量
        gen = nonzeros(matrix);
        genout = setdiff(gen, genin);
        
        if ~isempty(genout)
            functionvalue(i, 4) = abs(mean(genout));   % 外部边均值
        else
            functionvalue(i, 4) = 0;
        end
        
        % 5. 计算预警分数（保护除零）
        if functionvalue(i, 4) ~= 0  % 避免除以零
            internal_product = functionvalue(i, 2) * functionvalue(i, 3);
            warning_score = internal_product / functionvalue(i, 4);
        else
            warning_score = 0;
        end
        
        functionvalue(i, 5) = warning_score;
        Functionvalue(i, 2) = -round(warning_score * 100) / 100;  % 预警分数
        
        calnum = i;
    end
end