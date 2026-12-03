acJjjgVo=activityVo:new()
function acJjjgVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    require "luascript/script/config/gameconfig/jjjgCfg"

	return nc
end

function acJjjgVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jjjgCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 进攻道具
        for i = 1, 6, 1 do
            if data["j"..i] then
                self["j"..i] = data["j"..i]
            end
        end

        -- 累计投弹数目
        if data.s2 then
            self.s2 = data.s2
        end

        -- 当日累计伤害
        if data.dmg then
            self.dmg = data.dmg
        end

        -- 活动期间累计伤害
        if data.tdmg then
            self.tdmg = data.tdmg
        end

        -- 宝箱数据
        if data.box then
            self.box = data.box
        end

        -- 当前怪物信息
        if data.m then
            self.m = data.m
        end

        -- 每日投弹数目
        if data.s then
            self.s = data.s
        end

        -- 每日自己的排行
        if data.r then
            self.r = data.r
        end

        -- 任务数据
        if data.task then
            self.task = data.task
        end

        -- 活动期间总购买次数
        if data.bn then
            self.bn = data.bn
        end

    end
end