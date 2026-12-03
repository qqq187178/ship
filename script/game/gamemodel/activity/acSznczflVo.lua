acSznczflVo=activityVo:new()

function acSznczflVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acSznczflVo:updateSpecialData(data)
	
    if data.gems then
        self.gems=data.gems--可领取钻石
    end
    if data.cn then
        self.cn=data.cn--充值次数
    end
    if data.rebateNum then
        self.rebateNum=data.rebateNum--玩家活动期间前X笔充值会返利
    end
    if data.rebateRate then
        self.rebateRate=data.rebateRate--返利比
    end
    if data.cfg then
        self.version=data.cfg--配置版本
    end

end
