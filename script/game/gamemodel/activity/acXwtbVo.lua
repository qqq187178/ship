acXwtbVo = activityVo:new()

function acXwtbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xwtbCfg"
    return nc
end

function acXwtbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xwtbCfg["cfg"..data.cfg]
            self.appear = self.acCfg.version
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.binfo then -- 大奖已选数量（普通奖励）
            self.binfo = data.binfo
        end

        if data.binfo2 then -- 大奖已选数量（秘宝层奖励）
            self.binfo2 = data.binfo2
        end

        if data.curSelTb then -- 大奖奖池中所有奖励的当前已选择次数
            self.curSelTb = data.curSelTb
        end

        if data.b then -- 选择的大奖
            self.b = data.b
        end

        if data.r1 then -- 每个位置奖励的领取情况
            self.r1 = data.r1
        end

        if data.r2 then -- 每个位置对应抽中的奖励
            self.r2 = data.r2
        end

        if data.p then -- 活动道具
            self.p = data.p
        end

        if data.n then -- 本层已经抽奖的次数
            self.n = data.n
        end

        if data.lv then -- 当前层数
            self.lv = data.lv
        end

    end
end