acNationalDayVo=activityVo:new()
function acNationalDayVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acNationalDayVo:updateSpecialData(data)
    if data~=nil then
        --限制等级
        if data.equipOpenLevel then
            self.equipOpenLevel=data.equipOpenLevel
        end
        --刷新价格
        if data.refreshCost then
            self.refreshCost=data.refreshCost
        end
        --刷新间隔
        if data.ReNum then
            self.ReNum=data.ReNum
        end
        --抽奖消耗
        if data.Cost1 then
            self.Cost1=data.Cost1
        end
        --10连消耗
        if data.Cost2 then
            self.Cost2=data.Cost2
        end
        --任务
        if data.task then
            self.task=data.task
        end
        --任务进度
        if data.tk then
            self.tk=data.tk
        end
        --兑换
        if data.exchange then
            self.exchange=data.exchange
        end
        --兑换次数
        if data.tbuy then
            self.tbuy=data.tbuy
        end
        --免费次数
        if data.free then
            self.free=data.free
        end
        --距离自动刷新的剩余抽取次数
        if data.anum then
            self.anum=data.anum
        end
        --转盘信息
        if data.pool then
            self.pool=data.pool
        end
        --奖励预览
        if data.showList then
            self.showList=data.showList
        end
    end
end