acCatchMouseSp = {}

function acCatchMouseSp:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCatchMouseSp:init(mouseData,mapSp,showAttEff)
	self.showAttEff=showAttEff
	self.idx=1
    self.rodeIdx=1
    self.baojiIdx=-1
    self.isDie=false
    self.attNum=0
	local vo=acCatchMouseVoApi:getAcVo()
    local rodeData=vo.rodeData
    local startPoint=vo.startPoint
    self.speed=vo.speed
    self.mouseData=mouseData
    self.curHp=mouseData.hpMax
	self.rodeData=rodeData["r"..mouseData.rodeType]
    self.taData=vo.taData["r"..mouseData.rodeType]
    self.endPoint=vo.endPoint

    if self.mSp==nil then
		self.mSp=CCSprite:createWithSpriteFrameName("acCM_mouse1.png")
		self.mSp:setOpacity(0)
		mapSp:addChild(self.mSp,2)
		self.mSp:setAnchorPoint(ccp(0.5,0.5))
		local addx=self.mSp:getContentSize().width*0.5
	    local addy=self.mSp:getContentSize().height*0.5
		self.mSp:setPosition(ccp(startPoint.x,startPoint.y))

		local hpSp_bkg=CCSprite:createWithSpriteFrameName("acCM_mouse_t0.png")
	    self.mSp:addChild(hpSp_bkg)
	    hpSp_bkg:setAnchorPoint(ccp(0.5,0))
	    local posy=-hpSp_bkg:getContentSize().height*0.5
	    hpSp_bkg:setPosition(ccp(addx+2,addy+posy))

		local hpSp_bkg2=CCSprite:createWithSpriteFrameName("acCM_mouse_t"..mouseData.type..".png")
	    self.mSp:addChild(hpSp_bkg2)
	    hpSp_bkg2:setAnchorPoint(ccp(0.5,0))
	    local posy=-hpSp_bkg2:getContentSize().height*0.5
	    hpSp_bkg2:setPosition(ccp(addx+2,addy+posy))

		self.hpSp=CCSprite:createWithSpriteFrameName("acCM_mouse_t0.png")
	    self.mSp:addChild(self.hpSp)
	    self.hpSp:setScaleY(0)

	    local hpSp_bkg2=CCSprite:createWithSpriteFrameName("acCM_mouse_tt"..mouseData.type..".png")
	    self.mSp:addChild(hpSp_bkg2)
	    hpSp_bkg2:setAnchorPoint(ccp(0.5,0))
	    local posy=-hpSp_bkg2:getContentSize().height*0.5
	    hpSp_bkg2:setPosition(ccp(addx+2,addy+posy))

	    self.mouseSpTb={}
	    for i=1,4 do
	    	local mSp=CCSprite:createWithSpriteFrameName("acCM_mouse"..i..".png")
		    mSp:setAnchorPoint(ccp(0.5,0.5))
		    mSp:setPosition(ccp(addx,addy))
		    self.mSp:addChild(mSp)
		    self.mouseSpTb[i]=mSp

		    if i>1 then
			    mSp:setVisible(false)
			elseif i==4 then
				mSp:setOpacity(150)
			end
	    end

	    self.baojiSpTb={}
	    for i=1,14 do
	    	local mSp=CCSprite:createWithSpriteFrameName("acCM_mouse_baoji_"..i..".png")
		    mSp:setAnchorPoint(ccp(0.5,0.5))
		    mSp:setPosition(ccp(addx,addy))
		    mSp:setVisible(false)
		    self.mSp:addChild(mSp)
		    self.baojiSpTb[i]=mSp
	    end
	end

    return self.mSp
end

function acCatchMouseSp:fastTick()
	if self.baojiIdx>=0 then
		self:showBaoJiEff()
	end

	local function showFun(idx)
		for k,v in pairs(self.mouseSpTb) do
			v:setVisible(false)
		end
		self.mouseSpTb[idx]:setVisible(true)
	end
	
	local speed=5
	self.idx=self.idx+1
	if self.idx==speed then
		showFun(1)
	elseif self.idx==speed*2 then
		showFun(2)
	elseif self.idx==speed*3 then
		showFun(3)
	elseif self.idx>speed*3 then
		self.idx=1
	end
end

