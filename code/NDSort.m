function [FrontNo, MaxFNo] = NDSort(PopObj, nSort)
    % NDSort - Do non-dominated sorting on the population
    % FrontNo = NDSort(PopObj, nSort) does non-dominated sorting on PopObj
    % where PopObj is a matrix of objective values of the population
    % and nSort is the number of individuals to be sorted at least.
    % FrontNo(i) means the front number of the i-th individual.
    % [FrontNo, MaxFNo] = NDSort(...) also returns the maximum number of fronts.
    
    [N, M] = size(PopObj);
    FrontNo = inf(1, N);
    MaxFNo = 0;
    [PopObj, rank] = sortrows(PopObj);
    
    while sum(FrontNo < inf) < min(nSort, N)
        MaxFNo = MaxFNo + 1;
        for i = 1:N
            if FrontNo(i) == inf
                Dominated = false;
                for j = i-1:-1:1
                    if FrontNo(j) == MaxFNo
                        m = 2;
                        while m <= M && PopObj(i, m) >= PopObj(j, m)
                            m = m + 1;
                        end
                        Dominated = m > M;
                        if Dominated || M == 2
                            break;
                        end
                    end
                end
                if ~Dominated
                    FrontNo(i) = MaxFNo;
                end
            end
        end
    end
    FrontNo(rank) = FrontNo;
end