acShjx2Vo=activityVo:new()
function acShjx2Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.buffIndex = 1

	return nc
end

function acShjx2Vo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/sjhx2Cfg"
            self.acCfg = sjhx2Cfg["cfg"..data.cfg]
            self.version= self.acCfg.version
        end
        if data.bid then
            self.buffId = data.bid
        elseif self.buffId == nil then
            self.buffId = 0
        end
        if data.bts then
            self.buffTime = data.bts
        elseif self.buffTime == nil then
            self.buffTime = 0
        end
        if data.idx then
            self.bValue = data.idx
            if self.buffId then
                self.bValue = self.acCfg.optionalReward2[self.buffId][data.idx].buffnum
            end
        elseif self.bValue == nil then
            self.bValue = 0
        end
        if data.p1 then
            self.p1 = data.p1
        elseif self.p1 == nil then
            self.p1 = 0
        end
        if data.tr then
            self.taskList = data.tr
        elseif self.taskList == nil then
            self.tr = {t1={0,0},t2={0,0},t3={0,0},t4={0,0}}
        end
        if data.uLimit then
            self.uLimit = data.uLimit
        elseif self.uLimit == nil then
            self.uLimit = {r1=0,r2=0,r3=0,r4=0,gold=0}
        end
        if data.ab then
            self.ab = data.ab
            G_dayin(data.ab)
            self.ab[2] = self.acCfg.optionalReward2[data.ab[1]][data.ab[2]].buffnum
        end
    end
end