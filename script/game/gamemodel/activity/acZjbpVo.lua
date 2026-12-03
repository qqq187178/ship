acZjbpVo = activityVo:new()

function acZjbpVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/zjbpCfg"
    return nc
end

function acZjbpVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = zjbpCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if (data.selfrank) then  --//个人排名  -1 :未上榜
            self.selfrank = data.selfrank
        end

        if (data.p1) then         --//个人积分
            self.p1 = data.p1
        end

        if (data.task) then      --[1]任务进度 [2] //任务领取次数
            self.task = data.task
        end

        if (data.list) then 
            -- [
            --     1,             //zid
            --     261031686,     //uid
            --     "雷欧富宾迦勒",  //nickname
            --     43,            //pic
            --     "b53",         //头像框
            --     "a52",         //挂件
            --     30,            //分数
            --     1797789965     
            --   ]
            self.list = data.list
        end
    end
end


