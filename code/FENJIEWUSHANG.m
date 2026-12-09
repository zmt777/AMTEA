function pop1 = FENJIEWUSHANG()
warning off

%% 设置并行池
if isempty(gcp('nocreate'))
    parpool('local'); % 根据您的系统配置调整工作进程数
end

%% 8-10 无约束的多模态，两个目标函数分别是基因个数和临界函数,对每个病人跑30次得到的结果重新进行Pareto排序。
parfor fnum = 50:106
    % 为每个并行工作进程创建独立变量
    try
        % 加载数据
        data = load(['D:\xwechat_files\wxid_di09hmtdumcp22_2e96\msg\file\2026-11\BRCA_node_net_reduced_500(3)\BRCA_node_net_reduced_500\DE_BRCA_sample_result_' num2str(fnum) '']);
        fprintf('开始处理病人 %d/%d\n', fnum, 15);
        
        test_adjacency = data.subnetwork_adjacency;
        D = size(test_adjacency, 1);
        experiment_num = 5;
        test_net = zeros(D, D);
        test_net(test_adjacency ~= 0) = 1;
        
        %% 求解约束矩阵
        Cons = CONS(test_net);
        Cons(all(Cons == 0, 2), :) = [];
        cons = Cons;
        Cnum = size(cons, 1);
        g = cell(Cnum, 1);
        for h = 1:Cnum
            g{h} = find(cons(h, :) == 1);
        end
        
        %% 计算每个维度的度
        Dimension = eye(D, D);
        CV_num = Calcons(D, Cnum, g, Dimension);
        D_score = abs(CV_num - Cnum);
        Non_dominated_sol = cell(experiment_num, 1);
        Non_dominated_sol1 = cell(experiment_num, 1);
        Max_CalNum = 30000;
        
        %% 产生种群
        popnum = 300;
        Population = creatpop(popnum, D, D_score, g);
        S = 5;
        
        [P1, iv1, sv1, mask1, Dec1] = Init_Main_Population(popnum, D, S, test_adjacency, @Task_Function1);
        [P2, iv2, sv2, mask2, Dec2] = Init_Main_Population1(popnum, D, S, test_adjacency, @Task_Function2);
        [P3, iv3, sv3, mask3, Dec3] = Init_Main_Population1(popnum, D, S, test_adjacency, @Task_Function3);
        [P4, iv4, sv4, mask4, Dec4] = Init_Main_Population(popnum, D, S, test_adjacency, @Task_Function4);
        [P5, iv5, sv5, mask5, Dec5] = Init_Main_Population1(popnum, D, S, test_adjacency, @Task_Function5);
        [P6, iv6, sv6, mask6, Dec6] = Init_Main_Population1(popnum, D, S, test_adjacency, @Task_Function6);
        
        initial_P = {P1, P2, P3, P4, P5, P6};
        initial_iv = {iv1, iv2, iv3, iv4, iv5, iv6};
        initial_sv = {sv1, sv2, sv3, sv4, sv5, sv6};

        for EXP_NUM = 1:experiment_num
            fprintf('  病人 %d, 实验 %d/%d\n', fnum, EXP_NUM, experiment_num);
            
            % 重置实验变量
            CalNum = 0;
            
            if EXP_NUM == 1
                P1 = initial_P{1}; P2 = initial_P{2}; P3 = initial_P{3};
                P4 = initial_P{4}; P5 = initial_P{5}; P6 = initial_P{6};
                iv1 = initial_iv{1}; iv2 = initial_iv{2}; iv3 = initial_iv{3};
                iv4 = initial_iv{4}; iv5 = initial_iv{5}; iv6 = initial_iv{6};
                sv1 = initial_sv{1}; sv2 = initial_sv{2}; sv3 = initial_sv{3};
                sv4 = initial_sv{4}; sv5 = initial_sv{5}; sv6 = initial_sv{6};
            else
                % 保持当前种群
                iv = {iv1, iv2, iv3, iv4, iv5, iv6};  
                sv = {sv1, sv2, sv3, sv4, sv5, sv6};
            end      
            
            %% 主优化循环
            while CalNum < Max_CalNum
                fprintf('    评价次数: %d/%d\n', CalNum, Max_CalNum);
                
                % 修正：分别累加每个函数的评价次数
                [functionvalue1, Functionvalue1, calnum1] = Task_Function1(mask1, test_adjacency);
                [functionvalue2, Functionvalue2, calnum2] = Task_Function2(mask2, test_adjacency);   % 分子（要最大的）
                [functionvalue3, Functionvalue3, calnum3] = Task_Function3(mask3, test_adjacency);   % 分母（要最小的）
                CalNum = CalNum + calnum1 + calnum2 + calnum3;
                
                [mask1, tt1] = FIX1(mask1, Functionvalue1, g, D, D_score, test_adjacency);
                [Functionvalue1, calnum_fix] = Calfunctionvalue_afterfix(mask1, test_adjacency, tt1, Functionvalue1);
                CalNum = CalNum + calnum_fix;
                
                [functionvalue4, Functionvalue4, calnum4] = Task_Function4(mask4, test_adjacency);
                [functionvalue5, Functionvalue5, calnum5] = Task_Function5(mask5, test_adjacency);  %  边熵
                [functionvalue6, Functionvalue6, calnum6] = Task_Function6(mask6, test_adjacency);  %  节点熵
                CalNum = CalNum + calnum4 + calnum5 + calnum6;
                
                [mask4, tt4] = FIX1(mask4, Functionvalue4, g, D, D_score, test_adjacency);
                [Functionvalue4, calnum_fix4] = Calfunctionvalue_afterfix(mask4, test_adjacency, tt4, Functionvalue4);
                CalNum = CalNum + calnum_fix4;
                
                pop_all = {mask1, mask2, mask3, mask4, mask5, mask6};

                %% 非支配排序
                molecular = max(Functionvalue2, 0.001);
                denominator = max(Functionvalue3, 0.001);
                molecular(isnan(molecular)) = 0.001;
                denominator(isnan(denominator)) = 0.001;
                total = Functionvalue1(:,2);
                obj1 = [molecular, denominator, total]; 
                [FrontNo1, SpCrowdDis1] = m_non_domination_scd_sort3(obj1);
                
                molecular1 = -max(Functionvalue5, 0.001);
                denominator1 = -max(Functionvalue6, 0.001);
                molecular1(isnan(molecular1)) = 0.001;
                denominator1(isnan(denominator1)) = 0.001;
                total1 = Functionvalue4(:,2);
                obj2 = [molecular1, denominator1, total1]; 
                [FrontNo2, SpCrowdDis2] = m_non_domination_scd_sort3(obj2);

                %% 选择父母
                MatingPool1 = TournamentSelection_hamming1(popnum/2,popnum,P1,FrontNo1,SpCrowdDis1);
                MatingPool2 = TournamentSelection_hamming1(popnum/2,popnum,P4,FrontNo2,SpCrowdDis2);
                
                %% 进化操作
                N = size(P1, 1);
                
                %% 子代产生
                lb = zeros(1, D);
                ub = ones(1, D);
                sparsity1 = sum(mask1)/D;
                sparsity4 = sum(mask4)/D;
                
                Offspring1 = gai1(mask1, P1, MatingPool1, FrontNo1, SpCrowdDis1, lb, ub, sparsity1, pop_all, iv1, sv1, iv4, sv4, 1);
                Offspring4 = gai1(mask4, P4, MatingPool2, FrontNo2, SpCrowdDis2, lb, ub, sparsity4, pop_all, iv1, sv1, iv4, sv4, 4);
                [Offspring2, Offspring3, Offspring5, Offspring6] = generateAuxiliaryOffspring(P2, P3, P5, P6, iv1, sv1, iv4, sv4, D);
                
                % 评价子代
                [functionvalue1, Functionvalue1, calnum_off1] = Task_Function1(Offspring1, test_adjacency);
                [functionvalue2, Functionvalue2, calnum_off2] = Task_Function21(Offspring2.mask, test_adjacency);
                [functionvalue3, Functionvalue3, calnum_off3] = Task_Function31(Offspring3.mask, test_adjacency);
                CalNum = CalNum + calnum_off1 + calnum_off2 + calnum_off3;
                
                [mask1, tt1] = FIX1(mask1, Functionvalue1, g, D, D_score, test_adjacency);
                [Functionvalue1, calnum_fix_off] = Calfunctionvalue_afterfix(mask1, test_adjacency, tt1, Functionvalue1);
                CalNum = CalNum + calnum_fix_off;
                
                [functionvalue4, Functionvalue4, calnum_off4] = Task_Function41(Offspring4, test_adjacency);
                [functionvalue5, Functionvalue5, calnum_off5] = Task_Function51(Offspring5.mask, test_adjacency);
                [functionvalue6, Functionvalue6, calnum_off6] = Task_Function61(Offspring6.mask, test_adjacency);
                CalNum = CalNum + calnum_off4 + calnum_off5 + calnum_off6;
                [mask4, tt4] = FIX1(mask4, Functionvalue4, g, D, D_score, test_adjacency);
                [Functionvalue4, calnum_fix4] = Calfunctionvalue_afterfix(mask4, test_adjacency, tt4, Functionvalue4);
                CalNum = CalNum + calnum_fix4;

                if CalNum >= Max_CalNum
                    break;
                end
                
                 %% 合并种群并环境选择
                Population_new = [P1; Offspring1];
                Population_new2 = [P2; Offspring2.mask];
                Population_new3 = [P3; Offspring3.mask];
                Population_new4 = [P4; Offspring4];
                Population_new5 = [P5; Offspring5.mask];
                Population_new6 = [P6; Offspring6.mask];
                
                [P1, FrontNo1, CrowdDis1] = SparseEA_EnvironmentalSelection1(Population_new, Functionvalue1(:,2), N);
                [P4, FrontNo4, CrowdDis4] = SparseEA_EnvironmentalSelection1(Population_new4, Functionvalue4(:,2), N);
                [P2, FrontNo2, CrowdDis2] = SparseEA_EnvironmentalSelection1(Population_new2, Functionvalue2, N);
                [P3, FrontNo3, CrowdDis3] = SparseEA_EnvironmentalSelection1(Population_new3, Functionvalue3, N);
                [P5, FrontNo5, CrowdDis5] = SparseEA_EnvironmentalSelection1(Population_new5, Functionvalue5, N);
                [P6, FrontNo6, CrowdDis6] = SparseEA_EnvironmentalSelection1(Population_new6, Functionvalue6, N);
                
                
                %% 知识迁移
                rho = round(0.1 * N);
                P = {P1, P2, P3, P4, P5, P6};
                OffMask = P;
                OffDec = createOffDec(P);
                iv = {iv1, iv2, iv3, iv4, iv5, iv6};
                sv = {sv1, sv2, sv3, sv4, sv5, sv6};
                
                [P, FrontNo1, FrontNo4] = SKT_final(P, OffMask, OffDec, iv, sv, rho, D, test_adjacency, N);
            end
            
            %% 保存结果 - 使用独立的变量名避免冲突
            jiedianshu = Functionvalue1(:, 1);
            yujingfenshu = Functionvalue1(:, 2);
            jiedianshu1 = Functionvalue4(:, 1);
            shang = Functionvalue4(:, 2);
            
            matrix1_f = [jiedianshu, yujingfenshu];
            matrix2_f = [jiedianshu1, shang];
            matrix3_f = P;
            
            % 保存路径
            save_path = 'D:\新的最终数据';
            
            % 使用辅助函数保存数据，避免parfor中的文件冲突
            save_parfor(save_path, '预警分数', sprintf('matrix1_f%d_e%d.mat', fnum, EXP_NUM), matrix1_f);
            save_parfor(save_path, '熵', sprintf('matrix2_f%d_e%d.mat', fnum, EXP_NUM), matrix2_f);
            save_parfor(save_path, '种群数据', sprintf('matrix3_f%d_e%d.mat', fnum, EXP_NUM), matrix3_f);
        end
        
    catch ME
        fprintf('处理病人 %d 时出错: %s\n', fnum, ME.message);
        continue; % 继续处理下一个病人
    end
end

% 关闭并行池
delete(gcp('nocreate'));
end

%% 辅助函数：用于在parfor中保存数据
function save_parfor(save_path, folder, filename, data)
% 创建完整的文件路径
full_path = fullfile(save_path, folder, filename);

% 确保目录存在
[filepath, ~, ~] = fileparts(full_path);
if ~exist(filepath, 'dir')
    mkdir(filepath);
end

% 使用临时文件避免写入冲突
temp_file = [full_path '.tmp'];
try
    save(temp_file, 'data');
    movefile(temp_file, full_path);
catch ME
    fprintf('保存文件 %s 时出错: %s\n', filename, ME.message);
    % 尝试直接保存
    try
        save(full_path, 'data');
    catch ME2
        fprintf('直接保存也失败: %s\n', ME2.message);
    end
end
end