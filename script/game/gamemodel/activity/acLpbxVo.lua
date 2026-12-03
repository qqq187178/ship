acLpbxVo = activityVo:new()

function acLpbxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/lpbxCfg"
    return nc
end

function acLpbxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = lpbxCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if data.t and data.t > 0 then -- 当天的临晨时间戳跨天清除数据
            self.lastTime=data.t
        end

        if self.f == nil then
            self.f = 0
        end

        if (data.f) then -- 免费次数，1 已使用
            self.f = data.f
        end

        if self.draw == nil then
            self.draw = 1
        end

        if (data.draw) then         -- 当前抽奖（1 普通，2高级） 废弃
            self.draw = data.draw
        end

        if self.big == nil then
            self.big = 0
        end

        if (data.big) then        
            self.big = data.big
        end

        if (data.isBigShow) then         --大奖标记 展示大奖特效
            self.isBigShow = data.isBigShow
        end
       
    end
end