function acCatchMouseSp:run()
	if self.isDie==true then
		do return end
	end

	self:fastTick()

	if self.rodeIdx > SizeOfTable(self.rodeData) then
		return
	end
	local spx = self.mSp:getPositionX()
	local spy = self.mSp:getPositionY()
	local speed=tonumber(self.speed)
	local rd = self.rodeData[self.rodeIdx]

	local vx1=tonumber(rd.x1)
	local vx2=tonumber(rd.x2)
	local vy1=tonumber(rd.y1)
	local vy2=tonumber(rd.y2)
	local vx=tonumber(rd.x)
	if vx1 and spx>=vx1 and spx<vx2 then
		local moveX=spx+speed
		if moveX>vx2 then
			moveX=vx2
		end
		self.mSp:setRotation(0)
		self.mSp:setPositionX(moveX)
	    self:checkHp(spx,spy,1)
		do return end
	elseif vy1 and spx==vx then
		if vy1<vy2 then
			if spy>=vy1 and spy<vy2 then
				self.mSp:setRotation(-90)
				self:checkHp(spx,spy,2)
				local moveY=spy+speed
				if moveY>vy2 then
					moveY=vy2
				end
				self.mSp:setPositionY(moveY)
				do return end
			end
		elseif vy1>vy2 then
			if spy>vy2 and spy<=vy1 then
				self.mSp:setRotation(90)
				self:checkHp(spx,spy,3)
				local moveY=spy-speed
				if moveY<vy2 then
					moveY=vy2
				end
				self.mSp:setPositionY(moveY)
				do return end
			end
		end
	end
	self.rodeIdx=self.rodeIdx+1

	do return end
end

function acCatchMouseSp:checkHp(spx,spy,rtype)
	local posx=self.hpSp:getContentSize().width*0.5
    local posy=self.hpSp:getContentSize().height*0.5
    local addx=self.mSp:getContentSize().width*0.5
    local addy=self.mSp:getContentSize().height*0.5

	local loseHp=0
	if spx==self.endPoint.x-1 and spy==self.endPoint.y then
		loseHp=-1--如果走完全程，死了
	end
	for k,v in pairs(self.taData) do
		for m,n in pairs(v) do
			if spx==n.x and spy==n.y then
				self.attNum=self.attNum+1
				loseHp=self.mouseData.loseHpTb[self.attNum] or 0
				if loseHp>0 then
					self.showAttEff(tonumber(RemoveFirstChar(k)),ccp(spx,spy))
					if loseHp==2 then
						self.baojiIdx=0
						self.mouseSpTb[4]:setVisible(true)
					else
						self.curHp=self.curHp-loseHp
						self.mouseSpTb[4]:setVisible(true)
					end
					self.curHp=self.curHp-self.mouseData.attNumTb[loseHp]
					if self.curHp < 0 then
						self.curHp=0
					end
					break
				elseif loseHp==0 then
					do return end
				elseif loseHp==-1 then
					self.showAttEff(tonumber(RemoveFirstChar(k)),ccp(spx,spy))
				end
			end
		end
	end
	if loseHp==-1 then 
		self:die()
		self.curHp=0
	end
	local curNum=1-self.curHp/self.mouseData.hpMax
	if rtype==1 then
		self.hpSp:setAnchorPoint(ccp(0.5,1))
	    self.hpSp:setPosition(ccp(addx+2,addy+posy))
	    self.hpSp:setScaleX(1)
		self.hpSp:setScaleY(curNum)
	elseif rtype==2 then
		self.hpSp:setAnchorPoint(ccp(1,0.5))
		self.hpSp:setPosition(ccp(addx+2+posx,addy))
		self.hpSp:setScaleY(1)
		self.hpSp:setScaleX(curNum)
	elseif rtype==3 then
		self.hpSp:setAnchorPoint(ccp(0,0.5))
		self.hpSp:setPosition(ccp(addx+2-posx,addy))
		self.hpSp:setScaleY(1)
		self.hpSp:setScaleX(curNum)
	end
end

function acCatchMouseSp:showBaoJiEff()
	self.baojiIdx=self.baojiIdx+1
	if self.baojiIdx>14 then
		self.baojiIdx=-1
	else
		for k,v in pairs(self.baojiSpTb) do
			v:setVisible(false)
		end
		self.baojiSpTb[self.baojiIdx]:setVisible(true)
	end
end

function acCatchMouseSp:die()
	self.isDie=true
	for k,v in pairs(self.baojiSpTb) do
		v:setVisible(false)
	end
	for k,v in pairs(self.mouseSpTb) do
		v:setVisible(false)
	end
	self.mouseSpTb[1]:setVisible(true)
end
