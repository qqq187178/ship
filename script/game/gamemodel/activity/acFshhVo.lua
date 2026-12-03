acFshhVo = activityVo:new()

function acFshhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/fshhCfg"
    return nc
end

function acFshhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = fshhCfg["cfg"..data.cfg]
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

        -- [  -- 个人任务
        --     1  -- 任务序号id
        -- ],
        -- [   -- 本服任务
        --     2  -- 任务序号id
        -- ]

        if (self.f) == nil then           -- 总充值次数
            if self.acCfg then
                self.f = self.acCfg.freeGet or 1
            else
                self.f = 1
            end
        end
        if (data.f) then            --免费次数
            self.f = data.f
        end

        if (data.task) then         
            self.task = data.task
        end
       
        if (data.gid) then           -- 战舰分组id
            self.gid = data.gid
        end

        if (data.find) then           -- 剩余观察次数
            self.a7 = data.find
        end

        if (self.fc) == nil then           -- 总充值次数
            self.fc = 0
        end

        if (data.fc) then               -- 已购买观察次数
            self.fc = data.fc
        end

        if (self.c) == nil then           -- 总充值次数
            self.c = 0
        end

        if (data.c) then           -- 总充值金额
            self.c = data.c
        end

        if (self.n) == nil then           -- 总充值次数
            self.n = 0
        end

        if (data.n) then          --已领取次数
            self.n = data.n
        end

        if (data.tk) then          --任务进度
            self.tk = data.tk
        end

        -- "k":{  -- 个人击杀数量
        --     "t2":1  -- 't' 战舰类型：击杀数量
        -- },
        if (data.k) then          
            self.k = data.k
        end

        -- [
        --     2,  -- 贴纸位置
        --     100,  -- 剩余血量
        --     0  -- 已观察次数
        -- ],
        if (data.ship) then            --战舰信息
            self.ship = data.ship
        end

        if (data.reward) then            --累积奖励
            self.reward = data.reward
        end

        if (data.kill) then                 --累计击杀
            self.kill = data.kill
        end

        if (data.rw) then            --累计击杀
            self.rw = data.rw
        end

        if (data.score) then            --玩家个人积分
            self.score = data.score
        end
    end
end


