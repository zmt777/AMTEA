function [functionvalue,Functionvalue,calnum] = Task_Function2(Population,test_adjacency) %（label，pop，uncons）
Functionvalue=zeros(size(Population,1),4); %初始化为0，只有两列，分别用于存储基因数目和最终的预警分数。
functionvalue=zeros(size(Population,1),6); %同样大小的矩阵，用于存储计算过程的中间值，共五列
calnum=0;
for i=1:size(Population,1)
Functionvalue(i,1)=sum(Population(i,:)); %这一步求得目标是选中得节点数目
%计算内部矩阵
a=find(Population(i,:)==1);
matrix=test_adjacency(a,:);
inmatrix=matrix(:,a);
genin=nonzeros(inmatrix);
functionvalue(i,1)=abs(mean(genin));
functionvalue(i,2)=std(genin);
%计算外部矩阵
gen=nonzeros(matrix);
genout=setdiff(gen,genin);
functionvalue(i,3)=abs(mean(genout));
functionvalue(i,4)=functionvalue(i,1)*functionvalue(i,2);                        %这一步是计算预警分数的
functionvalue(i,5)=functionvalue(i,1)*functionvalue(i,2)/functionvalue(i,3);     %这个5是计算总预警分数的，还用吗？
functionvalue(i,6)=sum(Population(i,:));
calnum=i;
Functionvalue(:,2)= round(functionvalue(:,3)*100)/100;  %分母
Functionvalue(:,3)= -round(functionvalue(:,4)*100)/100;  %分子
Functionvalue(:,4)= round(functionvalue(:,5)*100)/100;
Functionvalue = Functionvalue(:,3);   %分子
end