
-- 战争传记 关卡挑战选船弹板
local warTaleSelectTankSmallDialog=smallDialog:new()

function warTaleSelectTankSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function warTaleSelectTankSmallDialog:dispose()
	self.stageIdx = nil
	self.curStageInfo = nil
	self.maxNum = nil
	self.curSelectTankNum = nil
	self.selectTankId = nil
	self.layerNum = nil
	self.bgSize = nil
	
end

-- posIdx: 布阵位置几号位
function warTaleSelectTankSmallDialog:init(layerNum,selectTankHandler,posIdx, stageIdx)
	self.stageIdx = stageIdx
	self.limitArray, self.notUpPos, self.limitUpNum, self.tankZhongNum, self.tankTypeNum = warTaleVoApi:getLimitInfo( stageIdx )

	--当前上阵的信息
    local tankTb = warTaleVoApi:getTankArray( self.stageIdx )
	local tankZhongNum = 0 --坦克上阵种
	local tankTypeNum = 0 --坦克上阵类
	local tmpZhong = {}
	local tmpType = {}
	for kk, vv in pairs(tankTb) do
		if vv and vv[1] then --这个位置有坦克
			local tankId = vv[1]
			local tankType = tonumber(tankCfg[tankId].type)
			tmpZhong[tankId] = 1
			tmpType[tankType] = 1		
		end
	end
	tankZhongNum = SizeOfTable(tmpZhong)   
	tankTypeNum = SizeOfTable(tmpType) 

	self.curStageInfo = warTaleVoApi:getBattleFieldInfo(self.stageIdx)
	self.maxNum = self.curStageInfo.myNum --带兵量
	self.curSelectTankNum = 0 --当前选择坦克的数量
	self.selectTankId = nil --当前选择的坦克id

	self.layerNum=layerNum
	self.bgSize=CCSizeMake(600,G_VisibleSizeHeight-300)

    local function close()
        self:close()
    end
    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(self.bgSize.width, self.bgSize.height, "choiceFleet", close, self.layerNum, 9)

	local tvWidth,tvHeight,itemHeight=self.bgSize.width-40, self.bgSize.height-310, 250
	local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(14,14,1,1),function ()end)
	tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setContentSize(CCSizeMake(tvWidth,tvHeight+10))
    tvBg:setPosition(self.bgSize.width*0.5,self.bgSize.height-130)
    self.bgLayer:addChild(tvBg)

    --创建坦克
