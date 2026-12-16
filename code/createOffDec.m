function OffDec = createOffDec(P)
OffDec = cell(size(P));

% 遍历每个cell元素
for i = 1:numel(P)
    % 获取当前cell的矩阵
    currentMatrix = P{i};
    % 创建相同大小的0/1矩阵
    OffDec{i} = double(currentMatrix ~= 0);
end
end
