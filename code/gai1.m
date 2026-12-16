function offspring_dec = gai1(mask_pop, dec_pop, MP, frontNo, crowdDis, lb, ub, sparsity_rate, pop_all, current_iv1, current_sv1, current_iv4, current_sv4, task_id)
    % ????????
    pc = 0.9;      % ???????
    N = size(mask_pop, 1); % ?????��
    D = size(mask_pop, 2); % ??????????

    % ????????ID??????
    if task_id == 1
       current_iv = current_iv1;
       current_sv = current_sv1;
    elseif task_id == 4
        current_iv = current_iv4;
        current_sv = current_sv4;
    else
        % ??????????1?????
        current_iv = current_iv1;
        current_sv = current_sv1;
    end

    % ????????
    if ~exist('sparsity_rate', 'var') || isempty(sparsity_rate)
        sparsity_rate = 0.1; 
    end

    % ?????????????
    offspring_dec = zeros(N, D);

    % ?????
    if length(lb) ~= D || length(ub) ~= D
        lb = lb(1:min(D, end));
        ub = ub(1:min(D, end));
        if length(lb) < D
            lb = [lb, zeros(1, D - length(lb))];
            ub = [ub, ones(1, D - length(ub))];
        end
    end

    % ???MP?��???
    [source_importance, source_sparsity] = extract_mp_knowledge(MP, pop_all, D);

    % ?????
    for k = 1:ceil(N/2)
        %% ???????
        parent1_idx = tournament_selection(frontNo, crowdDis, N);
        parent1_mask = mask_pop(parent1_idx, :);
        parent1_dec = dec_pop(parent1_idx, :);

        % ??MP??????????? - ???????��??
        parent2_struct = select_from_mp_with_dec1(MP, pop_all, parent1_mask, parent1_dec, D);
        parent2_mask = parent2_struct.mask;
        parent2_dec = parent2_struct.dec;

        %% ????????????Algorithm 2??
        [child1_mask, child1_dec] = sparsity_knowledge_transfer(...
            parent1_mask, parent1_dec, parent2_mask, parent2_dec, current_iv, current_sv, source_importance, D);

        [child2_mask, child2_dec] = sparsity_knowledge_transfer(...
            parent2_mask, parent2_dec, parent1_mask, parent1_dec, current_iv, current_sv, source_importance, D);

        %% ??????????????
        if rand() < 0.5
            child1_mask = sparse_mutation(child1_mask, current_iv, current_sv, D);
            child2_mask = sparse_mutation(child2_mask, current_iv, current_sv, D);

            % ??????????????????
            child1_dec = generate_dec_from_mask(child1_mask, child1_dec, lb, ub);
            child2_dec = generate_dec_from_mask(child2_mask, child2_dec, lb, ub);
        end

        %% ???????????????????
        child1_mask = enforce_sparsity_constraint(child1_mask, current_sv, D);
        child2_mask = enforce_sparsity_constraint(child2_mask, current_sv, D);

        % ??????????????????
        child1_dec = generate_dec_from_mask(child1_mask, child1_dec, lb, ub);
        child2_dec = generate_dec_from_mask(child2_mask, child2_dec, lb, ub);

        %% ??��??
        child1_dec = min(max(child1_dec, lb), ub);
        child2_dec = min(max(child2_dec, lb), ub);

        %% ?��????????
        offspring_dec(2*k-1, :) = child1_dec;
        if 2*k <= N
            offspring_dec(2*k, :) = child2_dec;
        end
    end
end

%% ????????????MP?????
% function [importance, sparsity] = extract_mp_knowledge(MP, pop_all, D)
%     importance = zeros(1, D);
%     sparsity = 0;
% 
%     all_mp_masks = [];
%     for k = 1:length(MP)
%         mp_idx = MP(k);
%         if ~isnan(mp_idx) && mp_idx > 0
%             % ??pop_all??????????????
%             if mp_idx <= size(pop_all{1}, 1)
%                 all_mp_masks = [all_mp_masks; pop_all{1}(mp_idx, :)];
%             elseif mp_idx <= size(pop_all{1}, 1) + size(pop_all{4}, 1)
%                 all_mp_masks = [all_mp_masks; pop_all{4}(mp_idx - size(pop_all{1}, 1), :)];
%             end
%         end
%     end
% 
%     if ~isempty(all_mp_masks)
%         for d = 1:D
%             importance(d) = mean(all_mp_masks(:, d));
%         end
%         sparsity_values = sum(all_mp_masks, 2) / D;
%         sparsity = mean(sparsity_values);
%     else
%         importance = 0.1 * ones(1, D);
%         sparsity = 0.1;
%     end
% end

%% ???????????????????
function selected_idx = tournament_selection(frontNo, crowdDis, N)
    candidates = randperm(N, min(3, N));
    [~, best_idx] = min(frontNo(candidates));

    if length(candidates) >= 2 && frontNo(candidates(1)) == frontNo(candidates(2))
        [~, best_idx] = max(crowdDis(candidates));
    end
    selected_idx = candidates(best_idx);
end

%% ????????????MP??????
function selected_mask = select_from_mp(MP, pop_all, current_mask, D)
    best_similarity = -inf;
    selected_mask = current_mask;

    size_pop1 = size(pop_all{1}, 1);
    size_pop4 = size(pop_all{4}, 1);
    total_pop14 = size_pop1 + size_pop4;

    for k = 1:length(MP)
        mp_idx = MP(k);
        if mp_idx > 0 && mp_idx <= total_pop14
            if mp_idx <= size_pop1
                candidate_mask = pop_all{1}(mp_idx, :);
            else
                candidate_mask = pop_all{4}(mp_idx - size_pop1, :);
            end

            % ?????????
            intersection = sum(current_mask & candidate_mask);
            union_val = sum(current_mask | candidate_mask);
            similarity = intersection / (union_val + eps);

            if similarity > best_similarity
                best_similarity = similarity;
                selected_mask = candidate_mask;
            end
        end
    end
