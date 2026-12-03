emailVo={}
function emailVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function emailVo:initWithData(eid,sender,from,to,title,content,time,isRead,attackData,gift,reward,isReward,flick,userParm,lockState,worldWarPoint,headlinesData,seaWarFlag,unionDrillFlag)
	self.eid=eid  		--消息ID
	self.sender=sender	--发件人ID
	self.from=from		--发件人名字
	self.to=to			--收件人名字
	self.title=title
	self.content=content
	self.time=time
	self.isRead=isRead
	self.attackData=attackData
	self.gift=gift			--是否是奖励邮件，>=1是，0否，-1是军团邮件
	self.reward=reward		--奖励
	self.isReward=isReward	--是否领取过奖励，1是，0否
	self.flick=flick 		--是否闪光
	self.userParm = userParm--发件人的个人信息
	self.lockState = tonumber(lockState) -- 邮件的锁定状态,初始为0（不锁定）
	self.worldWarPoint = worldWarPoint or 0 	--世界争霸积分奖励
	self.headlinesData=headlinesData	--头条信息

	--是否是军团全体邮件，0：否，1：是
	if self.isAllianceEmail==nil then
		self.isAllianceEmail=0
	end
	if gift and gift==-1 then
		self.isAllianceEmail=1
	end
	self.seaWarFlag=seaWarFlag
	self.unionDrillFlag = unionDrillFlag
end

--记录邮件是否改过显示的名字 [2021/06/16 by wangdongqi]
function emailVo:ischangeName(ischanged) -- 是否改变了
	self.changeName =  ischanged
end

--设置战斗结果（只有在改造后的战斗报告中才有，有就显示，没有就不显示）
function emailVo:setResultValue(resultValue)
	self.resultValue = resultValue --（1进攻成功、2进攻失败、3防守成功、4防守失败）
end