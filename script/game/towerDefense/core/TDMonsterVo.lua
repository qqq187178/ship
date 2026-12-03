TDMonsterVo = {}

function TDMonsterVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function TDMonsterVo:init(cfg, posTb, parent, pathTb, childNum)
	-- mid=怪物id，image=怪物形象id，isBoss=是否为boss，hp=怪物血量，
	-- distancePerSec=怪物每秒移动速度，dmg=怪物到达终点扣除基地血量，
	-- killGetRes=被击杀可获得资源数量
	self.cfg=cfg
	self.id="m"..(base.serverTime+math.random(10000,99999))
	self.mid=cfg.mid
	self.image=cfg.image
	self.isBoss=cfg.isBoss
	self.hp=cfg.hp
	self.maxHp=cfg.hp
	self.speed=cfg.distancePerSec*TDMapSceneVoApi:getSpeed()
	self.dmg=cfg.dmg
	self.killGetRes=cfg.killGetRes
	self.childNum=childNum

	self.pathTb=pathTb
	self.parent=parent
	self.sx=posTb.x
	self.sy=posTb.y
	self.r=0
	self.isEffMonster=self:checkEffMonster()
	self.pic=TDMonsterVoApi:getPicByImgId(self.image, self.r, self.isEffMonster)
	self.multiple=cfg.multiple
end

function TDMonsterVo:resetSpeed()
	if self.speed and self.cfg then
		self.speed=self.cfg.distancePerSec*TDMapSceneVoApi:getSpeed()
	end
end

function TDMonsterVo:checkEffMonster()
	local effMTb={6,11,12,13}
	for k,v in pairs(effMTb) do
		if v==self.image then
			return true
		end
	end
	return false
end

function TDMonsterVo:move(x, y, r, shipPic)
	self.sx=x
	self.sy=y
	self.r=r
	self.pic=shipPic
end
