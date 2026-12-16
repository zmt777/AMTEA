function [P,FrontNo1,FrontNo4] = SKT_final(P,OffMask,OffDec, iv, sv, rho, D, test_adjacency,N)
    % 定义任务分组
    main_tasks = [1, 4];           % 主任务
auxiliary_tasks_1 = [2, 3];    % 任务1的辅助任务
auxiliary_tasks_4 = [5, 6];    % 任务4的辅助任务

%% 2. 主迁移循环 - 修改为2个任务的迁移策略
for migration_phase = 1:2  % 两个迁移阶段
    if migration_phase == 1
        migration_type = 'main_aux_within_group';
        % 第一阶段：主任务与各自的辅助任务组内互相迁移
        % 任务1组：任务1 ↔ 任务2 ↔ 任务3
        % 任务4组：任务4 ↔ 任务5 ↔ 任务6
        
    elseif migration_phase == 2
        migration_type = 'main_to_main';
        % 第二阶段：主任务之间进行知识迁移
        % 任务1 ↔ 任务4
    end
    
    fprintf('迁移阶段 %d: %s\n', migration_phase, migration_type);
    
    % 初始化O数组，包含所有6个任务
    O = cell(1, 6);
    
    % 根据迁移类型执行相应的迁移逻辑
    switch migration_type
        case 'main_aux_within_group'
            % 执行组内主任务与辅助任务的互相迁移
            % 任务1组的迁移 (任务1, 2, 3)
            for target_task = [1, 2, 3]
                [S, current_iv, current_sv] = get_task_group_two(target_task, migration_type, main_tasks, auxiliary_tasks_1, auxiliary_tasks_4, iv, sv);
                leader_mask = build_leader_mask(S, OffMask, D);
                O{target_task} = generate_offspring(target_task, S, OffDec, OffMask, leader_mask, current_iv, current_sv, rho, D);
            end
            
            % 任务4组的迁移 (任务4, 5, 6)
            for target_task = [4, 5, 6]
                [S, current_iv, current_sv] = get_task_group_two(target_task, migration_type, main_tasks, auxiliary_tasks_1, auxiliary_tasks_4, iv, sv);
                leader_mask = build_leader_mask(S, OffMask, D);
                O{target_task} = generate_offspring(target_task, S, OffDec, OffMask, leader_mask, current_iv, current_sv, rho, D);
            end
            
        case 'main_to_main'
            % 执行主任务之间的迁移 (只处理任务1和4)
            for target_task = [1, 4]
                [S, current_iv, current_sv] = get_task_group_two(target_task, migration_type, main_tasks, auxiliary_tasks_1, auxiliary_tasks_4, iv, sv);
                leader_mask = build_leader_mask(S, OffMask, D);
                O{target_task} = generate_offspring(target_task, S, OffDec, OffMask, leader_mask, current_iv, current_sv, rho, D);
            end
            
            % 对于辅助任务，不进行迁移或者使用其他策略
            for target_task = [2, 3, 5, 6]
                O{target_task} = []; % 或者保持原样
            end
    end
    
    %% 处理生成的迁移解
    for task_idx = 1:6
    if ~isempty(O{task_idx})
        % 获取当前任务的所有个体数
        num_individuals = length(O{task_idx});
        
        % 初始化当前任务的存储
        current_dec = zeros(num_individuals, D);  % D是决策变量维度
        current_mask = zeros(num_individuals, D);
        
        % 提取每个个体的数据
        for indiv_idx = 1:num_individuals
            current_dec(indiv_idx, :) = O{task_idx}(indiv_idx).dec;
            current_mask(indiv_idx, :) = O{task_idx}(indiv_idx).mask;
        end
        
        % 更新O为数值矩阵（与P类型一致）
        O{task_idx} = current_dec .* current_mask;
    else
        % 如果O为空，初始化为空矩阵
        O{task_idx} = [];
    end
end

%% 2.4 环境选择
% 现在P和O都是数值矩阵，可以安全合并
P = cellfun(@(p, o) [p; o], P, O, 'UniformOutput', false);

% 计算目标函数值
[~, Functionvalue1, Calnum] = Task_Function1(P{1,1}, test_adjacency); 
[~, Functionvalue2, Calnum] = Task_Function2(P{1,2}, test_adjacency); 
[~, Functionvalue3, Calnum] = Task_Function3(P{1,3}, test_adjacency); 
[~, Functionvalue4, Calnum] = Task_Function4(P{1,4}, test_adjacency); 
[~, Functionvalue5, Calnum] = Task_Function5(P{1,5}, test_adjacency); 
[~, Functionvalue6, Calnum] = Task_Function6(P{1,6}, test_adjacency);

% 环境选择 - 确保返回N=300个个体
[P{1}, FrontNo1, CrowdDis1] = SparseEA_EnvironmentalSelection1(P{1,1}, Functionvalue1(:,2), N);
[P{4}, FrontNo4, CrowdDis4] = SparseEA_EnvironmentalSelection1(P{1,4}, Functionvalue4(:,2), N);
[P{2}, FrontNo2, CrowdDis2] = SparseEA_EnvironmentalSelection1(P{1,2}, Functionvalue2, N);
[P{3}, FrontNo3, CrowdDis3] = SparseEA_EnvironmentalSelection1(P{1,3}, Functionvalue3, N);
[P{5}, FrontNo5, CrowdDis5] = SparseEA_EnvironmentalSelection1(P{1,5}, Functionvalue5, N);
[P{6}, FrontNo6, CrowdDis6] = SparseEA_EnvironmentalSelection1(P{1,6}, Functionvalue6, N);
               
                 end
              
