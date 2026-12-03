-- 精英关卡的数据 （剧情战役）
elitePointVo={}
function elitePointVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function elitePointVo:initWithData(sid,starNum,isUnlock,chapterTab)
	self.sid=sid
	self.starNum=starNum
	self.isUnlock=isUnlock
	self.chapterTab=chapterTab
end