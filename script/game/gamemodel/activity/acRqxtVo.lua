acRqxtVo = activityVo:new()

function acRqxtVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/rqxtCfg"
    return nc
end

function acRqxtVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = rqxtCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 格子数据
        if data.box then -- 已经点亮的是0
            self.box = data.box
        end
        if data.nums then -- 所有需要点亮的数字
            self.nums = data.nums
        end
        if data.dnums then -- 所有抽到的数字
            self.dnums = data.dnums
        end
        self.map = {}
        self.posMap = {}
        if self.nums then
            for k, v in pairs(self.nums) do
                self.map["n"..v] = 1
                self.posMap["n"..v] = k
            end
        end
        self.map2 = {}
        if self.dnums then
            for k, v in pairs(self.dnums) do
                self.map2["n"..v] = 1
            end
        end

        -- 当前等级
        if data.v then
            self.v = data.v
        end

        -- 抽奖道具数量
        if data.p1 then
            self.p1 = data.p1
        end

        -- 当日道具购买数量
        if data.c then
            self.c = data.c
        end

        -- 连线奖励状态
        if data.cr then
            self.cr = data.cr
        else
            self.cr = {}
        end
        if data.coor then
            self.coor = data.coor
        else
            self.coor = {}
        end

        -- 本轮领连线奖励的状态
        if data.r then
            self.r = data.r
        else
            self.r = 0
        end

        -- 累计破解次数
        if data.l then
            self.l = data.l
        end

        if data.tr then
            self.tr = data.tr
        end

        -- 刷新次数
        if data.rf then
            self.rf = data.rf
        else
            self.rf = 0
        end
    end
end
