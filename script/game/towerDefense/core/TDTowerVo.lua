TDTowerVo = {}

function TDTowerVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function TDTowerVo:init(cfg, posTb, cell)
	self.lv=1
	self.tid=posTb.x.."-"..posTb.y.."-"..base.serverTime

	-- cid=炮塔id，
	-- type=炮塔类型（1=范围溅射，2=单体攻击，3=范围减速），
	-- imageId=炮塔图像id，
	-- needShip=解锁需要船id及数量，
	-- lvUpNeedRes=升级消耗的资源数量（{建造需要消耗数量，升到2级消耗数量，升到3级消耗数量}），
	-- composeGetRes=分解对应等级的炮塔返还的资源数量，
	-- dmg=每级炮塔每次攻击的伤害值，
	-- attackIntervalTime=每级炮塔每隔几秒攻击一次（造成一次伤害），
	-- attackRange=每级炮塔的攻击范围，
	-- attackNums=攻击目标数量（x=具体数量，0=在范围内的全体敌方），
	-- eValue=特殊效果参数---怪物移动速度=怪物配置初始速度*（1-eValue），
	-- eValue2=特殊效果参数2，
	-- bulletSPerSec=炮弹每秒移动像素

	self.cfg=cfg
	self.cid=cfg.cid
	self.type=cfg.type
	self.imageId=cfg.imageId
	self.needShip=cfg.needShip
	self.lvUpNeedRes=cfg.lvUpNeedRes[self.lv+1] or cfg.lvUpNeedRes[self.lv]
	self.dmg=cfg.dmg[self.lv]
	self.composeGetRes=cfg.composeGetRes[self.lv]
	self.attackIntervalTime=cfg.attackIntervalTime[self.lv]
	self.attackRange=cfg.attackRange[self.lv]
	self.bulletSPerSec=cfg.bulletSPerSec
	self.eValue=cfg.eValue and cfg.eValue[self.lv]
	self.eValue2=cfg.eValue2 and cfg.eValue2[self.lv]
	self.attackNums=cfg.attackNums[self.lv]
	self.remainHp=cfg.remainHp
	self.attackPos=cfg.attackPos

	self.cell=cell
	self.sx=posTb.x
	self.sy=posTb.y
	self.r=0
	self.rid=0
end

function TDTowerVo:getFirePos(idx)
	if self.type==1 then
		return self:getFirePos1(idx)
	elseif self.type==2 then
		return self:getFirePos2(idx)
	end
end

function TDTowerVo:getFirePos1(idx)
	local posTb=self.attackPos[self.rid+1][idx]
	local addY=110

    if self.rid==0 or self.rid==4 then
        addY=addY+50
    elseif self.rid==6 then
        addY=addY+120
    elseif self.rid==5 or self.rid==7 then
        addY=addY+80
    end
	return ccp(posTb[1], posTb[2]+addY)
end

function TDTowerVo:getFirePos2(idx)
	local posTb=self.attackPos[self.rid+1]
    local addX=0
    local addY=100

    if self.rid==0 then
        addY=addY+5
    elseif self.rid==1 then
        addY=addY-80
    elseif self.rid==2 then
        addY=addY-100
    elseif self.rid==3 then
        addY=addY-60
    elseif self.rid==4 then
        addY=addY+10
    elseif self.rid==5 then
        addY=addY+100
    elseif self.rid==6 then
        addY=addY+130
    elseif self.rid==7 then
        addY=addY+100
    end

    if self.cid==6 then
    	if self.rid<5 then
    		addY=addY-15
    	else
    		addY=addY-30
    	end
    elseif self.cid==8 then
    	if self.rid<5 then
    		addY=addY+20
    	elseif self.rid==6 then
    		addY=addY+50
    	end
    end
	return ccp(posTb[1][1]+addX, posTb[1][2]+addY)
end

function TDTowerVo:levelUp()
	local cfg=self.cfg
	self.lv=self.lv+1
	self.lvUpNeedRes=cfg.lvUpNeedRes[self.lv+1] or cfg.lvUpNeedRes[self.lv]
	self.composeGetRes=cfg.composeGetRes[self.lv]
	self.attackIntervalTime=cfg.attackIntervalTime[self.lv]
	self.attackRange=cfg.attackRange[self.lv]
	self.eValue=cfg.eValue and cfg.eValue[self.lv]
	self.attackNums=cfg.attackNums[self.lv]
	self.dmg=cfg.dmg[self.lv]
	-- self.eValue2=cfg.eValue2 and cfg.eValue2[self.lv]
end

-- function TDTowerVo:resetSpeed()
-- 	if self.attackIntervalTime and self.cfg then
-- 		self.attackIntervalTime=self.cfg.attackIntervalTime[self.lv]/TDMapSceneVoApi:getSpeed()
-- 	end
-- end


