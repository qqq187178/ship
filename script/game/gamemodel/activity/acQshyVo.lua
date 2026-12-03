acQshyVo = activityVo:new()

function acQshyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/qshyCfg"
    return nc
end

function acQshyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = qshyCfg["cfg"..data.cfg]
        end

        if data.qshy_p1 then
            self.djNum=data.qshy_p1 --清扫道具数量
        end
        if data.qshy_p2 then
            self.jzNum=data.qshy_p2 --兑换道具数量
        end
        if data.cr then
            self.cr=data.cr --累计清扫层数奖励 已领取数量
        end
        if data.task then
            self.task=data.task --任务数据
        end
        if data.s then
            self.s=data.s-- 商店已购买数量
        end
        if data.l then
            self.l=data.l-- 任务上次重置时间戳
        end
        if data.m then
            if data.m.m then
                self.m=data.m.m-- 地图数据 (见init接口)
            end
            if data.m.b then
                self.boxNum=data.m.b --npc总数量
            end
        end
        if data.f then
            self.qsNum=data.f-- 清扫了多少海域
            self.curChapter=self.qsNum+1 --当前海域层数
        end
    end
end