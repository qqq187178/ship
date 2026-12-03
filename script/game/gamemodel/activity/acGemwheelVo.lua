acGemwheelVo=activityVo:new()
function acGemwheelVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acGemwheelVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acGemwheelVo")
        
        if data.rewardTb and data.rewardTb.pool then -- 道具
            self.pool = data.rewardTb.pool
        end
        
        if data.rewardTb and data.rewardTb.flash then -- 品质
            self.flash = data.rewardTb.flash
        end

        if data.rcLimit then -- 额度限制（下限、上限）
            self.rcLimit = data.rcLimit
        end

        if data.numLimit then -- 次数限制
            self.numLimit = data.numLimit
        end

        if data.gems then -- 钻石总数
            self.gems = data.gems
        end

        if data.num then -- 轮盘次数
            self.num = data.num
        end

        if data.t then -- 上次时间戳
            self.t = data.t
        end

        if data.rewardTb and data.rewardTb.announce then
            self.announce = data.rewardTb.announce
        end
    end
end

function acGemwheelVo:resetData()
    self.v = 0
end