---------------------------------------------------
	local myTroopsPool = self.curStageInfo.use --我自己部队信息
	local cellNum = math.ceil((#self.curStageInfo.use) / 3)
    local fontSize=24
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize=22
	end

	local selectTankSp
	local function callBack(handler,fn,idx,cel)
       	if fn=="numberOfCellsInTableView" then
			return 1
   		elseif fn=="tableCellSizeForIndex" then
       		local tmpSize
       		tmpSize=CCSizeMake(tvWidth,itemHeight*cellNum)
       		return tmpSize
   		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()

			--选中的框
			self.selectBorderSp=CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
			self.selectBorderSp:setScale(150/self.selectBorderSp:getContentSize().width)
			cell:addChild(self.selectBorderSp,3)
			--使用的数量
			self.soldiersSelectedLbNum=GetTTFLabel(" ",24)
			cell:addChild(self.soldiersSelectedLbNum,4)

			--选中框数字的背景
			self.selectedBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(15, 15, 1, 1),function()end)
		   	self.selectedBgSp:setContentSize(CCSizeMake(100,36))
			cell:addChild(self.selectedBgSp,3)

			self.selectBorderSp:setPosition(ccp(0,-99999))
			self.soldiersSelectedLbNum:setPosition(ccp(0,-99999))
			self.selectedBgSp:setPosition(ccp(0,-99999))

	        local iconWidth,spaceW,cellHeight=150,40,itemHeight*cellNum
	        local firstPosX=(tvWidth-3*iconWidth-2*spaceW)/2
    		for k,v in pairs(myTroopsPool) do
	        	local tankId = tonumber(RemoveFirstChar(v))
	        	local tankType = tonumber(tankCfg[tankId].type)

	        	local color = nil
				--坦克种， 坦克类的限制
				if self.tankZhongNum and self.tankZhongNum == tankZhongNum then
					if tmpZhong[tankId] then

					else
						color = G_ColorGray
					end
				end

				if self.tankTypeNum and self.tankTypeNum == tankTypeNum then
					if tmpType[tankType] then
						
					else
						color = G_ColorGray
					end
				end

				local function touch(object,name,tag)
					if color then
						return --这个时候不可点击
					end
					if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
						if self.selectTankId then
							--之前选中的恢复
							local lastTouchSp=tolua.cast(cell:getChildByTag(self.selectTankId),"LuaCCSprite")
							if lastTouchSp then
					        	local numLb=tolua.cast(lastTouchSp:getChildByTag(2),"CCLabelTTF")
								if numLb then
									numLb:setString(self.maxNum)
								end
							end
						end
						self.selectTankId = tag

						--选中后默认是最大带兵量
				        local touchSp=tolua.cast(cell:getChildByTag(tag),"LuaCCSprite")
				        selectTankSp=touchSp
				        if touchSp then
				        	if self.slider then
								self.slider:setMaximumValue(self.maxNum)
								self.slider:setValue(self.maxNum)
				        	end
					        local numLb=tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
					        if numLb then --显示剩余数量
					        	numLb:setString(self.maxNum - self.curSelectTankNum)
					        end
					        self.soldiersSelectedLbNum:setString(self.curSelectTankNum)
					        self.selectBorderSp:setPosition(touchSp:getPosition())
				            self.soldiersSelectedLbNum:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        	self.selectedBgSp:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        end
					end
				end
				--坦克
				local posX = firstPosX+iconWidth*0.5+(k-1)%3*(iconWidth+spaceW)
				local posY = cellHeight-iconWidth/2-10-math.floor((k-1)/3)*itemHeight

				local tankSp=tankVoApi:getFleetPicSp(tankId, touch, 4)
				tankSp:setAnchorPoint(ccp(0.5,0.5))
				tankSp:setScale(iconWidth/tankSp:getContentSize().width)
				tankSp:setTouchPriority(-(self.layerNum-1)*20-3)
				tankSp:setPosition(posX, posY)
				tankSp:setTag(tankId)
				cell:addChild(tankSp,2)

				if color then
					tankSp:setColor(color)
					--限制
					G_addLb(cell, ccp(posX , posY), getlocal("warTale_level_limitTip"), G_getLS(22,20), 
						{fColor = G_ColorRed, anchorCcp = ccp(0.5, 0.5), childNum = 3  }  )
				end

				--坦克数量
				local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(15,15,1,1),function () end)
				numBg:setContentSize(CCSizeMake(130,36))
				numBg:setPosition(tankSp:getContentSize().width/2,-numBg:getContentSize().height/2)
				tankSp:addChild(numBg,2)

				local numLb=GetTTFLabel(self.maxNum,26)
				numLb:setPosition(numBg:getPosition())
				numLb:setTag(2)
				tankSp:addChild(numLb,3)
				--坦克名字
				local nameStr = getlocal(tankCfg[tankId].name)
				local tankNameLb=GetTTFLabelWrap(nameStr,G_textSize,CCSizeMake(24*7,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				tankNameLb:setAnchorPoint(ccp(0.5,1))
				tankNameLb:setPosition(tankSp:getContentSize().width/2,numBg:getPositionY()-numBg:getContentSize().height/2-5)
				tankSp:addChild(tankNameLb,2)

				--坦克描述
				local function showInfoHandler(hd,fn,idx)
					if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
						require "luascript/script/componet/tankInfoDialog"
						tankInfoDialog:create(nil, tonumber(tankId), self.layerNum + 1)
					end
				end
				local spScale,priority=0.7,-(self.layerNum-1)*20-4
				local tipPos=ccp(57*0.5*spScale+10,iconWidth-57*0.5*spScale-10)
				G_createBotton(tankSp,tipPos,{},"new_info_btn.png","new_info_btn_down.png","new_info_btn.png",showInfoHandler,spScale,priority)
	        end
	        self.cell = cell 
			return cell
		elseif fn=="ccTouchBegan" then
			self.isMoved=false
			return true
		elseif fn=="ccTouchMoved" then
			self.isMoved=true
		elseif fn=="ccTouchEnded"  then
		end
    end
    local hd=LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum-1)*20-5))
    self.tv:setPosition((self.bgSize.width-tvWidth)/2,tvBg:getPositionY()-tvHeight-5)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

	local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function() end)
	maskLayer:setContentSize(CCSizeMake( G_VisibleSize.width, 200 ))
	maskLayer:setAnchorPoint( ccp(0, 1) )
	maskLayer:setPositionY(170)
	maskLayer:setTouchPriority(-(self.layerNum-1)*20-5)
	maskLayer:setOpacity(0)
	self.bgLayer:addChild(maskLayer)
