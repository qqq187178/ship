acZjmgcVo=activityVo:new()
function acZjmgcVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    self.version=1
	return nc
end

function acZjmgcVo:updateSpecialData(data)
    if data~=nil then
        if self.version==nil then
            self.version=1
        end
        if data.version then
            self.version = data.version
        end
        if data.consume then --改装需要的道具
            self.consume = data.consume
            for k,v in pairs(data.consume) do
                self.tankId = k
            end
        end
        if data.combinItem then
            self.costTb=data.combinItem.cost
            self.needTb=data.combinItem.buyNum
        end
        if data.cost1 then
            self.cost1=data.cost1
        end
        if data.cost2 then
            self.cost2=data.cost2
        end
        if data.r then
            self.r=data.r
        end
        if data.showList then
            self.showList=data.showList
        end
        if data.flash then
            self.flickTb=data.flash
        end
        if data.times then
            self.times=data.times
        end
        if data.p then
            self.powerNum=data.p
        end
        if data.scoreNeed then
            self.scoreNeed=data.scoreNeed
        end
        if data.getship then
            self.getship=data.getship
        end
    end

end