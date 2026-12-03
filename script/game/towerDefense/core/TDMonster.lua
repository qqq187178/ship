TDMonster = {}

function TDMonster:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mNode=nil
    nc.moveIdx=2
   	-- self.beAtting=false --是否在被攻击中
   	nc.minSpeedTb={} --减速效果
   	nc.isDie=false
   	nc.randomX=math.random(-90,90)
   	nc.randomY=math.random(-10,10)
   	-- nc.attSoundId=-1
   	nc.beAttEff=nil
   	nc.beAttEffIdx=1
    return nc
end

function TDMonster:init(vo)
	local mscale=vo.multiple
	self.vo=vo
	self.vo.sx=self.vo.sx+self.randomX
	self.id=self.vo.id
	local parentSp=TDMapVoApi:getMapMainNode()

	if self.vo.isEffMonster==true then
		local shipPic, rid=TDMonsterVoApi:getPicByImgId(self.vo.image, self.vo.r, true)
		self.mNode=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), self.vo.pic, {anchorCcp=ccp(0,0), childNum=self.vo.childNum, opacity=0, scale=mscale})
		self.effMsp=G_addOneEff(self.mNode, ccp(0,0), 12, "m"..self.vo.image.."_a"..rid.."_", {anchorCcp=ccp(0.5,0.5), delay=0.07, isblend=false, scale=1})
	else
		self.mNode=G_addSp(parentSp, ccp(self.vo.sx, self.vo.sy), self.vo.pic, {anchorCcp=ccp(0.5,0.5), childNum=self.vo.childNum, scale=mscale})
	end
	local mspW=G_getW(self.mNode)*mscale
	local mspH=G_getH(self.mNode)*mscale

	-- self.msp=G_addSp(self.mNode, ccp(mspW*0.5,mspH*0.5), self.vo.pic, {anchorCcp=ccp(0.5,0.5), opacity=0})

	-- hp
	local tParentSp=TDMapVoApi:getMapTowerNode()
	self.proBkg=G_addSp(tParentSp, ccp(self.vo.sx, self.vo.sy+mspH*0.5), "td_hp1.png", {anchorCcp=ccp(0.5,0)})
	self.hpSp=G_addSp(self.proBkg, ccp(0, 0), "td_hp2.png", {anchorCcp=ccp(0,0)})

	-- 水花
	local shParent=TDMapVoApi:getMapCellNode()
	if self.vo.isEffMonster==true then
		self.wbkg=G_addSp(shParent, ccp(self.vo.sx, self.vo.sy), "td_ship_water1.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
		self.wbkg:setScaleY(0.8)

		local scale=mspW/150
		self.shSp=G_addOneEff(self.wbkg, ccp(G_getW(self.wbkg)*0.5, G_getH(self.wbkg)*0.5-20), 10, "td_ship_water", {anchorCcp=ccp(0.5,0.5), delay=0.1, scale=scale})
	else
		self.wbkg=G_addSp(shParent, ccp(self.vo.sx, self.vo.sy), "td_ship_water1.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
		self.wbkg:setScaleY(0.8)

		local scale=mspW/150
		self.shSp=G_addOneEff(self.wbkg, ccp(G_getW(self.wbkg)*0.5, G_getH(self.wbkg)*0.5-20), 10, "td_ship_water", {anchorCcp=ccp(0.5,0.5), delay=0.1, scale=scale})
	end

end

function TDMonster:dispose()
	if self.beAttEff then
		self.beAttEff:stopAllActions()
	    self.beAttEff:removeFromParentAndCleanup(true)
	    self.beAttEff=nil
	end
	-- if self.attSoundId~=-1 then
 --        TDSoundMag:stopSound(self.attSoundId)
 --        self.attSoundId=-1
 --    end
	if self.shSp then
	    self.shSp:removeFromParentAndCleanup(true)
	    self.shSp=nil
	end
	if self.wbkg then
	    self.wbkg:removeFromParentAndCleanup(true)
	    self.wbkg=nil
	end
	if self.proBkg then
	    self.proBkg:removeFromParentAndCleanup(true)
	    self.proBkg=nil
	end
	if self.mNode then
	    self.mNode:removeFromParentAndCleanup(true)
	    self.mNode=nil
	    self.vo=nil
	end
end

-- 被攻击事件，掉血啥的
function TDMonster:beAtt(attNum)
	if self.isDie==false then
		self.vo.hp=math.max(0, self.vo.hp-attNum)
		self.hpSp:setScaleX(self.vo.hp/self.vo.maxHp)

		if self.vo.hp<=0 then
			self:die()
		end
	end
end

function TDMonster:beAtt2(attNum)
	if self.isDie==false and self.beAttEff==nil then
		local tParentSp=TDMapVoApi:getMapTowerNode()
	    local scale=math.random(0.8,1)
	    self.beAttEff=G_addSp(tParentSp, ccp(self.vo.sx, self.vo.sy), "td_fire_t2_a2_1.png", {anchorCcp=ccp(0.5,0.5), scale=1, childNum=100000})
	    self.beAttEffIdx=1
	end
	self:beAtt(attNum)
end

function TDMonster:removeBeAttEff2()
	if self.beAttEff then
		self.beAttEff:stopAllActions()
	    self.beAttEff:removeFromParentAndCleanup(true)
	    self.beAttEff=nil
	end
end

function TDMonster:die()
	self.isDie=true
	-- 死亡情况 1.被塔干掉 2.跑到了终点
	if self.vo.hp<=0 then
		local getNum=self.vo.killGetRes
		local curNum=TDMapSceneVoApi:getResNum()
		TDMapSceneVoApi:setResNum(curNum+getNum)
	end

    local curSpeed=TDMapSceneVoApi:getSpeed()
	local tParentSp=TDMapVoApi:getMapTowerNode()
	G_addOneEff(tParentSp, ccp(self.vo.sx, self.vo.sy), 22, "td_dieEff", {delay=0.05/curSpeed, isblend=false, isOne=true, scale=1})

    self:dispose()
end

function TDMonster:setMinSpeed(tid, minSpeed)
	if self.minSpeedTb[tid]~=minSpeed then
	    self.minSpeedTb[tid]=minSpeed
	end
end

-- 到达目的地
function TDMonster:arrive()
	local dmg=self.vo.dmg
	local curHp=TDMapSceneVoApi:getMapHp()
	TDMapSceneVoApi:setMapHp(curHp-dmg)
	self:die()
end

function TDMonster:getSpeed()
	local minSpeed=0
	for k,v in pairs(self.minSpeedTb) do
		minSpeed=math.max(minSpeed, v)
	end
	return self.vo.speed*(1-minSpeed)
end

function TDMonster:checkSpeedEff()
	if self:getSpeed()~=self.vo.speed then
		if self.isMinSpeed==false then
			self.isMinSpeed=true

			local curSpeed=TDMapSceneVoApi:getSpeed()
			if self.vo.isEffMonster==true then
				self.jsEff=G_addOneEff(self.mNode, ccp(0,0), 10, "td_fire_t3_a4_", {anchorCcp=ccp(0.5,0.5), delay=0.05/curSpeed, scale=0.6})
			else
				self.jsEff=G_addOneEff(self.mNode, ccp(G_getW(self.mNode)*0.5, G_getH(self.mNode)*0.5), 10, "td_fire_t3_a4_", {anchorCcp=ccp(0.5,0.5), delay=0.05/curSpeed})
			end
		end
	else
		self.isMinSpeed=false
		if self.jsEff then
			self.jsEff:stopAllActions()
			self.jsEff:removeFromParentAndCleanup(true)
			self.jsEff=nil
		end
	end
end

function TDMonster:move(dt)
	if self.isDie==true or self.vo==nil then
		return
	end
	if self.moveIdx>#self.vo.pathTb then
		self:arrive()
		return
	end

	self:checkSpeedEff()
	local targetCell=self.vo.pathTb[self.moveIdx]
	local targetX=targetCell.vo.sx+self.randomX
	local targetY=targetCell.vo.sy+self.randomY
	local curX=self.vo.sx
	local curY=self.vo.sy
	local moveDis=self:getSpeed()*dt
	
	local x1,y1,x2,y2=curX,curY,targetX,targetY
	local r=math.atan2(y2-y1,x2-x1)*180/math.pi
	local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
	local r1=math.sin(math.rad(r))--y弧度
    local r2=math.cos(math.rad(r))--x
    local moveX=curX+moveDis*r2
    local moveY=curY+moveDis*r1

    if disNum<moveDis then
    	moveX=targetX
    	moveY=targetY
    	self.moveIdx=self.moveIdx+1
    end

    local shipPic, rid=TDMonsterVoApi:getPicByImgId(self.vo.image, r, self.vo.isEffMonster)

    self.wbkg:setPosition(moveX, moveY)
    -- print("lsdjfl", rid, r)
    local sr=45
    local rTb={0, sr*1, sr*2, sr*3, sr*4, sr*5, sr*6, sr*7}
    self.shSp:setRotation(rTb[rid+1])

    if shipPic~=self.vo.pic then
    	if self.vo.isEffMonster==false then
    		self.mNode:initWithSpriteFrameName(shipPic)
    	else
    		self:rotationMonster(rid)
    	end
    end

    self.vo:move(moveX, moveY, r, shipPic)
    self.proBkg:setPosition(moveX, moveY+G_getH(self.mNode)*0.5)
	self.mNode:setPosition(moveX, moveY)

	if self.beAttEff then
		self.beAttEffIdx=self.beAttEffIdx+1
		if self.beAttEffIdx>12 then
			self.beAttEffIdx=1
		end
		self.beAttEff:initWithSpriteFrameName("td_fire_t2_a2_"..self.beAttEffIdx..".png")
		self.beAttEff:setPosition(moveX, moveY)
	end
end

function TDMonster:rotationMonster(rid)
	-- self.mNode:initWithSpriteFrameName(shipPic)
	if self.effMsp then
		self.effMsp:stopAllActions()
		self.effMsp:removeFromParentAndCleanup(true)
		self.effMsp=nil
	end
	self.effMsp=G_addOneEff(self.mNode, ccp(0,0), 12, "m"..self.vo.image.."_a"..rid.."_", {anchorCcp=ccp(0.5,0.5), delay=0.07, isblend=false, scale=1})
end
