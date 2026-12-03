acFzjkVo = activityVo:new()
function acFzjkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acFzjkVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acFzjkVo")
        
        --充值返钻比例
        if data.rebateRate then
            self.rebateRate = data.rebateRate
        end

        --充值返钻笔数
        if data.rebateNum then
            self.rebateNum = data.rebateNum
        end

        --充值返钻上限
        if data.rebateLimit then
            self.rebateLimit = data.rebateLimit
        end

        --------------------------------------
        -- 已提取
        if data.gems then
            self.gems = data.gems
        end

        -- 可提取
        if data.gold then
            self.gold = data.gold
        end

        -- 充值次数
        if data.c then 
            self.c = data.c
        end
    end
end

function acFzjkVo:resetData()
    self.v = 0
end
