defenceEnemyReportVo={}
function defenceEnemyReportVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


--rid			战报id
--type 			自己是否是攻击者 1攻击 2防守
--uid 			自己的id
--name 			自己的名字
--enemyName 	对方的名字
--enemyLevel 	对方的等级
--time			时间
--isVictory		是否获胜
--report 		战斗信息
--lostShip		损失坦克
--accessory		配件信息
--hero 			英雄数据
--superEquip    超级装备
--reportFlag    是否已经获取了战报数据

--isRead        是否已读
--roundNum      第几波叛军
--troopsPos     部队位置
--helperName    协防者名字
--scoreNum      抵御成功获得的积分值
--loseRate      损失率
--rtype         战报类型
--ouid          另一个uid
--sortId        用作战报列表的排序
function defenceEnemyReportVo:initWithData(rid,type,uid,name,enemyName,enemyLevel,time,isVictory,isRead,roundNum,troopsPos,helperName,scoreNum,loseRate,rtype,ouid,sortId)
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
	self.isVictory=isVictory
    self.place=place
    self.reportFlag = 0--未获取战报相关数据
	self.isRead=0
	self.roundNum=roundNum
	self.troopsPos=troopsPos
	self.helperName=helperName or ""
	self.scoreNum=scoreNum
	self.loseRate=loseRate
	self.rtype=rtype
	self.ouid=ouid
	self.sortId=sortId
end

function defenceEnemyReportVo:initContentWithData(report,lostShip,accessory,hero,superEquip,plane)
	self.report=report or {}
	self.lostShip=lostShip or {}
    self.accessory=accessory or {}
    self.hero=hero or {{{},0},{{},0}}
    self.superEquip = superEquip
    self.plane=plane
    self.reportFlag = 1--已获取战报相关数据
end

function defenceEnemyReportVo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo)
	self.userinfo = userinfo
	self.attackerPic = attackerPic
	self.defenserPic = defenserPic
	self.dmginfo = dmginfo
end