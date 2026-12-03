battleReportVo={}
function battleReportVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--report={rid=1,type=1,target="player",place={x="123",y="324"},time=time,isVictory=true,awardTab=awardTab,resourceTab=resourceTab,lostShip=lostShip,credit="+4",islandType=2,helpDefender=""}
--type 类型为1，战斗报告
--islandType 岛屿类型 1~5资源岛，6玩家，7叛军 8名将试炼目标点
--attacker 攻击者信息 {id,name,level,allianceName}
--defender 目标信息 {id,name,level,allianceName}
--place 地点 {x,y}
--isVictory 是否获胜
--award 奖励
--resource 掠夺或掠夺资源
--lostShip 双方损失战船
--credit 获得或损失荣誉
--helpDefender 协防部队
--report 战斗信息
--accessory 配件信息
--aLandform 攻击方地形类型
--dLandform	防守方地形类型
--rp 		军功 {攻击方,防守方}
--hero 		英雄信息，{{攻击方将领信息,将领强度},{防守方将领信息,将领强度}}
--cityBoom  目标的繁荣度
--fromWay   目标坐标的获取方式 0-未使用道具 1-使用道具
--superEquip 装备信息{攻击方装备ID,防守方装备ID}
--battleRichLevel 富矿等级
--domainType  海域战争的建筑id
--domainBuildDura  海域战争显示建筑损失耐久

function battleReportVo:initWithData(rid,type,islandType,attacker,defender,place,level,time,islandOwner,isVictory,award,resource,lostShip,credit,helpDefender,report,attackerPlace,accessory,aLandform,dLandform,acaward,rp,hero,cityBoom,fromWay,superEquip,goldMineLv,disappearTime,pic,rebel,battleRichLevel,domainType,domainBuildDura,plane,aitroops,airShipId,gatherDamageId)
	self.rid=rid
	self.type=type
	self.islandType=islandType
	self.attacker=attacker
	self.defender=defender
	self.place=place
    self.level=level
	self.time=time
	self.islandOwner=islandOwner
	self.isVictory=isVictory
	self.award=award
	self.resource=resource
	self.lostShip=lostShip
	self.credit=credit
	self.helpDefender=helpDefender
    self.report=report
    self.attackerPlace=attackerPlace
    self.accessory=accessory
    self.aLandform=aLandform
    self.dLandform=dLandform
    self.acaward = acaward
    self.rp=rp or {0,0}
    self.hero=hero
    self.cityBoom=cityBoom
    self.fromWay=fromWay
    self.superEquip=superEquip
    self.richLevel=battleRichLevel or 0
    self.goldMineLv=goldMineLv or 0
    self.disappearTime=disappearTime or 0
    self.pic=pic or 1
    self.rebel=rebel or {}
    self.domainType = domainType
    self.domainBuildDura = domainBuildDura
    self.plane=plane
    self.aitroops=aitroops
    self.airShipId=airShipId
    self.gatherDamageId = gatherDamageId
end

--初始化名将试炼战报中的数据
function battleReportVo:initWithData2(heroTrialData)
    self.heroTrialData = heroTrialData
    if heroTrialData.ownId and heroTrialData.ownId == playerVoApi:getUid() then
        self.isMyTask = true
    else
        self.isMyTask = false--该任务点是否是当前玩家所选择的任务点
    end
end

-- omegaBoss 欧米伽小队的攻击数据
-- zjgxS20LoseRate 战机革新死斗技能自己死兵的比例
function battleReportVo:initWithData3(armor,alienWeapon,dmginfo,helpDefenderInfo,bdrate,badge,invader,omegaBoss,zjgxS20LoseRate,ylbdMonster,warLandBoom)
    self.armor = armor
    self.alienWeapon = alienWeapon
    self.dmginfo = dmginfo
    self.helpDefenderInfo = helpDefenderInfo
    self.bdrate = bdrate
    self.badge = badge
    self.invader=invader
    self.omegaBoss = omegaBoss
    self.zjgxS20LoseRate = zjgxS20LoseRate
    self.ylbdMonster = ylbdMonster
    self.warLandBoom = warLandBoom
end