end

%% ???????1??????????????????
function [child1, child2] = crossover_strategy1(parent1, parent2, source_importance, target_sparsity, D)
    child1 = parent1;
    child2 = parent2;

    % ?????????
    sparsity1 = sum(parent1) / D;

    if sparsity1 < target_sparsity
        % ????????????????
        important_vars = find(source_importance > 0.7);
        if ~isempty(important_vars)
            learn_count = min(length(important_vars), round(D * (target_sparsity - sparsity1)));
            learn_vars = important_vars(randperm(length(important_vars), learn_count));
            child1(learn_vars) = true;
        end
    end
end

%% ???????2????????????????
function [child1, child2] = crossover_strategy2(parent1, parent2, source_importance, D)
    child1 = parent1;
    child2 = parent2;

    % ?????????????��???
    important_vars = find(source_importance > 0.6);
    if ~isempty(important_vars) && rand() < 0.7
        cross_vars = important_vars(randperm(length(important_vars), ceil(length(important_vars) * 0.3)));

        temp = child1(cross_vars);
        child1(cross_vars) = child2(cross_vars);
        child2(cross_vars) = temp;
    end
end

%% ??????
function mutated_mask = sparse_mutation(mask, importance, target_sparsity, D)
    mutated_mask = mask;
    current_sparsity = sum(mask) / D;

    for d = 1:D
        mutation_prob = 0.1 * (1 - importance(d));

        if rand() < mutation_prob
            if mask(d)
                if rand() < (1 - current_sparsity)
                    mutated_mask(d) = false;
                end
            else
                if rand() < current_sparsity
                    mutated_mask(d) = true;
                end
            end
        end
    end
end

%% ????????????????��??
function mask = enforce_sparsity_constraint(mask, target_sparsity, D)
    current_count = sum(mask);
    target_count = round(target_sparsity * D);
    delta = target_count - current_count;

    if delta > 0
        % ???????
        inactcurrent_ive_vars = find(~mask);
        num_to_activate = min(delta, length(inactcurrent_ive_vars));
        % ????????
        num_to_activate = max(0, round(double(num_to_activate(1))));

        if num_to_activate > 0
            idx = randperm(length(inactcurrent_ive_vars));
            count = 0;
            i = 1;
            max_i = length(idx);
            while count < num_to_activate && i <= max_i
                mask(inactcurrent_ive_vars(idx(i))) = true;
                count = count + 1;
                i = i + 1;
            end
        end

    elseif delta < 0
        % ???????
        actcurrent_ive_vars = find(mask);
        num_to_deactivate = min(-delta, length(actcurrent_ive_vars));
        % ????????
        num_to_deactivate = max(0, round(double(num_to_deactivate(1))));

        if num_to_deactivate > 0
            idx = randperm(length(actcurrent_ive_vars));
            count = 0;
            i = 1;
            max_i = length(idx);
            while count < num_to_deactivate && i <= max_i
                mask(actcurrent_ive_vars(idx(i))) = false;
                count = count + 1;
                i = i + 1;
            end
        end
    end
end
%% ???????????????
function dec_solution = generate_dec_from_mask(mask, reference_dec, lb, ub)
    D = length(mask);
    dec_solution = zeros(1, D);

    for i = 1:D
        if mask(i)
            % ???????????????1????????????
            dec_solution(i) = 1;
        else
            % ?????????????0
            dec_solution(i) = 0;
        end
    end
end

function [importance, sparsity] = extract_mp_knowledge(MP, pop_all, D)
    importance = zeros(1, D);
    sparsity = 0;
    all_mp_masks = [];
    
    if length(pop_all) < 4
        warning('pop_all 长度不足，无法提取MP知识');
        importance = 0.1 * ones(1, D);
        sparsity = 0.1;
        return;
    end
    
    rows1 = size(pop_all{1}, 1);
    rows4 = size(pop_all{4}, 1);
    
    if rows1 == 0 && rows4 == 0
        importance = 0.1 * ones(1, D);
        sparsity = 0.1;
        return;
    end
    
    % 确保 MP 是数值向量
    if isempty(MP)
        importance = 0.1 * ones(1, D);
        sparsity = 0.1;
        return;
    end
    MP = MP(:);
    
    for k = 1:length(MP)
        mp_idx = MP(k);
        
        % 增强的索引有效性检查
        if ~isnumeric(mp_idx) || isnan(mp_idx) || isinf(mp_idx) || mp_idx <= 0
            continue;
        end
        mp_idx = round(mp_idx);
        if mp_idx <= 0
            continue;
        end
        
        if rows1 > 0 && mp_idx <= rows1
            % 从任务1种群中获取
            all_mp_masks = [all_mp_masks; pop_all{1}(mp_idx, :)];
        elseif rows4 > 0 && mp_idx <= rows1 + rows4
            idx_in_task4 = mp_idx - rows1;
            if idx_in_task4 > 0 && idx_in_task4 <= rows4
                all_mp_masks = [all_mp_masks; pop_all{4}(idx_in_task4, :)];
            end
        end
    end
    
    if ~isempty(all_mp_masks)
        for d = 1:D
            importance(d) = mean(all_mp_masks(:, d));
        end
        sparsity_values = sum(all_mp_masks, 2) / D;
        sparsity = mean(sparsity_values);
    else
        importance = 0.1 * ones(1, D);
        sparsity = 0.1;
    end
end