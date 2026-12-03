newTipSmallDialog=smallDialog:new()

function newTipSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

-- 新奖励提示（不再是简单的飘字）
function newTipSmallDialog:showNewTipsDialog(reward,layerNum,showCenter)
	local sd=newTipSmallDialog:new()
    sd:initTipsDialog(reward,layerNum,showCenter)
end

-- bgSrc:9宫格背景图片 size:对话框大小 callBack:确定回调函数 textContnt:文字内容 textSize:字体大小
function newTipSmallDialog:initTipsDialog(reward,layerNum,showCenter)
	if G_newTipSmallDialog then
		G_newTipSmallDialog:realClose()
		G_newTipSmallDialog=nil
	else
		G_newTipSmallDialog=self
	end
    local function tmpFunc()
    end
    local rrect=CCRect(0, 50, 1, 1)
    self.dialogLayer=CCLayer:create()

    local startH=G_VisibleSizeHeight/2
    local count=0

    self.propTb={}
    self.teshuPropTb={} -- 声望 经验 能量

    if reward and SizeOfTable(reward) then
    	for k,v in pairs(reward) do
    		if v.type and v.key and v.type=="u" and (v.key=="exp" or v.key=="honors" or v.key=="energy") then
	    		local height=G_VisibleSize.height
	    		if v.key=="energy" then
	    			height=G_VisibleSize.height/2+160
	    		elseif v.key=="honors" then
	    			height=G_VisibleSize.height/2
	    		else
	    			height=G_VisibleSize.height/2+80
	    		end

				local nameLb=GetTTFLabel(v.name,30)
				nameLb:setColor(ccc3(255, 233, 48))
				nameLb:setAnchorPoint(ccp(0,0.5))
				self.dialogLayer:addChild(nameLb)
				local nameW = nameLb:getContentSize().width


				local numLb=GetBMLabel("+" .. v.num,G_GoldFontSrc,25)
				numLb:setAnchorPoint(ccp(0,0.5))
				numLb:setPosition(nameLb:getContentSize().width,nameLb:getContentSize().height/2)
				nameLb:addChild(numLb,1)
				numLb:setScale(0.5)

				local posX = showCenter == true and G_VisibleSize.width/2 or G_VisibleSize.width - 60 - numLb:getContentSize().width * 0.5 - nameW
				local posY = showCenter == true and G_VisibleSize.height/2 or height
				nameLb:setPosition(ccp(posX,posY))

				for i=1,2 do
					local particleSystem=CCParticleSystemQuad:create("public/textShine" ..  i .. ".plist")
					particleSystem:setPosition(ccp(nameLb:getContentSize().width/2+35,nameLb:getContentSize().height/2+15))
					nameLb:addChild(particleSystem,2)
				end

	    		table.insert(self.teshuPropTb,{nameLb,v.key})

    		else
	    		local dialogBg = CCSprite:createWithSpriteFrameName("newTipDi.png")
	    		self.dialogLayer:addChild(dialogBg,1)
	    		dialogBg:setAnchorPoint(ccp(0,0.5))


	    		table.insert(self.propTb,{dialogBg,startH})

	    		local icon
	    		if v.key  then
	    			icon = G_getItemIcon(v,100)
	    		else
	    			icon = CCSprite:createWithSpriteFrameName(v.pic)
	    		end
	    		icon:setScale(60/icon:getContentSize().width)
	    		icon:setPosition(30,dialogBg:getContentSize().height/2)
	    		dialogBg:addChild(icon,1)

	    		
	    		local nameLb = GetTTFLabelWrap(v.name .. "x" .. v.num,25,CCSizeMake(250+200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    		nameLb:setAnchorPoint(ccp(0,0.5))
	    		nameLb:setPosition(70,dialogBg:getContentSize().height/2)
	    		dialogBg:addChild(nameLb,1)

	    		dialogBg:setPosition(G_VisibleSizeWidth+10,startH)
	    		

				startH=startH-70
    			
    		end

    	end
    end
    if layerNum == nil then
    	layerNum = 28
    end
    sceneGame:addChild(self.dialogLayer,layerNum)

    self:showTipRunAction(reward)
    base:removeFromNeedRefresh(self) --停止刷新

end

function newTipSmallDialog:showTipRunAction(reward)
	for k,v in pairs(self.propTb) do
		local moveTo1=CCMoveTo:create(0.4,CCPointMake(G_VisibleSize.width/2-200,v[2]))
		local EaseBounce = CCEaseBackOut:create(moveTo1)
		local delayTime1 = CCDelayTime:create(1.2)
		local delayTime2 = CCDelayTime:create(k*0.2)

		local moveUp=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2-200,v[2]+200))
		local fade=CCFadeTo:create(0.3,0)

		local carray1=CCArray:create()
		carray1:addObject(moveUp)
		carray1:addObject(fade)
		local spa2=CCSpawn:create(carray1)


		local acArr=CCArray:create()
		acArr:addObject(delayTime2)
		acArr:addObject(EaseBounce)
		acArr:addObject(delayTime1)
		acArr:addObject(spa2)

		if k==SizeOfTable(reward) then
			local function realClose()
				if self then
					self:realClose()
					G_newTipSmallDialog=nil
				end
			end
			local fc= CCCallFunc:create(realClose)

			acArr:addObject(fc)
		else
			local function removeFromParent()
				if v[1] then
					v[1]:removeFromParentAndCleanup(true)
				end
			end
			local callFunc=CCCallFunc:create(removeFromParent)
			acArr:addObject(callFunc)
		end
		
		local seq=CCSequence:create(acArr)
		v[1]:runAction(seq)
	end

	for k,v in pairs(self.teshuPropTb) do
		local posX,posY=v[1]:getPosition()

		local moveTo1=CCMoveTo:create(2.5,CCPointMake(posX,posY+100))
		local EaseExponentialOut = CCEaseExponentialOut:create(moveTo1)
		local acArr=CCArray:create()
		acArr:addObject(EaseExponentialOut)
		if k==SizeOfTable(self.teshuPropTb) then
			local function realClose()
				self:realClose()
				G_newTipSmallDialog=nil
			end
			local fc= CCCallFunc:create(realClose)

			acArr:addObject(fc)
		else
			local function removeFromParent()
				if v[1] then
					v[1]:removeFromParentAndCleanup(true)
				end
			end
			local callFunc=CCCallFunc:create(removeFromParent)
			acArr:addObject(callFunc)
		end
		local seq=CCSequence:create(acArr)
		v[1]:runAction(seq)
	end
	
end

function newTipSmallDialog:dispose()
end