---------------------------------------
 	self:initSlider() --创建滑动条
    --确定
    local function sureHandler()  
        if self.selectTankId==nil or self.curSelectTankNum == 0 then
            self:close()
            do return end
        end

        selectTankHandler(self.selectTankId, self.curSelectTankNum)
        self:close()
    end
    local adaSzie = G_getLS(25, 20)
    G_createBotton(self.bgLayer,ccp(self.bgSize.width/2 + 150,60),
    	{getlocal("ok"),adaSzie},
    	"newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",
    	sureHandler, 1,-(self.layerNum-1)*20-6)

    --取消
    local function cancelHandler( ... )
    	self:close()
    end
    G_createBotton(self.bgLayer,ccp(self.bgSize.width/2 - 150,60),
    	{getlocal("cancel"),adaSzie},
    	"BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall.png",
    	cancelHandler,1,-(self.layerNum-1)*20-6)

	self:show()

	local function touchLuaSpr()
    end
    local touchDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(250)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

	self.dialogLayer:setPosition(0,0)
	return self.dialogLayer
end

function warTaleSelectTankSmallDialog:initSlider()
		local minNum = 1 --最小值
		local maxNum = 0 --最大值

		local fontSize = G_getLS(22,20)
		local height = 100

		local sliderNode = CCNode:create()
		self.bgLayer:addChild(sliderNode, 10)
		sliderNode:setPosition(55, 140)
		--数量
        local numLb=GetTTFLabel(maxNum,25)
        numLb:setAnchorPoint(ccp(0.5,0.5))
  		sliderNode:addChild(numLb)

  		--滑动条
        local function sliderTouch(handler,object)
            local count=math.ceil(object:getValue())
            if count>=0 then
                numLb:setString(count)
                self.curSelectTankNum = count

                if self.cell and self.selectTankId and self.soldiersSelectedLbNum then
			        local touchSp=tolua.cast(self.cell:getChildByTag(self.selectTankId),"LuaCCSprite")
			        if touchSp then
				        local numLb=tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
				        if numLb then --显示剩余数量
				        	numLb:setString(self.maxNum - self.curSelectTankNum)
				        end
				        self.soldiersSelectedLbNum:setString(self.curSelectTankNum)
			        end
                end
            end
        end
        local spBg=CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
        local spPr=CCSprite:createWithSpriteFrameName("newUI_pro.png")
        local spPr1=CCSprite:createWithSpriteFrameName("newUI_pro3.png")
        local slider=LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setTouchPriority(-(self.layerNum-1)*20-6)
        slider:setIsSallow(true)
        slider:setMinimumValue(minNum)
        slider:setMaximumValue(maxNum)
        slider:setValue(minNum)
        slider:setTag(99)
        slider:setAnchorPoint(ccp(0, 0.5))
        slider:setPosition(ccp(110 ,0))
        sliderNode:addChild(slider,2)
        self.slider=slider
        --加号
        local function touchAdd()
            self.slider:setValue(self.slider:getValue()+1)
        end
        local rect=CCSizeMake(50,45)
        local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchAdd)
        addTouchBg:setTouchPriority(-(self.layerNum-1)*20-6)
        addTouchBg:setContentSize(rect)
        addTouchBg:setAnchorPoint(ccp(0,0.5))
        addTouchBg:setOpacity(0)
        addTouchBg:setPosition(ccp( 480 , 0))
        sliderNode:addChild(addTouchBg,1)

        local addSp=CCSprite:createWithSpriteFrameName("newUI_plusBtn.png")
        addSp:setAnchorPoint(ccp(0.5,0.5))
        addSp:setPosition(ccp( G_getW(addTouchBg, true) * 0.5, G_getH(addTouchBg, true) * 0.5 ))
        addTouchBg:addChild(addSp,1)

        --减号
        local function touchMinus()
            if self.slider:getValue()-1>=0 then
                self.slider:setValue(self.slider:getValue()-1)
            end
        end
        local minusTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchMinus)
        minusTouchBg:setTouchPriority(-(self.layerNum-1)*20-6)
        minusTouchBg:setContentSize(rect)
        minusTouchBg:setAnchorPoint(ccp(0,0.5))
        minusTouchBg:setOpacity(0)
        minusTouchBg:setPosition(ccp(40,0))
        sliderNode:addChild(minusTouchBg,1)	

        local minusSp=CCSprite:createWithSpriteFrameName("newUI_minBtn.png")
        minusSp:setAnchorPoint(ccp(0.5,0.5))
        minusSp:setPosition(ccp( G_getW(minusTouchBg, true) * 0.5, G_getH(minusTouchBg, true) * 0.5 ))
        minusTouchBg:addChild(minusSp,1)        
end

return warTaleSelectTankSmallDialog