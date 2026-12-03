acDdpVo = activityVo:new()

function acDdpVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/ddpCfg"
    return nc
end

function acDdpVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = ddpCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
                self.textVer = self.acCfg.textVer
            end
        end

        if self.acCfg then
            --local rd = FormatItem(self.acCfg.activeProp)
            local max = 7--SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("a%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end

        if data.t and data.t > 0 then -- 当天的临晨时间戳跨天清除数据
            self.lastTime=data.t
        end

        if (self.epoint) == nil then           
            self.epoint = 0
        end

        if (self.idx) == nil then           
            self.idx = 0
        end

        if (self.cp) == nil then           
            self.cp = 0
        end

        if (self.r) == nil then           
            self.r = 1
        end

        if (self.rc) == nil then           
            self.rc = 0
        end

        if (self.mp) == nil then           
            self.mp = 0
        end

        if (self.a2BuyNum) == nil then           
            self.a2BuyNum = 0
        end

        if (self.slt) == nil then           -- 总充值次数
            self.slt = {}
        end

        if (self.dice) == nil then           -- 
            self.dice = {}
        end

        if (data.dice) then            --筛子数据
            self.dice = data.dice
        end

        if (self.ddpR) == nil then     --本局符合条件的类型对应的积分
            self.ddpR = {}
        end

        if (data.ddpR) then            --本局符合条件的类型
            self.ddpR = data.ddpR
        end

        if (data.free1) then            --每日精致摇杆免费次数
            self.free1 = data.free1
        end

        if (data.mp) then          -- 历史最高积分
            self.mp = data.mp
        end

        if (data.num) then          --已购买精致的次数
            self.num = data.num
        end

        if (data.c2) then           --已购买a2的次数
            self.a2BuyNum = data.c2
        end
       
        if (data.jz) then          --已购买精致
            self.jz = data.jz
        end
      
        if (data.p) then            --本轮积分
            self.p = data.p
        end

        if (data.rc) then            --重投次数
            self.rc = data.rc
        end

        if (data.free2) then            --每局重投免费次数
            self.free2 = data.free2
        end

        if (data.slt) then                 --每局已选择的类型
            self.slt = data.slt
        end

        if (data.rw) then            --排行榜领取状态
            self.rw = data.rw
        end

        if (data.r) then                --轮次
            self.r = data.r
        end

        if (data.cp) then                --总积分
            self.cp = data.cp
        end

        if (data.bonus) then            --bonus总积分
            self.bonus = data.bonus
        end

        if (data.epoint) then            --epoint 额外积分
            self.epoint = data.epoint
        end

        if (data.idx) then            --引导步骤 
            self.idx = data.idx
        end
    end
end


