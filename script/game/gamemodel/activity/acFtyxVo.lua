acFtyxVo = activityVo:new()

function acFtyxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/ftyxCfg"
    return nc
end

function acFtyxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = ftyxCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if (data.p) then         --//个人积分
            self.p = data.p
        end

        if (data.aid) then       --重生过的飞艇ID
            self.aid = data.aid
        end

        if (data.r) then         --0:未重生  1:已重生
            self.r = data.r
        end

        if (data.gs) then         --//累计瓜分得到的钻石数
            self.gs = data.gs
        end

        if (data.e) then         --//是否领取进度奖励  0:未领取  1:已领取
            self.e = data.e
        end

        if (data.pg) then         -- //公共钻石库数目
            self.pg = data.pg
        end

        if (data.zg) then         -- //公共钻石库数目   "gf101" = [[1] = 购买时间 [2] = 购买次数 [3] = 领奖次数]
            self.zg = data.zg   
        end

        if (data.task) then         -- //任务数据 {[1] = 任务进度 [2] 任务领取次数}
            self.task = data.task
        end

        if (data.reward) then         -- 抽奖合计获得的奖励
            self.reward = data.reward
        end

        if (data.report) then         -- 抽奖数据 抽奖数据,单抽一条，十连抽十条 
            self.report = data.report
        end

        if (data.ranklist) then         
            self.ranklist = data.ranklist
        end

        if (data.selfrank) then        
            self.selfrank = data.selfrank
        end
    end
end


