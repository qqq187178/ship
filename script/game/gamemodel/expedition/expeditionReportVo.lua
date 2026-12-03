expeditionReportVo={}
function expeditionReportVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


--rid			战报id
--type 			自己是否是攻击者 1攻击 2防守
--uid 			自己的id
--name 			自己的名字
--enemyId		对方的id
--enemyName 	对方的名字
--enemyLevel 	对方的等级
--time			时间
--isVictory		是否获胜
--report 		战斗信息
--lostShip		损失坦克
--accessory		配件信息
--hero 			英雄数据
--place 		第几关
--superEquip    超级装备
--reportFlag    是否已经获取了战报数据
function expeditionReportVo:initWithData(rid,type,uid,name,enemyId,enemyName,enemyLevel,time,isVictory,place)
	self.rid=rid
	self.type=type
	self.uid=uid or 0
	self.name=name or ""
	self.enemyId=enemyId or 0
	self.enemyName=enemyName or ""
	if self.enemyId==0 then
		self.enemyName=getlocal(enemyName)
	end
	self.enemyLevel=enemyLevel or 1
	self.time=time or 0
	self.isVictory=isVictory or 1
    self.place=place
    self.reportFlag = 0--未获取战报相关数据
end

function expeditionReportVo:initContentWithData(report,lostShip,accessory,hero,superEquip,plane)
	self.report=report or {}
	self.lostShip=lostShip or {}
    self.accessory=accessory or {}
    self.hero=hero or {{{},0},{{},0}}
    self.superEquip = superEquip
    self.plane=plane
    self.reportFlag = 1--已获取战报相关数据
end

function expeditionReportVo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo)
	self.userinfo = userinfo
	self.attackerPic = attackerPic
	self.defenserPic = defenserPic
	self.dmginfo = dmginfo
end