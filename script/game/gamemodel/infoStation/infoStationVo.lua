infoStationVo = {}

function infoStationVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    return nc
end

function infoStationVo:updateData(data)
    if data then
        if data.aexp then
            self.aexp=data.aexp ----精准度升级任务进度
        end
        if data.rt then
            self.rt=data.rt ----上次刷新时间
        end
        if data.energy then
            self.energy=data.energy ----当前体力值
        end
        if data.energylt then
            self.energylt=data.energylt ----上次体力变化时间
        end
        if data.tnum then
            self.tnum=data.tnum ----总情报数
        end
        if data.lc then
            self.limit=data.lc
        end
        if data.retask then
            self.retask=data.retask -- 刷新任务 {刷新次数，刷新时间}
        end
        if data.alv then
            self.alv=data.alv ----精确度等级
        end
        if data.level then
            self.level=data.level ----雷达等级
        end
        if data.rinfo then
            self.allInfo = {}
            self.rinfo=data.rinfo ----情报信息
            for k,v in pairs(self.rinfo) do
                local posTb=v[2][3]
                if type(posTb[1])=="table" then
                    self.rinfo[k][2][3]=posTb[1]
                end

                table.insert(self.allInfo, self.rinfo[k])
            end
            if data.yinfo and type(data.yinfo) == "table" then -- 异种入侵活动情报点
                self.yinfo=data.yinfo
                for k,v in pairs(data.yinfo) do
                    local tempData = G_clone(v)
                    local posTb=tempData[2][3]
                    if type(posTb[1])=="table" then
                        tempData[2][3]=posTb[1]
                    end
                    table.insert(self.allInfo, tempData)
                end
            end
        end

        if data.info and data.info.gf then
            self.gameSkipList = data.info.gf
        end
    end
end
