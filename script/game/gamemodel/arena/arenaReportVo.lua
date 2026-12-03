arenaReportVo={}
function arenaReportVo:new()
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
--time			时间
--isRead		是否已读
--isVictory		是否获胜
--report 		战斗信息
--rankChange	排名变化
--lostShip		损失坦克
--accessory		配件信息
--initReport	是否有战报数据，没数据需请求后台
--hero 			英雄数据
--superEquip    超级装备数据
function arenaReportVo:initWithData(rid,type,uid,name,enemyId,enemyName,time,isRead,isVictory,report,rankChange,lostShip,accessory,initReport,hero,superEquip,plane)
	self.rid=rid
	self.type=type
	self.uid=uid or 0
	self.name=name or ""
	self.enemyId=enemyId or 0
	self.enemyName=enemyName or ""
	self.time=time or 0
	self.isRead=isRead or 0
	self.isVictory=isVictory or 1
	self.report=report or {}
	self.rankChange=rankChange or 0
	self.lostShip=lostShip or {}
    self.accessory=accessory or {}
    self.initReport=initReport or false
    self.hero=hero or {{{},0},{{},0}}
    self.superEquip=superEquip
    self.plane = plane
end
function arenaReportVo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon,warLandBoom)
	self.userinfo = userinfo
	self.attackerPic = attackerPic
	self.defenserPic = defenserPic
	self.dmginfo = dmginfo
	self.armor = armor
	self.alienWeapon = alienWeapon
	self.warLandBoom = warLandBoom
end