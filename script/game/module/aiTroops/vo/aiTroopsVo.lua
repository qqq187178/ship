aiTroopsVo = {}

function aiTroopsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    return nc
end

function aiTroopsVo:updateData(data)
    if data and data.aitroop then
        if data.aitroop.queue then
            self.queue=data.aitroop.queue[1] or {} --宝箱生产队列 "i" 下标 "st" 开始生产时间 "et" 结束时间
            self.allQueue=data.aitroop.queue --AI队列生产优化 取全队列
        end
        if data.aitroop.exp then
            self.exp=data.aitroop.exp --经验
        end
        if data.aitroop.props then
            self.props=data.aitroop.props --道具
        end
        if data.aitroop.stats then
            self.stats=data.aitroop.stats --ai部队派出状态
        end
        if data.aitroop.exque then
            self.exque=data.aitroop.exque --经验池生产状态 t激活时间 s 1已激活 0未激活 lt上次领取时间
        end
        if data.aitroop.fragments then
            self.fragments=data.aitroop.fragments --ai碎片
        end
        if data.aitroop.speed then
            self.speed=data.aitroop.speed
        end
        if data.aitroop.fp then
            self.fp=data.aitroop.fp --0首次生产，特殊处理5秒给一个
        end

        if data.aitroop.troops then
            self.troops={} --ai部队
            for k,v in pairs(data.aitroop.troops) do
                local vo=aiVo:new(k, v)
                table.insert(self.troops, vo)
            end

            local function sortFun(a,b)
                if a.id>b.id then
                    return true
                end
            end
            table.sort(self.troops, sortFun)
        end

    end
end
