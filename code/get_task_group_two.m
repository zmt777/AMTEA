function [S, current_iv, current_sv] = get_task_group_six(i, migration_type, main_tasks, auxiliary_tasks_1, auxiliary_tasks_4, iv, sv)
    S = [];
    current_iv = iv{i};  % 当前任务的变量重要性（向量）
    current_sv = sv{i};  % 当前任务的稀疏度（标量）
    
    switch migration_type
        case 'main_aux_within_group'
            % 第一阶段：主任务与各自的辅助任务组内互相迁移
            if ismember(i, main_tasks)
                % 主任务迁移到自己的辅助任务
                if i == 1
                    S = auxiliary_tasks_1;
                    % 合并变量重要性：取平均值
                    aux_iv = [];
                    for aux_idx = auxiliary_tasks_1
                        aux_iv = [aux_iv; iv{aux_idx}];
                    end
                    current_iv = mean([current_iv; mean(aux_iv, 1)], 1);
                    
                elseif i == 4
                    S = auxiliary_tasks_4;
                    % 合并变量重要性：取平均值
                    aux_iv = [];
                    for aux_idx = auxiliary_tasks_4
                        aux_iv = [aux_iv; iv{aux_idx}];
                    end
                    current_iv = mean([current_iv; mean(aux_iv, 1)], 1);
                end
                
            elseif ismember(i, auxiliary_tasks_1)
                % 辅助任务1组迁移到主任务1和其他辅助任务
                S = [1, setdiff(auxiliary_tasks_1, i)];
                % 合并变量重要性：取平均值
                group_iv = [iv{1}];
                for aux_idx = setdiff(auxiliary_tasks_1, i)
                    group_iv = [group_iv; iv{aux_idx}];
                end
                current_iv = mean([current_iv; mean(group_iv, 1)], 1);
                
            elseif ismember(i, auxiliary_tasks_4)
                % 辅助任务4组迁移到主任务4和其他辅助任务
                S = [4, setdiff(auxiliary_tasks_4, i)];
                % 合并变量重要性：取平均值
                group_iv = [iv{4}];
                for aux_idx = setdiff(auxiliary_tasks_4, i)
                    group_iv = [group_iv; iv{aux_idx}];
                end
                current_iv = mean([current_iv; mean(group_iv, 1)], 1);
            end
    end
end