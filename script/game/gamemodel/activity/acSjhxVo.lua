acSjhxVo=activityVo:new()
function acSjhxVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.buffIndex = 1

	return nc
end

function acSjhxVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/sjhxCfg"
            self.acCfg = sjhxCfg[data.cfg]
            self.version= self.acCfg.version
        end
        --上次激活海星时对应的时间戳
        if data.ats then
            self.activationTs = data.ats
        end
        if self.activationTs == nil then
            self.activationTs = 0
        end
        --玩家当天激活buff次数
        if data.num1 then 
            self.activationNum=data.num1
        end
        if self.activationNum == nil then
            self.activationNum = 0
        end
        --本轮刷新buff次数
        if data.num2 then 
            self.refreshNum=data.num2
        end
        if self.refreshNum == nil then
            self.refreshNum = 0
        end
        --当前刷新出来的buff的Index
        if data.bid then
            self.buffIndex=data.bid
        end
        --当前>0已激活buff的结束时间,==0刷新的Buff未激活
        if data.bts then
            self.buffEndTs = data.bts
        end

    end
end