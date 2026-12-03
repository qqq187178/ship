receiverewardVo=dailyActivityVo:new()

function receiverewardVo:new(type)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.type=type
    nc.noonFlag = true
    nc.nightFlag = true
    canRewardFlag=true
    if receiverewardVoApi:checkNoonShopOpen()==false then
        nc.noonFlag = false
    end

    if receiverewardVoApi:checkNightShopOpen()==false then
        nc.nightFlag = false
    end

    return nc
end

function receiverewardVo:dispose()
    self.noonFlag = true
    self.nightFlag = true
    self.isReceive_noon=false
    self.isReceive_night=false
    receiverewardVoApi:clear()
end

function receiverewardVo:setReceive(type, flag)
    if type == 1 then
        self.isReceive_noon=flag
    elseif type == 2 then
        self.isReceive_night=flag
    end
end

--是否要在面板上转光圈
function receiverewardVo:canReward()
    -- 白天的可领取
    if receiverewardVoApi:checkNoonShopOpen() == 2 and self.isReceive_noon~=true then
        return true
    end

    -- 晚上的可领取
    if receiverewardVoApi:checkNightShopOpen() == 2 and self.isReceive_night ~= true then
        return true
    end

    return false
end

