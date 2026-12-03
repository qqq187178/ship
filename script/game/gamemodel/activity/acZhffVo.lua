acZhffVo=activityVo:new()
function acZhffVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acZhffVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            self.version=data.cfg
        end
        --是否弹出
        if data.pop then 
            self.pop=data.pop
        end
        --开启等级限制
        if data.levelLimit then 
            self.levelLimit=data.levelLimit
        end
        if data.giftList then
            self.giftList=data.giftList
        end
        if data.g1 then
            self.g1=data.g1
        end
        if data.g2 then
            self.g2=data.g2
        end
        ----是否能领取 0不能领取 1可领取
        if data.cr then
            self.cr=data.cr
        end
        ----领没领取 0没领取 1已经领取
        if data.r then
            self.r=data.r
        end
        ---当前礼包需要充值金额
        if data.np then
            self.np=data.np
        end
        --当天充值
        if data.ch then
            self.ch=data.ch
        end

        if data.pt then
            self.pt=data.pt
        end

        -- self.pop=1
        -- self.g1=1
        -- self.g2=1
        -- self.np=999
    end
end