function [Functionvalue1, calnum] = Calfunctionvalue_afterfix(pop1, CCC2, tt, Functionvalue1)
    calnum = length(tt);
    
    for i = 1:length(tt)
        idx = tt(i);
        
        % 重新计算
        [~, temp_Functionvalue, ~] = Task_Function1(pop1(idx,:), CCC2);
        
        % 🔥 只处理0或NaN的值，保持正常值不变
        if temp_Functionvalue(2) == 0 || isnan(temp_Functionvalue(2))
            temp_Functionvalue(2) = 0.1;  % 只替换有问题的值
        end
        
        Functionvalue1(idx, 1:2) = temp_Functionvalue;
    end
    
    % 🔥 最终检查：只处理仍然为0或NaN的值
    problem_indices = find(Functionvalue1(:,2) == 0 | isnan(Functionvalue1(:,2)));
    if ~isempty(problem_indices)
        Functionvalue1(problem_indices, 2) = -0.1;
    end
end