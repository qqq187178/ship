checkPointVo={}
function checkPointVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function checkPointVo:initWithData(sid,starNum,isUnlock,chapterTab)
	self.sid=sid
	self.starNum=starNum
	self.isUnlock=isUnlock
	self.chapterTab=chapterTab
end