acBbwVo=activityVo:new()
function acBbwVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acBbwVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            self.version=data.cfg
        end
        if self.version then
            self:updateCfgData()
        end

        --前一天抽取的密码
        if data.pwda then 
            self.ticketPreTb=data.pwda
        end
        --当天获得的密码
        if data.pwd then 
            self.ticketTb=data.pwd
        end
        --送礼次数/购买次数
        if data.times then
            self.giftNum=data.times
        end
        --送礼时间戳
        if data.t then
            self.giftTs = data.t
        end

        if data.list then
            -- [
            --     100619, // 中奖码
            --     6000726, //uid
            --     "pl0007266334", //nickname
            --     1, //中奖等级
            --     1, //pic
            --     "",//apic
            --     "" //bpic
            -- ]
            self.luckList = data.list
            self.luckListTs = base.serverTime--一天内只获取一次
        end
        --弹幕
        if data.dm then
            -- [
            --     6000726,   //uid
            --     "pl0007266334", //nickname
            --     1,  //商品id
            --     1,  //pic
            --     "", //apic
            --     "", //bpic
            --     1593785917 //时间
            -- ]
            self.dmTb = data.dm
        end

        if data.dnum then
            self.giftNumTotal = data.dnum
        end

    end
end

function acBbwVo:updateCfgData()
    require "luascript/script/config/gameconfig/bbwCfg"
    self.acCfg = bbwCfg["cfg"..self.version]
end