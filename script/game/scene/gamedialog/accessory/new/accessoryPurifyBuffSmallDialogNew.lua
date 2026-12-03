--弹出配件信息小面板
accessoryPurifyBuffSmallDialog=smallDialog:new()

function accessoryPurifyBuffSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogHeight=350
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		nc.dialogHeight = 500
	end
	nc.dialogWidth=550
	nc.parent=nil
	return nc
end

--param layerNum: 显示层次
--param data: 数据
function accessoryPurifyBuffSmallDialog:init(layerNum,data)
	self.layerNum=layerNum

	local function nilFunc()
	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	
	local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
	closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
	closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
		 
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)

	--遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

	local titleLb=GetTTFLabel(getlocal("accessory_purify_effect"), G_t4)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
	titleLb:setColor(G_ColorWhite)
	dialogBg:addChild(titleLb,2)

	if data==nil then
		do return end
	end
	local succinct = data:getSuccinct()
	local desType = data.type
	local refineId = accessoryCfg.aCfg[desType].refineId
	local bounsAtt = succinctCfg.bounsAtt[refineId]
	local str1
	local str2
	local str3
	local str4
	local cellHeight = G_getLS(65,90)
	local posY=size.height - 55
	local pointFlag={0,0,0,0}
	for i=1,4 do
		local attIndex
		if(i==1)then
			attIndex=2
		elseif(i==2)then
			attIndex=1
		else
			attIndex=i
		end
		for k,v in pairs(bounsAtt[i][1]) do
			str1 = G_getPropertyStr(k)
			if(i<3)then
				str3 = v*100 .. "%%"
			else
				str3 = v
			end
			if succinct[attIndex]>=v then
				pointFlag[i]=1
			end
		end
		for k,v in pairs(bounsAtt[i][2]) do
			str2 = G_getPropertyStr(k)
			str4 = v .. "%%"	
		end

		local bg = G_addScale9Sp(dialogBg, ccp(dialogBg:getContentSize().width/2,posY), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(G_getW(dialogBg)-20, cellHeight), {anchorCcp=ccp(0.5,1), childNum=0})  

		local des = GetTTFLabelWrap(getlocal("purifying_des1",{str2,str4,str1,str3}),G_getLS(20,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		des:setAnchorPoint(ccp(0,0.5))
		des:setPosition(80,G_getH(bg)/2)
		bg:addChild(des)
		local pointSp
		local function nilFunc()
		end
		if pointFlag[i]==1 then
			pointSp = LuaCCSprite:createWithSpriteFrameName("accessoryNew_point2.png",nilFunc)
		else
			pointSp = LuaCCSprite:createWithSpriteFrameName("accessoryNew_point1.png",nilFunc)
			des:setColor(G_ColorGray)
		end
		pointSp:setPosition(40,G_getH(bg)/2)
		bg:addChild(pointSp)

		posY = posY - cellHeight - 5
	end

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function accessoryPurifyBuffSmallDialog:dispose()

end