acEtjtbVo = activityVo:new()

function acEtjtbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/etjtbCfg"
    --测试代码 用完删除
    -- self.acCfg = etjtbCfg["cfg1"]
    return nc
end

function acEtjtbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = etjtbCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if (data.cr) then         --//奖励选择
            self.cr = data.cr
        end

        if (data.f) then          --当前层
            self.f = data.f
        end

        if (data.ls) then         --探照灯数据 value为探照灯道具
            self.ls = data.ls
        end

        if (data.b) then         --//buff数据 key:buffid value:buff当前值
            self.b = data.b
        end

        if (data.p1) then          --//行走道具
            self.p1 = data.p1
        end

        if (data.curp) then         --//当前坐标
            self.curp = data.curp
        end

        if (data.m) then         -- //地图数据 
            self.m = data.m
        end

        if (data.np) then         -- //传送门已开奖励在奖池中索引
            self.np = data.np   
        end

        if (data.task) then         -- //任务数据 {[1] = 任务进度 [2] 任务领取次数}
            self.task = data.task
        end

        if (data.tinfo) then          --//阵容信息    
            self.tinfo = data.tinfo
        end

        if (data.bnum) then          --//阵容信息    
            self.bnum = data.bnum
        end
    end
end


